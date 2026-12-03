-- Comprehensive Security, RLS, Payment Atomicity, and Gameplay Fixes
-- Addresses:
-- 1. Table privilege hardening (remove TRUNCATE/ALL grants, protect profiles.coins & stats)
-- 2. RLS fixes (hide draw_pile, opponents' hands, hidden joker, and player email PII)
-- 3. Room secrets isolation for hidden joker during active play
-- 4. Atomic payment fulfilment & refund clawback RPCs + idempotency unique index
-- 5. SECURITY DEFINER search_path hardening + revoke internal/abusable RPCs
-- 6. Server-authoritative game rule fixes (validate_show, declare_and_end_game, unlock_joker_with_set,
--    discard_card, draw_from_deck, draw_from_open_card, start_game, join_*, timeouts, missing helpers)

-- ============================================================================
-- 1. TABLE PRIVILEGES & PROFILE PROTECTION
-- ============================================================================

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON TABLES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON SEQUENCES FROM anon, authenticated;

REVOKE ALL ON TABLE
  public.backend_audit_log,
  public.game_cards,
  public.game_command_receipts,
  public.game_events,
  public.payment_attempts,
  public.payment_refunds,
  public.payments,
  public.players,
  public.profiles,
  public.razorpay_webhook_events,
  public.rooms,
  public.rpc_rate_limits
FROM anon, authenticated;

-- Read-only table access where RLS policies intentionally permit client SELECT/Realtime
GRANT SELECT ON TABLE
  public.game_cards,
  public.game_events,
  public.payment_attempts,
  public.payment_refunds,
  public.payments,
  public.players,
  public.profiles,
  public.rooms,
  public.player_results
TO authenticated;

-- Restrict profile updates strictly to safe cosmetic columns
GRANT UPDATE (display_name, photo_url) ON TABLE public.profiles TO authenticated;

-- Prevent room members from reading other players' email PII
UPDATE public.players SET email = NULL WHERE email IS NOT NULL;

-- ============================================================================
-- 2. ROOM SECRETS TABLE (HIDDEN JOKER ISOLATION)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.room_secrets (
  room_id text PRIMARY KEY REFERENCES public.rooms(id) ON DELETE CASCADE,
  joker_card_id bigint REFERENCES public.game_cards(id) ON DELETE SET NULL,
  joker_rank integer,
  joker_suit text,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.room_secrets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.room_secrets FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.room_secrets TO service_role;

-- Backfill existing active playing rooms and scrub public rooms.joker_* while playing
INSERT INTO public.room_secrets (room_id, joker_card_id, joker_rank, joker_suit)
SELECT id, joker_card_id, joker_rank, joker_suit
FROM public.rooms
WHERE joker_card_id IS NOT NULL OR joker_rank IS NOT NULL
ON CONFLICT (room_id) DO UPDATE
SET joker_card_id = EXCLUDED.joker_card_id,
    joker_rank = EXCLUDED.joker_rank,
    joker_suit = EXCLUDED.joker_suit;

UPDATE public.rooms
SET joker_card_id = NULL,
    joker_rank = NULL,
    joker_suit = NULL
WHERE game_status = 'playing';

-- ============================================================================
-- 3. RLS POLICY HARDENING
-- ============================================================================

DROP POLICY IF EXISTS "members can read public card zones" ON public.game_cards;
DROP POLICY IF EXISTS "members can read allowed card zones" ON public.game_cards;

CREATE POLICY "members can read allowed card zones"
ON public.game_cards
FOR SELECT
TO authenticated
USING (
  public.is_room_member(room_id)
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

DROP POLICY IF EXISTS "host_updates_room" ON public.rooms;
DROP POLICY IF EXISTS "members_can_read_rooms" ON public.rooms;

-- ============================================================================
-- 4. PAYMENT IDEMPOTENCY & ATOMIC FULFILMENT / REFUND RPCS
-- ============================================================================

CREATE UNIQUE INDEX IF NOT EXISTS payments_user_client_request_uidx
  ON public.payments (user_id, client_request_id);

CREATE OR REPLACE FUNCTION public.fulfill_payment_and_credit_coins(
  p_payment_id uuid,
  p_user_id uuid,
  p_razorpay_payment_id text,
  p_signature text,
  p_razorpay_status text,
  p_payment_method text,
  p_coins integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_payment public.payments%ROWTYPE;
  v_new_coins integer := 0;
  v_credited integer := 0;
BEGIN
  SELECT *
  INTO v_payment
  FROM public.payments
  WHERE id = p_payment_id
    AND user_id = p_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'payment_not_found');
  END IF;

  IF v_payment.status IN ('refunded', 'refund_pending') THEN
    RETURN jsonb_build_object('success', false, 'error', 'payment_refunded', 'status', v_payment.status);
  END IF;

  IF v_payment.fulfilment_status = 'completed' THEN
    SELECT COALESCE(coins, 0) INTO v_new_coins FROM public.profiles WHERE id = p_user_id;
    RETURN jsonb_build_object(
      'success', true,
      'already_processed', true,
      'coins_credited', 0,
      'new_balance', v_new_coins,
      'status', v_payment.status
    );
  END IF;

  UPDATE public.payments
  SET
    razorpay_payment_id = COALESCE(NULLIF(p_razorpay_payment_id, ''), razorpay_payment_id),
    signature = COALESCE(NULLIF(p_signature, ''), signature),
    razorpay_status = COALESCE(NULLIF(p_razorpay_status, ''), 'captured'),
    payment_method = COALESCE(NULLIF(p_payment_method, ''), payment_method),
    status = 'captured',
    fulfilment_status = 'completed',
    paid_at = COALESCE(paid_at, now()),
    error_code = NULL,
    error_description = NULL,
    error_reason = NULL,
    updated_at = now()
  WHERE id = v_payment.id;

  IF COALESCE(p_coins, 0) > 0 THEN
    UPDATE public.profiles
    SET
      coins = COALESCE(coins, 0) + p_coins,
      updated_at = now()
    WHERE id = p_user_id
    RETURNING coins INTO v_new_coins;
    v_credited := p_coins;
  ELSE
    SELECT COALESCE(coins, 0) INTO v_new_coins FROM public.profiles WHERE id = p_user_id;
  END IF;

  RETURN jsonb_build_object(
    'success', true,
    'already_processed', false,
    'coins_credited', v_credited,
    'new_balance', v_new_coins,
    'status', 'captured'
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.process_payment_refund_clawback(
  p_payment_id uuid,
  p_razorpay_refund_id text,
  p_amount bigint,
  p_refund_status text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_payment public.payments%ROWTYPE;
  v_coins integer;
BEGIN
  SELECT *
  INTO v_payment
  FROM public.payments
  WHERE id = p_payment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'payment_not_found');
  END IF;

  IF p_refund_status = 'processed' THEN
    IF v_payment.status <> 'refunded' AND v_payment.fulfilment_status = 'completed' THEN
      v_coins := GREATEST(0, COALESCE((v_payment.metadata->>'coins')::integer, 0));
      IF v_coins > 0 THEN
        UPDATE public.profiles
        SET coins = GREATEST(0, COALESCE(coins, 0) - v_coins),
            updated_at = now()
        WHERE id = v_payment.user_id;
      END IF;
    END IF;

    UPDATE public.payments
    SET
      status = 'refunded',
      amount_refunded = GREATEST(COALESCE(amount_refunded, 0), COALESCE(p_amount, v_payment.amount)),
      refund_status = 'full',
      updated_at = now()
    WHERE id = v_payment.id;

    UPDATE public.payment_refunds
    SET
      status = 'processed',
      processed_at = COALESCE(processed_at, now()),
      updated_at = now()
    WHERE razorpay_refund_id = p_razorpay_refund_id;
  ELSIF p_refund_status = 'failed' THEN
    UPDATE public.payments
    SET
      status = CASE WHEN status = 'refund_pending' THEN 'refund_failed' ELSE status END,
      updated_at = now()
    WHERE id = v_payment.id;

    UPDATE public.payment_refunds
    SET
      status = 'failed',
      failed_at = COALESCE(failed_at, now()),
      updated_at = now()
    WHERE razorpay_refund_id = p_razorpay_refund_id;
  END IF;

  RETURN jsonb_build_object('success', true);
END;
$$;

REVOKE ALL ON FUNCTION public.fulfill_payment_and_credit_coins(uuid, uuid, text, text, text, text, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fulfill_payment_and_credit_coins(uuid, uuid, text, text, text, text, integer) TO service_role;

REVOKE ALL ON FUNCTION public.process_payment_refund_clawback(uuid, text, bigint, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.process_payment_refund_clawback(uuid, text, bigint, text) TO service_role;

-- ============================================================================
-- 5. MISSING HELPERS & SEARCH_PATH / BROKEN COLUMN FIXES
-- ============================================================================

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

  IF NOT public.is_room_member(p_room_id) THEN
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

  IF NOT public.is_room_member(p_room_id) THEN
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

CREATE OR REPLACE FUNCTION public.get_draw_pile_count(p_room_id text)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  PERFORM public.assert_room_member(p_room_id);
  RETURN (
    SELECT COUNT(*)::integer
    FROM public.game_cards
    WHERE room_id = p_room_id
      AND zone = 'draw_pile'
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.get_public_game_snapshot(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
BEGIN
  PERFORM public.assert_room_member(p_room_id);

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  RETURN jsonb_build_object(
    'room_id', v_room.id,
    'status', v_room.game_status,
    'revision', v_room.revision,
    'current_player_id', v_room.current_player_id,
    'turn_phase', v_room.turn_phase,
    'turn_deadline', v_room.turn_deadline,
    'players', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'id', p.id,
        'name', p.display_name,
        'display_name', p.display_name,
        'seat_index', p.seat_index,
        'hand_count', p.card_count,
        'is_current_turn', p.id = v_room.current_player_id,
        'is_connected', p.is_connected,
        'is_joker_unlocked', COALESCE(p.is_joker_unlocked, false)
      ) ORDER BY p.seat_index)
      FROM public.players p
      WHERE p.room_id = p_room_id
    ), '[]'::jsonb),
    'open_discard', (
      SELECT jsonb_build_object(
        'id', c.id,
        'rank', c.rank,
        'suit', c.suit
      )
      FROM public.game_cards c
      WHERE c.room_id = p_room_id AND c.zone = 'discard_pile'
      ORDER BY c.pile_position DESC
      LIMIT 1
    ),
    'draw_pile_count', (
      SELECT COUNT(*) FROM public.game_cards c
      WHERE c.room_id = p_room_id AND c.zone = 'draw_pile'
    )
  );
END;
$$;

-- ============================================================================
-- 6. SERVER-AUTHORITATIVE GAMEPLAY & SCORING RPC FIXES
-- ============================================================================

CREATE OR REPLACE FUNCTION public.create_table(
  p_display_name text,
  p_table_name text DEFAULT NULL,
  p_max_players integer DEFAULT 4,
  p_visibility text DEFAULT 'private'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room_id text;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('create_table', 10, 60);

  IF p_display_name IS NULL OR char_length(trim(p_display_name)) < 1 OR char_length(trim(p_display_name)) > 40 THEN
    PERFORM public.raise_game_error('invalid_display_name', 'Display name must be 1 to 40 characters');
  END IF;

  IF p_max_players < 2 OR p_max_players > 10 THEN
    PERFORM public.raise_game_error('invalid_max_players', 'Max players must be between 2 and 10');
  END IF;

  IF p_visibility NOT IN ('private', 'public', 'matchmaking') THEN
    PERFORM public.raise_game_error('invalid_visibility', 'Invalid table visibility');
  END IF;

  INSERT INTO public.rooms (
    join_code,
    host_user_id,
    max_players,
    visibility,
    table_name
  )
  VALUES (
    public.generate_join_code(),
    v_user_id,
    p_max_players,
    p_visibility,
    p_table_name
  )
  RETURNING id INTO v_room_id;

  -- Do NOT store email PII in public.players
  INSERT INTO public.players (
    room_id,
    user_id,
    email,
    display_name,
    seat_index,
    is_ready
  )
  VALUES (
    v_room_id,
    v_user_id,
    NULL,
    trim(p_display_name),
    0,
    true
  );

  RETURN public.get_room_lobby_snapshot(v_room_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.join_game_room(
  p_join_code text,
  p_display_name text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_player_count integer;
  v_seat_index integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('join_game_room', 20, 60);

  IF p_display_name IS NULL OR char_length(trim(p_display_name)) < 1 OR char_length(trim(p_display_name)) > 40 THEN
    PERFORM public.raise_game_error('invalid_display_name', 'Display name must be 1 to 40 characters');
  END IF;

  SELECT * INTO v_room
  FROM public.rooms
  WHERE join_code = upper(replace(trim(p_join_code), ' ', ''))
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room code not found');
  END IF;

  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('game_already_started', 'Room is not accepting players');
  END IF;

  -- Allow existing member to reconnect idempotently without hitting capacity limit
  IF NOT EXISTS (SELECT 1 FROM public.players WHERE room_id = v_room.id AND user_id = v_user_id) THEN
    SELECT COUNT(*) INTO v_player_count FROM public.players WHERE room_id = v_room.id;
    IF v_player_count >= v_room.max_players THEN
      PERFORM public.raise_game_error('room_full', 'Room is full');
    END IF;
  END IF;

  SELECT COALESCE(MAX(seat_index), -1) + 1 INTO v_seat_index FROM public.players WHERE room_id = v_room.id;

  INSERT INTO public.players(room_id, user_id, display_name, seat_index, is_ready, is_connected)
  VALUES (v_room.id, v_user_id, trim(p_display_name), v_seat_index, true, true)
  ON CONFLICT (room_id, user_id) DO UPDATE SET
    display_name = excluded.display_name,
    is_ready = true,
    is_connected = true;

  UPDATE public.rooms SET revision = revision + 1, updated_at = now() WHERE id = v_room.id;

  RETURN public.get_room_lobby_snapshot(v_room.id);
END;
$$;

CREATE OR REPLACE FUNCTION public.join_matchmaking(
  p_display_name text,
  p_max_players integer DEFAULT 4
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_seat integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('join_matchmaking', 20, 60);

  -- Serialize empty-queue matchmaking creation per table size
  PERFORM pg_advisory_xact_lock(hashtext('matchmaking:' || p_max_players::text));

  SELECT r.* INTO v_room
  FROM public.rooms r
  WHERE r.visibility = 'matchmaking'
    AND r.game_status = 'waiting'
    AND r.max_players = p_max_players
    AND (SELECT COUNT(*) FROM public.players p WHERE p.room_id = r.id) < r.max_players
  ORDER BY r.created_at
  FOR UPDATE SKIP LOCKED
  LIMIT 1;

  IF NOT FOUND THEN
    INSERT INTO public.rooms(
      join_code, host_user_id, max_players, visibility, table_name
    )
    VALUES (
      public.generate_join_code(), v_user_id, p_max_players,
      'matchmaking', 'Quick Match'
    )
    RETURNING * INTO v_room;
  END IF;

  SELECT COALESCE(MAX(seat_index), -1) + 1 INTO v_seat
  FROM public.players WHERE room_id = v_room.id;

  INSERT INTO public.players(room_id, user_id, display_name, seat_index, is_ready)
  VALUES (
    v_room.id, v_user_id, trim(p_display_name), v_seat,
    v_user_id = v_room.host_user_id
  )
  ON CONFLICT (room_id, user_id) DO UPDATE
    SET is_connected = true, display_name = excluded.display_name;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = v_room.id;

  RETURN public.get_room_lobby_snapshot(v_room.id);
END;
$$;

CREATE OR REPLACE FUNCTION public.join_public_table(
  p_room_id text,
  p_display_name text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_count integer;
  v_seat integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('join_public_table', 30, 60);

  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
    AND visibility = 'public'
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Public table not found');
  END IF;
  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('game_already_started', 'Table is closed');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.players WHERE room_id = p_room_id AND user_id = v_user_id) THEN
    SELECT COUNT(*) INTO v_count FROM public.players WHERE room_id = p_room_id;
    IF v_count >= v_room.max_players THEN
      PERFORM public.raise_game_error('room_full', 'Table is full');
    END IF;
  END IF;

  SELECT COALESCE(MAX(seat_index), -1) + 1 INTO v_seat
  FROM public.players WHERE room_id = p_room_id;

  INSERT INTO public.players(room_id, user_id, display_name, seat_index)
  VALUES (p_room_id, v_user_id, trim(p_display_name), v_seat)
  ON CONFLICT (room_id, user_id) DO UPDATE
    SET display_name = excluded.display_name, is_connected = true;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = p_room_id;

  RETURN public.get_room_lobby_snapshot(p_room_id);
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
  IF NOT public.is_room_member(p_room_id) THEN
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

CREATE OR REPLACE FUNCTION public.start_game(p_room_id text, p_expected_revision bigint)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_player_count integer;
  v_deck_count integer;
  v_open_card public.game_cards%ROWTYPE;
  v_joker_card public.game_cards%ROWTYPE;
  v_first_player_id bigint;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  IF v_room.host_user_id <> v_user_id THEN
    PERFORM public.raise_game_error('host_only', 'Only host can start');
  END IF;

  IF v_room.revision <> p_expected_revision THEN
    PERFORM public.raise_game_error('revision_conflict', 'Lobby state mismatch');
  END IF;

  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('already_started', 'Game has already started');
  END IF;

  SELECT COUNT(*) INTO v_player_count
  FROM public.players
  WHERE room_id = p_room_id AND is_connected = true;

  IF v_player_count < 2 THEN
    PERFORM public.raise_game_error('not_enough_players', 'At least 2 players are required');
  END IF;

  v_deck_count := CASE
    WHEN v_player_count <= 4 THEN 2
    WHEN v_player_count <= 7 THEN 3
    ELSE 4
  END;

  DELETE FROM public.game_cards WHERE room_id = p_room_id;

  INSERT INTO public.game_cards (room_id, deck_index, suit, rank, zone, pile_position, is_printed_joker)
  SELECT
    p_room_id, d.idx, s.suit, r.rank, 'draw_pile',
    ROW_NUMBER() OVER (ORDER BY random()),
    false
  FROM generate_series(1, v_deck_count) d(idx)
  CROSS JOIN (VALUES ('clubs'), ('diamonds'), ('hearts'), ('spades')) s(suit)
  CROSS JOIN generate_series(1, 13) r(rank);

  WITH active_players AS (
    SELECT
      id,
      ROW_NUMBER() OVER (ORDER BY seat_index) AS player_num
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true
  ),
  cards_to_deal AS (
    SELECT
      id,
      ROW_NUMBER() OVER (ORDER BY pile_position) AS card_num
    FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'draw_pile'
    LIMIT v_player_count * 13
  ),
  dealt_cards AS (
    SELECT
      id,
      ((card_num - 1) % v_player_count) + 1 AS assigned_player_num,
      FLOOR((card_num - 1)::numeric / v_player_count)::int AS hand_idx
    FROM cards_to_deal
  )
  UPDATE public.game_cards gc
  SET
    zone = 'player_hand',
    owner_player_id = p.id,
    pile_position = d.hand_idx
  FROM dealt_cards d
  JOIN active_players p ON p.player_num = d.assigned_player_num
  WHERE gc.id = d.id;

  SELECT * INTO v_joker_card
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'draw_pile'
  ORDER BY pile_position ASC
  LIMIT 1;

  UPDATE public.game_cards
  SET zone = 'joker_indicator', pile_position = 0
  WHERE id = v_joker_card.id;

  INSERT INTO public.room_secrets (room_id, joker_card_id, joker_rank, joker_suit)
  VALUES (p_room_id, v_joker_card.id, v_joker_card.rank, v_joker_card.suit)
  ON CONFLICT (room_id) DO UPDATE
  SET joker_card_id = EXCLUDED.joker_card_id,
      joker_rank = EXCLUDED.joker_rank,
      joker_suit = EXCLUDED.joker_suit;

  SELECT * INTO v_open_card
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'draw_pile'
  ORDER BY pile_position ASC
  LIMIT 1;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('deck_empty', 'No card available for discard');
  END IF;

  UPDATE public.game_cards
  SET zone = 'discard_pile', pile_position = 0
  WHERE id = v_open_card.id;

  UPDATE public.players
  SET card_count = CASE WHEN is_connected THEN 13 ELSE 0 END,
      is_joker_unlocked = false,
      score = 0,
      final_rank = NULL,
      rematch_requested = false
  WHERE room_id = p_room_id;

  SELECT id INTO v_first_player_id
  FROM public.players
  WHERE room_id = p_room_id AND is_connected = true
  ORDER BY seat_index ASC
  LIMIT 1;

  -- Keep rooms.joker_* NULL during active play to prevent Realtime/REST peeking
  UPDATE public.rooms SET
    joker_card_id = NULL,
    joker_rank = NULL,
    joker_suit = NULL,
    joker_zone = 'joker_indicator',
    open_card_id = v_open_card.id,
    open_card_rank = v_open_card.rank::text,
    open_card_suit = v_open_card.suit,
    game_status = 'playing',
    turn_phase = 'must_draw',
    current_player_id = v_first_player_id,
    turn_deadline = now() + make_interval(secs => COALESCE(timeout_seconds, 30)),
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id;

  RETURN jsonb_build_object(
    'status', 'started',
    'cards_dealt', v_player_count * 13,
    'deck_count', v_deck_count
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.reshuffle_discard_pile(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_open_card_id bigint;
BEGIN
  SELECT id INTO v_open_card_id
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'discard_pile'
  ORDER BY pile_position DESC
  LIMIT 1;

  IF v_open_card_id IS NULL THEN
    RETURN;
  END IF;

  UPDATE public.game_cards
  SET zone = 'draw_pile', pile_position = sub.new_pos
  FROM (
    SELECT id, ROW_NUMBER() OVER (ORDER BY random()) AS new_pos
    FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'discard_pile' AND id <> v_open_card_id
  ) AS sub
  WHERE public.game_cards.id = sub.id;

  UPDATE public.game_cards SET pile_position = 0 WHERE id = v_open_card_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.draw_from_deck(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_player public.players%ROWTYPE;
  v_room public.rooms%ROWTYPE;
  v_card_id bigint;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  SELECT * INTO v_player FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_a_player', 'You are not part of this room');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    PERFORM public.raise_game_error('game_not_active', 'Game is not currently in progress');
  END IF;

  IF v_room.current_player_id <> v_player.id THEN
    PERFORM public.raise_game_error('not_your_turn', 'It is not your turn');
  END IF;

  IF v_room.turn_phase <> 'must_draw' THEN
    PERFORM public.raise_game_error('invalid_phase', 'You have already drawn a card');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.game_cards WHERE room_id = p_room_id AND zone = 'draw_pile') THEN
    PERFORM public.reshuffle_discard_pile(p_room_id);
  END IF;

  SELECT id INTO v_card_id
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'draw_pile'
  ORDER BY pile_position ASC
  LIMIT 1
  FOR UPDATE;

  IF v_card_id IS NULL THEN
    PERFORM public.raise_game_error('no_cards_left', 'No cards available in deck or discard pile');
  END IF;

  UPDATE public.game_cards
  SET zone = 'player_hand', owner_player_id = v_player.id, pile_position = NULL
  WHERE id = v_card_id;

  UPDATE public.players SET card_count = card_count + 1 WHERE id = v_player.id;

  UPDATE public.rooms
  SET turn_phase = 'must_discard',
      revision = revision + 1,
      updated_at = now()
  WHERE id = p_room_id;

  RETURN jsonb_build_object('success', true, 'card_id', v_card_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.draw_from_open_card(
  p_room_id text,
  p_expected_open_card_id bigint DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_player public.players%ROWTYPE;
  v_room public.rooms%ROWTYPE;
  v_card_to_draw public.game_cards%ROWTYPE;
  v_next_open_card public.game_cards%ROWTYPE;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  SELECT * INTO v_player FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_a_player', 'You are not part of this room');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    PERFORM public.raise_game_error('game_not_active', 'Game is not currently in progress');
  END IF;

  IF v_room.current_player_id <> v_player.id THEN
    PERFORM public.raise_game_error('not_your_turn', 'It is not your turn');
  END IF;

  IF v_room.turn_phase <> 'must_draw' THEN
    PERFORM public.raise_game_error('invalid_phase', 'You must draw first');
  END IF;

  SELECT * INTO v_card_to_draw
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'discard_pile'
  ORDER BY pile_position DESC
  LIMIT 1
  FOR UPDATE;

  IF v_card_to_draw.id IS NULL THEN
    PERFORM public.raise_game_error('no_open_card', 'The discard pile is empty');
  END IF;

  IF p_expected_open_card_id IS NOT NULL AND v_card_to_draw.id <> p_expected_open_card_id THEN
    PERFORM public.raise_game_error('open_card_changed', 'The open card has changed, please refresh');
  END IF;

  UPDATE public.game_cards
  SET zone = 'player_hand', owner_player_id = v_player.id, pile_position = NULL
  WHERE id = v_card_to_draw.id;

  UPDATE public.players SET card_count = card_count + 1 WHERE id = v_player.id;

  SELECT * INTO v_next_open_card
  FROM public.game_cards
  WHERE room_id = p_room_id AND zone = 'discard_pile'
  ORDER BY pile_position DESC
  LIMIT 1;

  UPDATE public.rooms
  SET
    turn_phase = 'must_discard',
    open_card_id = v_next_open_card.id,
    open_card_rank = v_next_open_card.rank::text,
    open_card_suit = v_next_open_card.suit,
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id;

  RETURN jsonb_build_object(
    'success', true,
    'card_id', v_card_to_draw.id,
    'drawn_card_id', v_card_to_draw.id,
    'new_open_card_id', v_next_open_card.id
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.discard_card(p_room_id text, p_card_id bigint)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_next_player_id bigint;
  v_max_pile_pos integer;
  v_card_rank integer;
  v_card_suit text;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  SELECT * INTO v_player FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_a_player', 'You are not part of this room');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    PERFORM public.raise_game_error('game_not_active', 'Game is not currently in progress');
  END IF;

  IF v_room.current_player_id <> v_player.id THEN
    PERFORM public.raise_game_error('not_your_turn', 'It is not your turn to discard');
  END IF;

  IF v_room.turn_phase <> 'must_discard' THEN
    PERFORM public.raise_game_error('invalid_phase', 'You must draw before discarding');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.game_cards
    WHERE id = p_card_id
      AND room_id = p_room_id
      AND owner_player_id = v_player.id
      AND zone = 'player_hand'
  ) THEN
    PERFORM public.raise_game_error('invalid_card', 'You do not own this card');
  END IF;

  SELECT COALESCE(MAX(pile_position), 0) INTO v_max_pile_pos
  FROM public.game_cards WHERE room_id = p_room_id AND zone = 'discard_pile';

  UPDATE public.game_cards
  SET zone = 'discard_pile', owner_player_id = NULL, pile_position = v_max_pile_pos + 1
  WHERE id = p_card_id
  RETURNING rank, suit INTO v_card_rank, v_card_suit;

  UPDATE public.players SET card_count = GREATEST(0, card_count - 1) WHERE id = v_player.id;

  SELECT id INTO v_next_player_id
  FROM public.players
  WHERE room_id = p_room_id AND is_connected = true AND seat_index > v_player.seat_index
  ORDER BY seat_index ASC LIMIT 1;

  IF v_next_player_id IS NULL THEN
    SELECT id INTO v_next_player_id
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true
    ORDER BY seat_index ASC LIMIT 1;
  END IF;

  UPDATE public.rooms
  SET
    open_card_id = p_card_id,
    open_card_rank = v_card_rank::text,
    open_card_suit = v_card_suit,
    current_player_id = v_next_player_id,
    turn_phase = 'must_draw',
    turn_deadline = now() + make_interval(secs => COALESCE(timeout_seconds, 30)),
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id
  RETURNING * INTO v_room;

  PERFORM public.append_game_event(
    p_room_id,
    v_room.revision,
    'card_discarded',
    v_player.display_name || ' discarded a card',
    jsonb_build_object('player_id', v_player.id, 'next_player_id', v_next_player_id)
  );

  RETURN jsonb_build_object('success', true, 'next_player_id', v_next_player_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.reorder_hand(p_room_id text, p_card_ids bigint[])
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_player_id bigint;
  v_card_id bigint;
  v_pos integer := 0;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT id INTO v_player_id
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id;

  IF v_player_id IS NULL THEN
    PERFORM public.raise_game_error('not_a_player', 'You are not in this room');
  END IF;

  FOREACH v_card_id IN ARRAY COALESCE(p_card_ids, ARRAY[]::bigint[])
  LOOP
    UPDATE public.game_cards
    SET pile_position = v_pos
    WHERE id = v_card_id
      AND room_id = p_room_id
      AND owner_player_id = v_player_id
      AND zone = 'player_hand';
    v_pos := v_pos + 1;
  END LOOP;

  RETURN jsonb_build_object('success', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.unlock_joker_with_set(
  p_room_id text,
  p_card_ids bigint[]
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_secret public.room_secrets%ROWTYPE;
  v_distinct_ids integer;
  v_rank_count integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Room not found');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    RETURN jsonb_build_object('success', false, 'message', 'Game is not active');
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Player not found');
  END IF;

  IF COALESCE(array_length(p_card_ids, 1), 0) <> 4 THEN
    RETURN jsonb_build_object('success', false, 'message', 'Invalid 4th card set');
  END IF;

  SELECT COUNT(DISTINCT id), COUNT(DISTINCT rank)
  INTO v_distinct_ids, v_rank_count
  FROM public.game_cards
  WHERE id = ANY(p_card_ids)
    AND room_id = p_room_id
    AND owner_player_id = v_player.id
    AND zone = 'player_hand';

  IF v_distinct_ids = 4 AND v_rank_count = 1 THEN
    UPDATE public.players SET is_joker_unlocked = true WHERE id = v_player.id;
    UPDATE public.rooms SET revision = revision + 1, updated_at = now() WHERE id = p_room_id;

    SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;

    RETURN jsonb_build_object(
      'success', true,
      'message', 'Joker Unlocked!',
      'joker_card_id', v_secret.joker_card_id,
      'joker_rank', v_secret.joker_rank,
      'joker_suit', v_secret.joker_suit
    );
  ELSE
    RETURN jsonb_build_object('success', false, 'message', 'Invalid 4th card set');
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_show(
  p_room_id text,
  p_player_id bigint,
  p_grouped_card_ids jsonb
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_joker_rank integer;
  v_group jsonb;
  v_ids bigint[];
  v_group_size int;
  v_natural_count int;
  v_joker_count int;
  v_distinct_rank_count int;
  v_fourth_used boolean := false;
  v_total_cards int := 0;
  v_distinct_cards int := 0;
  v_owned_cards int := 0;
  v_hand_count int := 0;
BEGIN
  IF p_grouped_card_ids IS NULL OR jsonb_typeof(p_grouped_card_ids) <> 'array' THEN
    RETURN FALSE;
  END IF;

  -- Must contain exactly 4 sets (3 + 3 + 3 + 4 = 13 cards)
  IF jsonb_array_length(p_grouped_card_ids) <> 4 THEN
    RETURN FALSE;
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND THEN
    RETURN FALSE;
  END IF;

  SELECT * INTO v_player FROM public.players WHERE id = p_player_id AND room_id = p_room_id;
  IF NOT FOUND THEN
    RETURN FALSE;
  END IF;

  SELECT COALESCE(rs.joker_rank, v_room.joker_rank)
  INTO v_joker_rank
  FROM public.room_secrets rs
  WHERE rs.room_id = p_room_id;

  IF v_joker_rank IS NULL THEN
    v_joker_rank := v_room.joker_rank;
  END IF;

  SELECT COUNT(*) INTO v_total_cards
  FROM jsonb_array_elements(p_grouped_card_ids) g,
       jsonb_array_elements(g) c;

  SELECT COUNT(DISTINCT (c.value)::bigint)
  INTO v_distinct_cards
  FROM jsonb_array_elements(p_grouped_card_ids) g,
       jsonb_array_elements(g) c;

  IF v_total_cards <> 13 OR v_distinct_cards <> 13 THEN
    RETURN FALSE;
  END IF;

  SELECT COUNT(*) INTO v_hand_count
  FROM public.game_cards
  WHERE room_id = p_room_id
    AND owner_player_id = p_player_id
    AND zone = 'player_hand';

  IF v_hand_count NOT IN (13, 14) THEN
    RETURN FALSE;
  END IF;

  -- Every submitted card must actually belong to this player's hand in this room
  SELECT COUNT(*)
  INTO v_owned_cards
  FROM public.game_cards
  WHERE room_id = p_room_id
    AND owner_player_id = p_player_id
    AND zone = 'player_hand'
    AND id IN (
      SELECT (c.value)::bigint
      FROM jsonb_array_elements(p_grouped_card_ids) g,
           jsonb_array_elements(g) c
    );

  IF v_owned_cards <> 13 THEN
    RETURN FALSE;
  END IF;

  FOR v_group IN SELECT jsonb_array_elements(p_grouped_card_ids)
  LOOP
    IF jsonb_typeof(v_group) <> 'array' THEN
      RETURN FALSE;
    END IF;

    SELECT array_agg((x.value)::bigint)
    INTO v_ids
    FROM jsonb_array_elements(v_group) x;

    v_group_size := COALESCE(array_length(v_ids, 1), 0);
    IF v_group_size NOT IN (3, 4) THEN
      RETURN FALSE;
    END IF;

    SELECT
      COUNT(*) FILTER (WHERE NOT (COALESCE(v_player.is_joker_unlocked, false) AND rank = v_joker_rank)),
      COUNT(*) FILTER (WHERE (COALESCE(v_player.is_joker_unlocked, false) AND rank = v_joker_rank)),
      COUNT(DISTINCT rank) FILTER (WHERE NOT (COALESCE(v_player.is_joker_unlocked, false) AND rank = v_joker_rank))
    INTO
      v_natural_count,
      v_joker_count,
      v_distinct_rank_count
    FROM public.game_cards
    WHERE id = ANY(v_ids)
      AND room_id = p_room_id
      AND owner_player_id = p_player_id
      AND zone = 'player_hand';

    IF v_natural_count + v_joker_count <> v_group_size THEN
      RETURN FALSE;
    END IF;

    IF v_distinct_rank_count > 1 THEN
      RETURN FALSE;
    END IF;

    IF v_group_size = 4 THEN
      IF v_joker_count > 0 OR v_natural_count <> 4 OR v_fourth_used THEN
        RETURN FALSE;
      END IF;
      v_fourth_used := TRUE;
    ELSE
      IF NOT (
        (v_natural_count = 3 AND v_joker_count = 0) OR
        (v_natural_count = 2 AND v_joker_count = 1) OR
        (v_natural_count = 1 AND v_joker_count = 2)
      ) THEN
        RETURN FALSE;
      END IF;
    END IF;
  END LOOP;

  IF NOT v_fourth_used THEN
    RETURN FALSE;
  END IF;

  RETURN TRUE;
END;
$$;

CREATE OR REPLACE FUNCTION public.calculate_score_for_player(
  p_room_id text,
  p_player_id bigint,
  p_is_show_called_player boolean DEFAULT false
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_joker_rank integer;
  v_total_score integer := 0;
  v_remaining_jokers integer := 0;
  v_fourth_card_used boolean := false;
  v_rank integer;
  v_count integer;
  v_result record;
BEGIN
  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  SELECT * INTO v_player FROM public.players WHERE id = p_player_id;

  SELECT COALESCE(rs.joker_rank, v_room.joker_rank)
  INTO v_joker_rank
  FROM public.room_secrets rs
  WHERE rs.room_id = p_room_id;

  IF v_joker_rank IS NULL THEN
    v_joker_rank := v_room.joker_rank;
  END IF;

  IF COALESCE(v_player.is_joker_unlocked, false) AND v_joker_rank IS NOT NULL THEN
    SELECT COUNT(*)
    INTO v_remaining_jokers
    FROM public.game_cards
    WHERE owner_player_id = p_player_id
      AND room_id = p_room_id
      AND zone = 'player_hand'
      AND rank = v_joker_rank;
  END IF;

  FOR v_rank, v_count IN
    SELECT rank, COUNT(*)::int
    FROM public.game_cards
    WHERE owner_player_id = p_player_id
      AND room_id = p_room_id
      AND zone = 'player_hand'
      AND (
        NOT COALESCE(v_player.is_joker_unlocked, false)
        OR v_joker_rank IS NULL
        OR rank <> v_joker_rank
      )
    GROUP BY rank
    ORDER BY COUNT(*) DESC, rank DESC
  LOOP
    -- Handle multi-deck counts > 4 uniformly in chunks of up to 4
    WHILE v_count > 0 LOOP
      SELECT * INTO v_result
      FROM public.process_rank_group(
        LEAST(v_count, 4),
        v_remaining_jokers,
        v_fourth_card_used
      );

      v_total_score := v_total_score + v_result.earned_score;
      v_remaining_jokers := v_result.remaining_jokers;
      v_fourth_card_used := v_result.fourth_card_used;
      v_count := v_count - LEAST(v_count, 4);
    END LOOP;
  END LOOP;

  IF v_remaining_jokers >= 6 THEN
    v_total_score := v_total_score + 40;
  ELSIF v_remaining_jokers > 3 THEN
    v_total_score := v_total_score + 30;
  ELSIF v_remaining_jokers = 3 THEN
    v_total_score := v_total_score + 20;
  END IF;

  IF p_is_show_called_player THEN
    v_total_score := v_total_score + 40;
  END IF;

  RETURN v_total_score;
END;
$$;

CREATE OR REPLACE FUNCTION public.calculate_rankings(
  p_room_id text,
  p_winner_player_id bigint
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_player record;
  v_score integer;
BEGIN
  FOR v_player IN
    SELECT id FROM public.players WHERE room_id = p_room_id
  LOOP
    v_score := public.calculate_score_for_player(
      p_room_id,
      v_player.id,
      v_player.id = p_winner_player_id
    );

    UPDATE public.players
    SET score = v_score
    WHERE id = v_player.id;
  END LOOP;

  WITH ranked AS (
    SELECT
      id,
      ROW_NUMBER() OVER (
        ORDER BY (id = p_winner_player_id) DESC,
                 score DESC,
                 card_count ASC,
                 seat_index ASC
      ) AS new_rank
    FROM public.players
    WHERE room_id = p_room_id
  )
  UPDATE public.players p
  SET final_rank = r.new_rank
  FROM ranked r
  WHERE p.id = r.id;
END;
$$;

CREATE OR REPLACE FUNCTION public.finish_game(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_secret public.room_secrets%ROWTYPE;
BEGIN
  SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;

  UPDATE public.rooms
  SET
    game_status = 'finished',
    turn_phase = NULL,
    turn_deadline = NULL,
    joker_card_id = COALESCE(joker_card_id, v_secret.joker_card_id),
    joker_rank = COALESCE(joker_rank, v_secret.joker_rank),
    joker_suit = COALESCE(joker_suit, v_secret.joker_suit),
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.declare_and_end_game(
  p_room_id text,
  p_grouped_card_ids jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_valid boolean;
  v_next_player_id bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'message', 'Authentication required');
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Room not found');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    RETURN jsonb_build_object('success', false, 'message', 'Game is not active');
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'Player not found');
  END IF;

  IF v_room.current_player_id <> v_player.id THEN
    RETURN jsonb_build_object('success', false, 'message', 'Not your turn');
  END IF;

  v_valid := public.validate_show(p_room_id, v_player.id, p_grouped_card_ids);

  IF NOT v_valid THEN
    -- Penalize invalid show (subtract points) and advance turn
    UPDATE public.players
    SET score = GREATEST(0, COALESCE(score, 0) - 40)
    WHERE id = v_player.id;

    SELECT id INTO v_next_player_id
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true AND seat_index > v_player.seat_index
    ORDER BY seat_index ASC LIMIT 1;

    IF v_next_player_id IS NULL THEN
      SELECT id INTO v_next_player_id
      FROM public.players
      WHERE room_id = p_room_id AND is_connected = true
      ORDER BY seat_index ASC LIMIT 1;
    END IF;

    UPDATE public.rooms
    SET
      current_player_id = v_next_player_id,
      turn_phase = 'must_draw',
      turn_deadline = now() + make_interval(secs => COALESCE(timeout_seconds, 30)),
      revision = revision + 1,
      updated_at = now()
    WHERE id = p_room_id;

    RETURN jsonb_build_object(
      'success', false,
      'message', 'Invalid declaration',
      'penalty', 40
    );
  END IF;

  PERFORM public.calculate_rankings(p_room_id, v_player.id);
  PERFORM public.update_profile_statistics(p_room_id);
  PERFORM public.finish_game(p_room_id);

  RETURN jsonb_build_object(
    'success', true,
    'winner_player_id', v_player.id,
    'rankings', (
      SELECT jsonb_agg(
        jsonb_build_object(
          'player_id', id,
          'score', score,
          'rank', final_rank
        )
        ORDER BY final_rank
      )
      FROM public.players
      WHERE room_id = p_room_id
    )
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.update_ai_game_statistics(
  p_player_score integer,
  p_player_rank integer
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_score integer;
  v_rank integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('update_ai_game_statistics', 5, 60);

  v_score := LEAST(GREATEST(COALESCE(p_player_score, 0), 0), 300);
  v_rank := LEAST(GREATEST(COALESCE(p_player_rank, 4), 1), 4);

  UPDATE public.profiles
  SET
    games_played = games_played + 1,
    games_won = games_won + CASE WHEN v_rank = 1 THEN 1 ELSE 0 END,
    total_score = total_score + v_score,
    total_points = total_points + CASE
      WHEN v_rank = 1 THEN 50
      WHEN v_rank = 2 THEN 30
      WHEN v_rank = 3 THEN 20
      ELSE 10
    END,
    first_place = first_place + CASE WHEN v_rank = 1 THEN 1 ELSE 0 END,
    second_place = second_place + CASE WHEN v_rank = 2 THEN 1 ELSE 0 END,
    third_place = third_place + CASE WHEN v_rank = 3 THEN 1 ELSE 0 END,
    current_win_streak = CASE WHEN v_rank = 1 THEN current_win_streak + 1 ELSE 0 END,
    longest_win_streak = GREATEST(
      longest_win_streak,
      CASE WHEN v_rank = 1 THEN current_win_streak + 1 ELSE current_win_streak END
    ),
    updated_at = now()
  WHERE id = v_user_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.request_rematch(
  p_room_id text,
  p_expected_revision bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
  v_player public.players%ROWTYPE;
  v_connected_count integer;
  v_ready_count integer;
BEGIN
  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;
  IF v_room.revision <> p_expected_revision THEN
    PERFORM public.raise_game_error('revision_conflict', 'Game state changed');
  END IF;
  IF v_room.game_status NOT IN ('round_ended', 'finished') THEN
    PERFORM public.raise_game_error('invalid_action', 'Rematch is not available');
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE room_id = p_room_id AND user_id = auth.uid() AND is_connected
  FOR UPDATE;
  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_room_member', 'Connected player required');
  END IF;

  UPDATE public.players SET rematch_requested = true WHERE id = v_player.id;

  SELECT COUNT(*) INTO v_connected_count FROM public.players WHERE room_id = p_room_id AND is_connected;
  SELECT COUNT(*) INTO v_ready_count FROM public.players WHERE room_id = p_room_id AND is_connected AND rematch_requested;

  IF v_connected_count >= 2 AND v_ready_count = v_connected_count THEN
    UPDATE public.players
    SET rematch_requested = false,
        is_ready = (user_id = v_room.host_user_id),
        is_joker_unlocked = false,
        score = 0,
        final_rank = NULL
    WHERE room_id = p_room_id;

    UPDATE public.rooms
    SET game_status = 'waiting',
        current_player_id = NULL,
        turn_phase = NULL,
        turn_deadline = NULL,
        joker_card_id = NULL,
        joker_rank = NULL,
        joker_suit = NULL,
        revision = revision + 1,
        updated_at = now()
    WHERE id = p_room_id
    RETURNING * INTO v_room;

    PERFORM public.append_game_event(
      p_room_id, v_room.revision, 'rematch_ready', 'All players accepted the rematch',
      jsonb_build_object('status', v_room.game_status)
    );
  ELSE
    UPDATE public.rooms
    SET revision = revision + 1, updated_at = now()
    WHERE id = p_room_id
    RETURNING * INTO v_room;

    PERFORM public.append_game_event(
      p_room_id, v_room.revision, 'rematch_requested',
      v_player.display_name || ' requested a rematch',
      jsonb_build_object('player_id', v_player.id)
    );
  END IF;

  RETURN jsonb_build_object(
    'revision', v_room.revision,
    'status', v_room.game_status,
    'rematch_ready_count', v_ready_count,
    'connected_player_count', v_connected_count
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.resolve_due_game_timeouts(p_limit integer DEFAULT 100)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room record;
  v_results jsonb := '[]'::jsonb;
BEGIN
  FOR v_room IN
    SELECT id
    FROM public.rooms
    WHERE game_status = 'playing'
      AND turn_deadline IS NOT NULL
      AND turn_deadline <= now()
    ORDER BY turn_deadline
    FOR UPDATE SKIP LOCKED
    LIMIT GREATEST(1, LEAST(p_limit, 500))
  LOOP
    v_results := v_results || jsonb_build_array(
      public.resolve_turn_timeout(v_room.id)
    );
  END LOOP;

  RETURN v_results;
END;
$$;

-- Harden search_path on remaining helper functions
ALTER FUNCTION public.calculate_rankings(text, bigint) SET search_path TO 'public';
ALTER FUNCTION public.calculate_score_for_player(text, bigint, boolean) SET search_path TO 'public';
ALTER FUNCTION public.update_profile_statistics(text) SET search_path TO 'public';
ALTER FUNCTION public.process_rank_group(integer, integer, boolean) SET search_path TO 'public';
ALTER FUNCTION public.set_payment_updated_at() SET search_path TO 'public';

-- ============================================================================
-- 7. REVOKE DANGEROUS / INTERNAL / UNSAFE RPC GRANTS
-- ============================================================================

REVOKE ALL ON FUNCTION public.declare_game_end(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.finish_game(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.calculate_rankings(text, bigint) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.calculate_score_for_player(text, bigint, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.calculate_player_round_penalty(text, bigint) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_profile_statistics(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_show(text, bigint, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.append_game_event(text, bigint, text, text, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.reshuffle_discard_pile(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.cleanup_finished_games() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.claim_full_refund(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.mark_stale_game_presence(integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.resolve_due_game_timeouts(integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.resolve_turn_timeout(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.cleanup_abandoned_game_rooms(integer, integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.check_email_exists(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_or_create_user(text, text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.backend_health() FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.claim_full_refund(uuid, uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.mark_stale_game_presence(integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.resolve_due_game_timeouts(integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.resolve_turn_timeout(text) TO service_role;
GRANT EXECUTE ON FUNCTION public.cleanup_abandoned_game_rooms(integer, integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.backend_health() TO service_role;

-- Authenticated gameplay RPC grants
GRANT EXECUTE ON FUNCTION public.assert_room_member(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_room_joker(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_draw_pile_count(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_public_game_snapshot(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_table(text, text, integer, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.join_game_room(text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.join_matchmaking(text, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.join_public_table(text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.toggle_ready(text, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.start_game(text, bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.draw_from_deck(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.draw_from_open_card(text, bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.discard_card(text, bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reorder_hand(text, bigint[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.unlock_joker_with_set(text, bigint[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.declare_and_end_game(text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_ai_game_statistics(integer, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.request_rematch(text, bigint) TO authenticated;
