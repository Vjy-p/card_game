-- Forward migration addressing Supabase Database Linter security findings:
-- 1. 0008_rls_enabled_no_policy: explicit deny-all client policies on internal/backend tables
-- 2. 0011_function_search_path_mutable: pin search_path = 'public' on remaining functions
-- 3. 0028_anon_security_definer_function_executable: revoke PUBLIC/anon EXECUTE on all SECURITY DEFINER RPCs
-- 4. 0029_authenticated_security_definer_function_executable:
--    - move is_room_member(text) out of exposed public schema into private schema
--    - switch read-only RLS-compatible RPCs to SECURITY INVOKER
--    - revoke authenticated EXECUTE on internal/trigger/legacy/unused RPCs
--    - fix default function privileges so future functions do not inherit PUBLIC EXECUTE

-- ============================================================================
-- 1. DEFAULT PRIVILEGES HARDENING (INCLUDE PUBLIC ROLE)
-- ============================================================================

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON FUNCTIONS FROM PUBLIC, anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated;

-- ============================================================================
-- 2. EXPLICIT DENY-ALL RLS POLICIES ON INTERNAL TABLES (0008)
-- ============================================================================

REVOKE ALL ON TABLE
  public.backend_audit_log,
  public.game_command_receipts,
  public.razorpay_webhook_events,
  public.room_secrets,
  public.rpc_rate_limits
FROM PUBLIC, anon, authenticated;

GRANT ALL ON TABLE
  public.backend_audit_log,
  public.game_command_receipts,
  public.razorpay_webhook_events,
  public.room_secrets,
  public.rpc_rate_limits
TO service_role;

DROP POLICY IF EXISTS "deny_all_client_access" ON public.backend_audit_log;
CREATE POLICY "deny_all_client_access"
  ON public.backend_audit_log
  FOR ALL
  TO anon, authenticated
  USING (false)
  WITH CHECK (false);

DROP POLICY IF EXISTS "deny_all_client_access" ON public.game_command_receipts;
CREATE POLICY "deny_all_client_access"
  ON public.game_command_receipts
  FOR ALL
  TO anon, authenticated
  USING (false)
  WITH CHECK (false);

DROP POLICY IF EXISTS "deny_all_client_access" ON public.razorpay_webhook_events;
CREATE POLICY "deny_all_client_access"
  ON public.razorpay_webhook_events
  FOR ALL
  TO anon, authenticated
  USING (false)
  WITH CHECK (false);

DROP POLICY IF EXISTS "deny_all_client_access" ON public.room_secrets;
CREATE POLICY "deny_all_client_access"
  ON public.room_secrets
  FOR ALL
  TO anon, authenticated
  USING (false)
  WITH CHECK (false);

DROP POLICY IF EXISTS "deny_all_client_access" ON public.rpc_rate_limits;
CREATE POLICY "deny_all_client_access"
  ON public.rpc_rate_limits
  FOR ALL
  TO anon, authenticated
  USING (false)
  WITH CHECK (false);

-- ============================================================================
-- 3. PIN SEARCH_PATH ON REMAINING FUNCTIONS (0011)
-- ============================================================================

ALTER FUNCTION public.raise_game_error(text, text) SET search_path TO 'public';
ALTER FUNCTION public.check_email_exists(text) SET search_path TO 'public';
ALTER FUNCTION public.get_or_create_user(text, text, text) SET search_path TO 'public';
ALTER FUNCTION public.generate_join_code() SET search_path TO 'public';
ALTER FUNCTION public.debug_auth() SET search_path TO 'public';
ALTER FUNCTION public.declare_game_end(text) SET search_path TO 'public';
ALTER FUNCTION public.calculate_set_score(integer, integer, boolean, integer) SET search_path TO 'public';
ALTER FUNCTION public.get_player_rank_groups(text, bigint) SET search_path TO 'public';
ALTER FUNCTION public.cleanup_finished_games() SET search_path TO 'public';

-- ============================================================================
-- 4. MOVE RLS MEMBERSHIP HELPER OUT OF EXPOSED PUBLIC SCHEMA (0028 / 0029)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon;
GRANT USAGE ON SCHEMA private TO authenticated, service_role;

CREATE OR REPLACE FUNCTION private.is_room_member(p_room_id text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.players
    WHERE room_id = p_room_id
      AND user_id = auth.uid()
  );
$$;

REVOKE ALL ON FUNCTION private.is_room_member(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.is_room_member(text) TO authenticated, service_role;

-- Update RLS policies to use private.is_room_member
DROP POLICY IF EXISTS "members can read public card zones" ON public.game_cards;
DROP POLICY IF EXISTS "members can read allowed card zones" ON public.game_cards;
CREATE POLICY "members can read allowed card zones"
  ON public.game_cards
  FOR SELECT
  TO authenticated
  USING (
    private.is_room_member(room_id)
    AND (
      zone = 'discard_pile'
      OR (
        zone = 'player_hand'
        AND (
          owner_player_id IN (
            SELECT p.id
            FROM public.players p
            WHERE p.user_id = auth.uid()
          )
          OR EXISTS (
            SELECT 1
            FROM public.rooms r
            WHERE r.id = game_cards.room_id
              AND r.game_status = 'finished'
          )
        )
      )
      OR (
        zone = 'joker_indicator'
        AND (
          EXISTS (
            SELECT 1
            FROM public.players p
            WHERE p.room_id = game_cards.room_id
              AND p.user_id = auth.uid()
              AND p.is_joker_unlocked = true
          )
          OR EXISTS (
            SELECT 1
            FROM public.rooms r
            WHERE r.id = game_cards.room_id
              AND r.game_status = 'finished'
          )
        )
      )
    )
  );

DROP POLICY IF EXISTS "members can read room players" ON public.players;
CREATE POLICY "members can read room players"
  ON public.players
  FOR SELECT
  TO authenticated
  USING (private.is_room_member(room_id));

DROP POLICY IF EXISTS "host_or_member_can_read_rooms" ON public.rooms;
CREATE POLICY "host_or_member_can_read_rooms"
  ON public.rooms
  FOR SELECT
  TO authenticated
  USING (
    host_user_id = auth.uid()
    OR private.is_room_member(id)
  );

-- Update functions referencing public.is_room_member and convert read-only
-- RLS-compatible RPCs to SECURITY INVOKER.

CREATE OR REPLACE FUNCTION public.assert_room_member(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  IF NOT private.is_room_member(p_room_id) THEN
    PERFORM public.raise_game_error('forbidden', 'Room membership required');
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_room_joker(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_unlocked boolean := false;
  v_secret public.room_secrets%ROWTYPE;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  IF NOT private.is_room_member(p_room_id) THEN
    PERFORM public.raise_game_error('forbidden', 'Room membership required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  SELECT COALESCE(is_joker_unlocked, false)
  INTO v_unlocked
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id;

  IF NOT v_unlocked AND v_room.game_status <> 'finished' THEN
    RETURN jsonb_build_object('unlocked', false);
  END IF;

  SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('unlocked', false);
  END IF;

  RETURN jsonb_build_object(
    'unlocked', true,
    'joker_card_id', v_secret.joker_card_id,
    'joker_rank', v_secret.joker_rank,
    'joker_suit', v_secret.joker_suit
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.toggle_ready(p_room_id text, p_is_ready boolean)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;
  IF NOT private.is_room_member(p_room_id) THEN
    PERFORM public.raise_game_error('forbidden', 'Room membership required');
  END IF;
  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('invalid_status', 'Game already started');
  END IF;

  UPDATE public.players
  SET is_ready = p_is_ready, is_connected = true
  WHERE room_id = p_room_id AND user_id = v_user_id;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = p_room_id;

  RETURN public.get_room_lobby_snapshot(p_room_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.get_private_invite(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
BEGIN
  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND OR NOT private.is_room_member(p_room_id) THEN
    PERFORM public.raise_game_error('forbidden', 'Room membership required');
  END IF;
  IF v_room.visibility <> 'private' THEN
    PERFORM public.raise_game_error('invalid_room_type', 'Not a private room');
  END IF;

  RETURN jsonb_build_object(
    'room_id', v_room.id,
    'join_code', v_room.join_code,
    'invite_token', v_room.invite_token
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.get_room_lobby_snapshot(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_local_player_id bigint;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error(
      'unauthenticated',
      'Authentication required'
    );
  END IF;

  IF NOT private.is_room_member(p_room_id) THEN
    PERFORM public.raise_game_error(
      'forbidden',
      'Room membership required'
    );
  END IF;

  SELECT *
  INTO v_room
  FROM public.rooms
  WHERE id = p_room_id;

  SELECT id
  INTO v_local_player_id
  FROM public.players
  WHERE room_id = p_room_id
    AND user_id = v_user_id;

  RETURN jsonb_build_object(
    'room_id', v_room.id,
    'room_name', COALESCE(v_room.table_name, ''),
    'join_code', v_room.join_code,
    'status', v_room.game_status,
    'revision', v_room.revision,
    'max_players', v_room.max_players,
    'local_player_id', v_local_player_id,
    'host_player',
    (
      SELECT jsonb_build_object(
        'player_id', p.id,
        'display_name', p.display_name,
        'seat_index', p.seat_index,
        'is_host', true,
        'is_connected', p.is_connected,
        'is_ready', p.is_ready
      )
      FROM public.players p
      WHERE p.room_id = p_room_id
        AND p.user_id = v_room.host_user_id
      LIMIT 1
    ),
    'players',
    COALESCE(
      (
        SELECT jsonb_agg(
          jsonb_build_object(
            'player_id', p.id,
            'display_name', p.display_name,
            'seat_index', p.seat_index,
            'is_host', p.user_id = v_room.host_user_id,
            'is_connected', p.is_connected,
            'is_ready', p.is_ready
          )
          ORDER BY p.seat_index
        )
        FROM public.players p
        WHERE p.room_id = p_room_id
      ),
      '[]'::jsonb
    )
  );
END;
$$;

ALTER FUNCTION public.discover_rejoinable_sessions() SECURITY INVOKER;

DROP FUNCTION IF EXISTS public.is_room_member(text);

-- ============================================================================
-- 5. REVOKE PUBLIC / ANON / UNNEEDED AUTHENTICATED EXECUTE GRANTS (0028 / 0029)
-- ============================================================================

-- Internal, trigger, debug, and unused/superseded RPCs: block all client roles.
REVOKE ALL ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_payment_updated_at() FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.assert_room_member(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.assert_room_member(text) TO service_role;

REVOKE ALL ON FUNCTION public.enforce_rpc_rate_limit(text, integer, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.enforce_rpc_rate_limit(text, integer, integer) TO service_role;

REVOKE ALL ON FUNCTION public.draw_card(text, text, bigint, uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.draw_card(text, text, bigint, uuid) TO service_role;

REVOKE ALL ON FUNCTION public.get_game_state_snapshot(text, bigint) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_game_state_snapshot(text, bigint) TO service_role;

REVOKE ALL ON FUNCTION public.get_private_hand_snapshot(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_private_hand_snapshot(text) TO service_role;

REVOKE ALL ON FUNCTION public.get_public_game_snapshot(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_public_game_snapshot(text) TO service_role;

REVOKE ALL ON FUNCTION public.recover_game_session(text, bigint) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.recover_game_session(text, bigint) TO service_role;

REVOKE ALL ON FUNCTION public.set_game_connection_state(text, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_game_connection_state(text, boolean) TO service_role;

REVOKE ALL ON FUNCTION public.set_player_ready(text, boolean, bigint) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_player_ready(text, boolean, bigint) TO service_role;

REVOKE ALL ON FUNCTION public.debug_auth() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.debug_auth() TO service_role;

REVOKE ALL ON FUNCTION public.generate_join_code() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.generate_join_code() TO service_role;

REVOKE ALL ON FUNCTION public.calculate_set_score(integer, integer, boolean, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.calculate_set_score(integer, integer, boolean, integer) TO service_role;

REVOKE ALL ON FUNCTION public.get_player_rank_groups(text, bigint) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_player_rank_groups(text, bigint) TO service_role;

REVOKE ALL ON FUNCTION public.cleanup_finished_games() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_finished_games() TO service_role;

REVOKE ALL ON FUNCTION public.next_connected_player(text, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.next_connected_player(text, integer) TO service_role;

REVOKE ALL ON FUNCTION public.process_rank_group(integer, integer, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.process_rank_group(integer, integer, boolean) TO service_role;

REVOKE ALL ON FUNCTION public.cleanup_backend_operational_data() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_backend_operational_data() TO service_role;

-- SECURITY INVOKER helper needed by authenticated SECURITY INVOKER RPCs
REVOKE ALL ON FUNCTION public.raise_game_error(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.raise_game_error(text, text) TO authenticated, service_role;

-- Client-facing RPCs: explicitly revoke PUBLIC and anon, allow authenticated + service_role.
REVOKE ALL ON FUNCTION public.create_table(text, text, integer, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_table(text, text, integer, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.declare_and_end_game(text, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.declare_and_end_game(text, jsonb) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.discard_card(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.discard_card(text, bigint) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.discover_rejoinable_sessions() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.discover_rejoinable_sessions() TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.draw_from_deck(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.draw_from_deck(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.draw_from_open_card(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.draw_from_open_card(text, bigint) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_draw_pile_count(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_draw_pile_count(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_or_create_profile(text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_or_create_profile(text, text, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_private_invite(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_private_invite(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_room_joker(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_room_joker(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.get_room_lobby_snapshot(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_room_lobby_snapshot(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.heartbeat_game_presence(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.heartbeat_game_presence(text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_game_room(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_game_room(text, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_matchmaking(text, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_matchmaking(text, integer) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_private_invite(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_private_invite(uuid, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_public_table(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_public_table(text, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.leave_game(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.leave_game(text, bigint) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.list_public_tables(integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_public_tables(integer) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.reorder_hand(text, bigint[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.reorder_hand(text, bigint[]) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.request_rematch(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_rematch(text, bigint) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.start_game(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_game(text, bigint) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.toggle_ready(text, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.toggle_ready(text, boolean) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.unlock_joker_with_set(text, bigint[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.unlock_joker_with_set(text, bigint[]) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.update_ai_game_statistics(integer, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_ai_game_statistics(integer, integer) TO authenticated, service_role;
