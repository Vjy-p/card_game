-- Forward migration addressing Batch 4 audit findings across account deletion,
-- payment fulfilment, matchmaking/public tables, presence/turn timeouts, and scoring/show rules.

-- ============================================================================
-- 1. ACCOUNT DELETION FOREIGN KEYS (PRESERVE AUDITABLE PAYMENT RECORDS)
-- ============================================================================

ALTER TABLE public.payments
  ALTER COLUMN user_id DROP NOT NULL,
  DROP CONSTRAINT IF EXISTS payments_user_id_fkey,
  ADD CONSTRAINT payments_user_id_fkey
    FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.payment_refunds
  ALTER COLUMN user_id DROP NOT NULL,
  DROP CONSTRAINT IF EXISTS payment_refunds_user_id_fkey,
  ADD CONSTRAINT payment_refunds_user_id_fkey
    FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;

-- ============================================================================
-- 2. ATOMIC PAYMENT FULFILMENT (BACKFILL RAZORPAY PAYMENT ID WHEN MISSING)
-- ============================================================================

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
  v_coins_added integer := GREATEST(0, COALESCE(p_coins, 0));
  v_new_balance integer;
BEGIN
  SELECT *
  INTO v_payment
  FROM public.payments
  WHERE id = p_payment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'payment_not_found');
  END IF;

  IF p_user_id IS NULL OR v_payment.user_id IS DISTINCT FROM p_user_id THEN
    RETURN jsonb_build_object('success', false, 'error', 'user_mismatch');
  END IF;

  IF v_payment.fulfilment_status = 'completed' THEN
    IF (
      (v_payment.razorpay_payment_id IS NULL AND NULLIF(p_razorpay_payment_id, '') IS NOT NULL)
      OR (v_payment.signature IS NULL AND NULLIF(p_signature, '') IS NOT NULL)
      OR (v_payment.payment_method IS NULL AND NULLIF(p_payment_method, '') IS NOT NULL)
    ) THEN
      UPDATE public.payments
      SET
        razorpay_payment_id = COALESCE(razorpay_payment_id, NULLIF(p_razorpay_payment_id, '')),
        signature = COALESCE(signature, NULLIF(p_signature, '')),
        payment_method = COALESCE(payment_method, NULLIF(p_payment_method, '')),
        updated_at = now()
      WHERE id = v_payment.id;
    END IF;

    SELECT COALESCE(coins, 0) INTO v_new_balance
    FROM public.profiles
    WHERE id = p_user_id;

    RETURN jsonb_build_object(
      'success', true,
      'already_processed', true,
      'coins_added', 0,
      'coins', COALESCE(v_new_balance, 0)
    );
  END IF;

  IF v_coins_added > 0 THEN
    UPDATE public.profiles
    SET
      coins = COALESCE(coins, 0) + v_coins_added,
      updated_at = now()
    WHERE id = p_user_id
    RETURNING coins INTO v_new_balance;
  ELSE
    SELECT COALESCE(coins, 0) INTO v_new_balance
    FROM public.profiles
    WHERE id = p_user_id;
  END IF;

  UPDATE public.payments
  SET
    status = 'captured',
    fulfilment_status = 'completed',
    razorpay_payment_id = COALESCE(NULLIF(p_razorpay_payment_id, ''), razorpay_payment_id),
    signature = COALESCE(NULLIF(p_signature, ''), signature),
    razorpay_status = COALESCE(NULLIF(p_razorpay_status, ''), razorpay_status),
    payment_method = COALESCE(NULLIF(p_payment_method, ''), payment_method),
    paid_at = COALESCE(paid_at, now()),
    updated_at = now()
  WHERE id = v_payment.id;

  RETURN jsonb_build_object(
    'success', true,
    'already_processed', false,
    'coins_added', v_coins_added,
    'coins', COALESCE(v_new_balance, 0)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.fulfill_payment_and_credit_coins(uuid, uuid, text, text, text, text, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fulfill_payment_and_credit_coins(uuid, uuid, text, text, text, text, integer) TO service_role;

-- ============================================================================
-- 3. PROFILE CREATION & PLAYER RESULTS VIEW
-- ============================================================================

CREATE OR REPLACE FUNCTION public.get_or_create_profile(
  p_display_name text,
  p_email text,
  p_photo_url text
)
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_jwt_email text;
  v_email text;
  v_display_name text;
  v_photo_url text;
  v_profile public.profiles%ROWTYPE;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  v_jwt_email := NULLIF(trim(COALESCE(auth.jwt()->>'email', '')), '');
  v_email := COALESCE(
    v_jwt_email,
    NULLIF(trim(COALESCE(p_email, '')), ''),
    v_user_id::text || '@users.noreply.local'
  );
  v_display_name := COALESCE(
    NULLIF(left(trim(COALESCE(p_display_name, '')), 40), ''),
    NULLIF(left(split_part(v_email, '@', 1), 40), ''),
    'Player'
  );
  v_photo_url := NULLIF(trim(COALESCE(p_photo_url, '')), '');

  SELECT * INTO v_profile
  FROM public.profiles
  WHERE id = v_user_id;

  IF FOUND THEN
    IF v_jwt_email IS NOT NULL AND v_profile.email IS DISTINCT FROM v_jwt_email THEN
      BEGIN
        UPDATE public.profiles
        SET email = v_jwt_email, updated_at = now()
        WHERE id = v_user_id
        RETURNING * INTO v_profile;
      EXCEPTION WHEN unique_violation THEN
        NULL;
      END;
    END IF;
    RETURN v_profile;
  END IF;

  INSERT INTO public.profiles (id, display_name, email, photo_url)
  VALUES (v_user_id, v_display_name, v_email, v_photo_url)
  ON CONFLICT (id) DO NOTHING;

  SELECT * INTO v_profile
  FROM public.profiles
  WHERE id = v_user_id;

  RETURN v_profile;
END;
$$;

REVOKE ALL ON FUNCTION public.get_or_create_profile(text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_or_create_profile(text, text, text) TO authenticated, service_role;

CREATE OR REPLACE VIEW public.player_results
WITH (security_invoker = true) AS
SELECT
  p.id,
  p.room_id,
  p.display_name,
  p.score,
  p.final_rank,
  COALESCE(
    json_agg(gc ORDER BY gc.pile_position NULLS LAST, gc.id)
      FILTER (WHERE gc.id IS NOT NULL),
    '[]'::json
  ) AS cards
FROM public.players p
LEFT JOIN public.game_cards gc
  ON gc.owner_player_id = p.id
 AND gc.room_id = p.room_id
 AND gc.zone = 'player_hand'
GROUP BY p.id, p.room_id, p.display_name, p.score, p.final_rank;

REVOKE ALL ON TABLE public.player_results FROM PUBLIC, anon;
GRANT SELECT ON TABLE public.player_results TO authenticated;
GRANT ALL ON TABLE public.player_results TO service_role;

-- ============================================================================
-- 4. MATCHMAKING, PUBLIC TABLES & WAITING-ROOM SEAT / HOST MANAGEMENT
-- ============================================================================

CREATE OR REPLACE FUNCTION public._allocate_waiting_seat(
  p_room_id text,
  p_max_players integer
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_seat_index integer;
  v_evicted_id bigint;
BEGIN
  SELECT s INTO v_seat_index
  FROM generate_series(0, GREATEST(p_max_players - 1, 0)) AS s
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.players p
    WHERE p.room_id = p_room_id
      AND p.seat_index = s
  )
  ORDER BY s ASC
  LIMIT 1;

  IF v_seat_index IS NOT NULL THEN
    RETURN v_seat_index;
  END IF;

  -- Evict the stalest disconnected row if all seat indices are taken.
  SELECT p.id, p.seat_index INTO v_evicted_id, v_seat_index
  FROM public.players p
  WHERE p.room_id = p_room_id
    AND p.is_connected = false
  ORDER BY p.disconnected_at ASC NULLS FIRST, p.last_seen_at ASC, p.id ASC
  LIMIT 1;

  IF v_evicted_id IS NOT NULL THEN
    DELETE FROM public.players WHERE id = v_evicted_id;
    RETURN v_seat_index;
  END IF;

  SELECT COALESCE(MAX(seat_index), -1) + 1 INTO v_seat_index
  FROM public.players
  WHERE room_id = p_room_id;

  RETURN v_seat_index;
END;
$$;

REVOKE ALL ON FUNCTION public._allocate_waiting_seat(text, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public._allocate_waiting_seat(text, integer) TO service_role;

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
  v_display_name text;
  v_room public.rooms%ROWTYPE;
  v_connected_count integer;
  v_seat_index integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('join_public_table', 30, 60);

  v_display_name := trim(COALESCE(p_display_name, ''));
  IF char_length(v_display_name) < 1 OR char_length(v_display_name) > 40 THEN
    PERFORM public.raise_game_error('invalid_display_name', 'Display name must be 1 to 40 characters');
  END IF;

  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Public table not found');
  END IF;

  IF v_room.visibility NOT IN ('public', 'matchmaking') THEN
    PERFORM public.raise_game_error('room_not_public', 'Table is private');
  END IF;

  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('game_already_started', 'Table has already started');
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.players
    WHERE room_id = v_room.id AND user_id = v_user_id
  ) THEN
    UPDATE public.players
    SET
      display_name = v_display_name,
      is_connected = true,
      disconnected_at = NULL,
      last_seen_at = now()
    WHERE room_id = v_room.id AND user_id = v_user_id;
  ELSE
    SELECT COUNT(*) INTO v_connected_count
    FROM public.players
    WHERE room_id = v_room.id AND is_connected = true;

    IF v_connected_count >= v_room.max_players THEN
      PERFORM public.raise_game_error('room_full', 'Room is full');
    END IF;

    v_seat_index := public._allocate_waiting_seat(v_room.id, v_room.max_players);

    INSERT INTO public.players (
      room_id, user_id, display_name, seat_index, is_ready, is_connected, last_seen_at
    )
    VALUES (
      v_room.id,
      v_user_id,
      v_display_name,
      v_seat_index,
      (v_room.host_user_id = v_user_id),
      true,
      now()
    );
  END IF;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = v_room.id;

  RETURN public.get_room_lobby_snapshot(v_room.id);
END;
$$;

REVOKE ALL ON FUNCTION public.join_public_table(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_public_table(text, text) TO authenticated, service_role;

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
  v_display_name text;
  v_room public.rooms%ROWTYPE;
  v_seat_index integer;
  v_room_id text;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('join_matchmaking', 20, 60);

  v_display_name := trim(COALESCE(p_display_name, ''));
  IF char_length(v_display_name) < 1 OR char_length(v_display_name) > 40 THEN
    PERFORM public.raise_game_error('invalid_display_name', 'Display name must be 1 to 40 characters');
  END IF;

  IF p_max_players IS NULL OR p_max_players < 2 OR p_max_players > 10 THEN
    PERFORM public.raise_game_error('invalid_max_players', 'max_players must be between 2 and 10');
  END IF;

  -- Serialize queue selection/creation by table size. Without this lock,
  -- concurrent callers can SKIP LOCKED past the same available room and
  -- create separate underfilled matchmaking rooms.
  PERFORM pg_advisory_xact_lock(hashtext('matchmaking:' || p_max_players::text));

  SELECT r.* INTO v_room
  FROM public.rooms r
  WHERE r.visibility = 'matchmaking'
    AND r.game_status = 'waiting'
    AND r.max_players = p_max_players
    AND (
      EXISTS (
        SELECT 1 FROM public.players p
        WHERE p.room_id = r.id AND p.user_id = v_user_id
      )
      OR (
        SELECT COUNT(*) FROM public.players p
        WHERE p.room_id = r.id AND p.is_connected = true
      ) < r.max_players
    )
  ORDER BY r.created_at ASC
  FOR UPDATE OF r SKIP LOCKED
  LIMIT 1;

  IF FOUND THEN
    v_room_id := v_room.id;

    IF EXISTS (
      SELECT 1 FROM public.players
      WHERE room_id = v_room_id AND user_id = v_user_id
    ) THEN
      UPDATE public.players
      SET
        display_name = v_display_name,
        is_connected = true,
        disconnected_at = NULL,
        last_seen_at = now()
      WHERE room_id = v_room_id AND user_id = v_user_id;
    ELSE
      v_seat_index := public._allocate_waiting_seat(v_room_id, v_room.max_players);

      INSERT INTO public.players (
        room_id, user_id, display_name, seat_index, is_ready, is_connected, last_seen_at
      )
      VALUES (
        v_room_id,
        v_user_id,
        v_display_name,
        v_seat_index,
        (v_room.host_user_id = v_user_id),
        true,
        now()
      );
    END IF;

    UPDATE public.rooms
    SET revision = revision + 1, updated_at = now()
    WHERE id = v_room_id;

    RETURN public.get_room_lobby_snapshot(v_room_id);
  END IF;

  INSERT INTO public.rooms (
    join_code, host_user_id, max_players, visibility, table_name, revision
  )
  VALUES (
    public.generate_join_code(),
    v_user_id,
    p_max_players,
    'matchmaking',
    'Quick Match',
    1
  )
  RETURNING id INTO v_room_id;

  INSERT INTO public.players (
    room_id, user_id, display_name, seat_index, is_ready, is_connected, last_seen_at
  )
  VALUES (
    v_room_id, v_user_id, v_display_name, 0, true, true, now()
  );

  RETURN public.get_room_lobby_snapshot(v_room_id);
END;
$$;

REVOKE ALL ON FUNCTION public.join_matchmaking(text, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_matchmaking(text, integer) TO authenticated, service_role;

-- ============================================================================
-- 5. AUTO-DISCARD HELPER FOR TIMEOUTS & INVALID SHOWS + LEAVE_GAME FIX
-- ============================================================================

CREATE OR REPLACE FUNCTION public._auto_discard_one_card(
  p_room_id text,
  p_player_id bigint
)
RETURNS TABLE(card_id bigint, card_rank integer, card_suit text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_card public.game_cards%ROWTYPE;
  v_max_pile_pos integer;
BEGIN
  SELECT * INTO v_card
  FROM public.game_cards
  WHERE room_id = p_room_id
    AND owner_player_id = p_player_id
    AND zone = 'player_hand'
  ORDER BY pile_position DESC NULLS LAST, id DESC
  LIMIT 1
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN;
  END IF;

  SELECT COALESCE(MAX(pile_position), -1) INTO v_max_pile_pos
  FROM public.game_cards
  WHERE room_id = p_room_id
    AND zone = 'discard_pile';

  UPDATE public.game_cards
  SET
    zone = 'discard_pile',
    owner_player_id = NULL,
    pile_position = v_max_pile_pos + 1
  WHERE id = v_card.id;

  UPDATE public.players
  SET card_count = GREATEST(0, card_count - 1)
  WHERE id = p_player_id;

  UPDATE public.rooms
  SET
    open_card_id = v_card.id,
    open_card_rank = v_card.rank::text,
    open_card_suit = v_card.suit
  WHERE id = p_room_id;

  card_id := v_card.id;
  card_rank := v_card.rank;
  card_suit := v_card.suit;
  RETURN NEXT;
END;
$$;

REVOKE ALL ON FUNCTION public._auto_discard_one_card(text, bigint) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public._auto_discard_one_card(text, bigint) TO service_role;

CREATE OR REPLACE FUNCTION public.leave_game(
  p_room_id text,
  p_expected_revision bigint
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
  v_next_host public.players%ROWTYPE;
  v_next_player public.players%ROWTYPE;
  v_connected_count integer;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', true, 'room_deleted', true);
  END IF;

  IF p_expected_revision IS NOT NULL AND v_room.revision <> p_expected_revision THEN
    PERFORM public.raise_game_error('revision_conflict', 'Room state has changed');
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_room_member', 'Player is not in this room');
  END IF;

  IF v_room.game_status = 'waiting' THEN
    DELETE FROM public.players WHERE id = v_player.id;

    SELECT * INTO v_next_host
    FROM public.players
    WHERE room_id = p_room_id
      AND is_connected = true
    ORDER BY seat_index ASC, id ASC
    LIMIT 1;

    IF NOT FOUND THEN
      DELETE FROM public.rooms WHERE id = p_room_id;
      RETURN jsonb_build_object('success', true, 'room_deleted', true);
    END IF;

    IF v_room.host_user_id = v_user_id THEN
      UPDATE public.players
      SET is_ready = true
      WHERE id = v_next_host.id;

      UPDATE public.rooms
      SET
        host_user_id = v_next_host.user_id,
        revision = revision + 1,
        updated_at = now()
      WHERE id = p_room_id;
    ELSE
      UPDATE public.rooms
      SET revision = revision + 1, updated_at = now()
      WHERE id = p_room_id;
    END IF;

    RETURN jsonb_build_object(
      'success', true,
      'room_deleted', false,
      'new_host_user_id', v_next_host.user_id
    );
  END IF;

  UPDATE public.players
  SET
    is_connected = false,
    disconnected_at = now()
  WHERE id = v_player.id;

  IF v_room.game_status = 'playing' THEN
    SELECT COUNT(*) INTO v_connected_count
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true;

    IF v_connected_count < 2 THEN
      PERFORM public.finish_game(p_room_id);
      RETURN jsonb_build_object('success', true, 'room_deleted', false);
    END IF;

    IF v_room.current_player_id = v_player.id THEN
      IF v_room.turn_phase = 'must_discard' THEN
        PERFORM public._auto_discard_one_card(p_room_id, v_player.id);
      END IF;

      v_next_player := public.next_connected_player(p_room_id, v_player.seat_index);

      UPDATE public.rooms
      SET
        current_player_id = v_next_player.id,
        turn_phase = 'must_draw',
        turn_deadline = now() + make_interval(secs => COALESCE(v_room.timeout_seconds, 30)),
        revision = revision + 1,
        updated_at = now()
      WHERE id = p_room_id;
    ELSE
      UPDATE public.rooms
      SET revision = revision + 1, updated_at = now()
      WHERE id = p_room_id;
    END IF;
  END IF;

  RETURN jsonb_build_object('success', true, 'room_deleted', false);
END;
$$;

REVOKE ALL ON FUNCTION public.leave_game(text, bigint) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.leave_game(text, bigint) TO authenticated, service_role;

-- ============================================================================
-- 6. SHOW VALIDATION, 6-OF-A-KIND SCORING, FINISH_GAME & TIMEOUT FIXES
-- ============================================================================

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
  v_secret public.room_secrets%ROWTYPE;
  v_joker_rank integer;
  v_joker_unlocked boolean;
  v_fourth_used boolean := false;
  v_seen_ids bigint[] := ARRAY[]::bigint[];
  v_group jsonb;
  v_group_ids bigint[];
  v_group_size integer;
  v_card_id bigint;
  v_found_count integer;
  v_natural_count integer;
  v_joker_count integer;
  v_distinct_natural_ranks integer;
  v_distinct_all_ranks integer;
BEGIN
  IF p_grouped_card_ids IS NULL OR jsonb_typeof(p_grouped_card_ids) <> 'array' THEN
    RETURN false;
  END IF;

  IF jsonb_array_length(p_grouped_card_ids) <> 4 THEN
    RETURN false;
  END IF;

  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE id = p_player_id AND room_id = p_room_id;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;
  v_joker_rank := COALESCE(v_secret.joker_rank, v_room.joker_rank);
  v_joker_unlocked := COALESCE(v_player.is_joker_unlocked, false) AND v_joker_rank IS NOT NULL;

  FOR v_group IN SELECT * FROM jsonb_array_elements(p_grouped_card_ids)
  LOOP
    IF jsonb_typeof(v_group) <> 'array' THEN
      RETURN false;
    END IF;

    BEGIN
      SELECT ARRAY(SELECT value::bigint FROM jsonb_array_elements_text(v_group) AS value)
      INTO v_group_ids;
    EXCEPTION WHEN OTHERS THEN
      RETURN false;
    END;

    v_group_size := COALESCE(array_length(v_group_ids, 1), 0);
    IF v_group_size NOT IN (3, 4) THEN
      RETURN false;
    END IF;

    FOREACH v_card_id IN ARRAY v_group_ids
    LOOP
      IF v_card_id = ANY(v_seen_ids) THEN
        RETURN false;
      END IF;
      v_seen_ids := array_append(v_seen_ids, v_card_id);
    END LOOP;

    SELECT
      COUNT(*)::integer,
      COUNT(*) FILTER (WHERE NOT (v_joker_unlocked AND rank = v_joker_rank))::integer,
      COUNT(*) FILTER (WHERE v_joker_unlocked AND rank = v_joker_rank)::integer,
      COUNT(DISTINCT rank) FILTER (WHERE NOT (v_joker_unlocked AND rank = v_joker_rank))::integer,
      COUNT(DISTINCT rank)::integer
    INTO
      v_found_count,
      v_natural_count,
      v_joker_count,
      v_distinct_natural_ranks,
      v_distinct_all_ranks
    FROM public.game_cards
    WHERE room_id = p_room_id
      AND owner_player_id = p_player_id
      AND zone = 'player_hand'
      AND id = ANY(v_group_ids);

    IF v_found_count <> v_group_size THEN
      RETURN false;
    END IF;

    IF v_group_size = 4 THEN
      -- Allow 4 natural cards OR 4 pure joker-rank cards as the single 4-card set.
      IF v_fourth_used
         OR v_distinct_all_ranks <> 1
         OR NOT ((v_natural_count = 4 AND v_joker_count = 0)
              OR (v_natural_count = 0 AND v_joker_count = 4)) THEN
        RETURN false;
      END IF;
      v_fourth_used := true;
    ELSE
      IF v_joker_unlocked THEN
        IF v_distinct_natural_ranks > 1 THEN
          RETURN false;
        END IF;
      ELSE
        IF v_distinct_all_ranks <> 1 THEN
          RETURN false;
        END IF;
      END IF;
    END IF;
  END LOOP;

  RETURN COALESCE(array_length(v_seen_ids, 1), 0) = 13 AND v_fourth_used;
END;
$$;

REVOKE ALL ON FUNCTION public.validate_show(text, bigint, jsonb) FROM PUBLIC, anon, authenticated;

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
  v_secret public.room_secrets%ROWTYPE;
  v_joker_rank integer;
  v_joker_unlocked boolean;
  v_remaining_jokers integer := 0;
  v_fourth_card_used boolean := false;
  v_score integer := 0;
  v_rank_row RECORD;
  v_count integer;
  v_take integer;
  v_res RECORD;
BEGIN
  SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id;
  IF NOT FOUND THEN
    RETURN 0;
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE id = p_player_id AND room_id = p_room_id;
  IF NOT FOUND THEN
    RETURN 0;
  END IF;

  SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;
  v_joker_rank := COALESCE(v_secret.joker_rank, v_room.joker_rank);
  v_joker_unlocked := COALESCE(v_player.is_joker_unlocked, false) AND v_joker_rank IS NOT NULL;

  IF v_joker_unlocked THEN
    SELECT COUNT(*)::integer INTO v_remaining_jokers
    FROM public.game_cards
    WHERE room_id = p_room_id
      AND owner_player_id = p_player_id
      AND zone = 'player_hand'
      AND rank = v_joker_rank;
  END IF;

  FOR v_rank_row IN
    SELECT rank, COUNT(*)::integer AS cnt
    FROM public.game_cards
    WHERE room_id = p_room_id
      AND owner_player_id = p_player_id
      AND zone = 'player_hand'
      AND NOT (v_joker_unlocked AND rank = v_joker_rank)
    GROUP BY rank
    ORDER BY cnt DESC, rank DESC
  LOOP
    v_count := v_rank_row.cnt;
    WHILE v_count > 0 LOOP
      IF v_count >= 4 AND NOT v_fourth_card_used AND v_count <> 6 THEN
        v_take := 4;
      ELSIF v_count = 6 THEN
        v_take := 3;
      ELSIF v_count >= 3 THEN
        v_take := 3;
      ELSE
        v_take := v_count;
      END IF;

      SELECT * INTO v_res
      FROM public.process_rank_group(v_take, v_remaining_jokers, v_fourth_card_used);

      v_score := v_score + COALESCE(v_res.earned_score, 0);
      v_remaining_jokers := COALESCE(v_res.remaining_jokers, v_remaining_jokers);
      v_fourth_card_used := COALESCE(v_res.fourth_card_used, v_fourth_card_used);
      v_count := v_count - v_take;
    END LOOP;
  END LOOP;

  WHILE v_remaining_jokers >= 3 LOOP
    IF v_remaining_jokers >= 4 AND NOT v_fourth_card_used AND v_remaining_jokers <> 6 THEN
      v_take := 4;
      v_score := v_score + 20;
      v_fourth_card_used := true;
    ELSE
      v_take := 3;
      v_score := v_score + 20;
    END IF;
    v_remaining_jokers := v_remaining_jokers - v_take;
  END LOOP;

  IF p_is_show_called_player THEN
    v_score := v_score + 40;
  END IF;

  RETURN v_score;
END;
$$;

REVOKE ALL ON FUNCTION public.calculate_score_for_player(text, bigint, boolean) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.finish_game(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_secret public.room_secrets%ROWTYPE;
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.players
    WHERE room_id = p_room_id AND final_rank IS NULL
  ) THEN
    PERFORM public.calculate_rankings(p_room_id, NULL);
  END IF;

  SELECT * INTO v_secret FROM public.room_secrets WHERE room_id = p_room_id;

  UPDATE public.rooms
  SET
    game_status = 'finished',
    current_player_id = NULL,
    turn_phase = NULL,
    turn_deadline = NULL,
    joker_zone = 'revealed',
    joker_card_id = COALESCE(joker_card_id, v_secret.joker_card_id),
    joker_rank = COALESCE(joker_rank, v_secret.joker_rank),
    joker_suit = COALESCE(joker_suit, v_secret.joker_suit),
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id;
END;
$$;

REVOKE ALL ON FUNCTION public.finish_game(text) FROM PUBLIC, anon, authenticated;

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
  v_next_player public.players%ROWTYPE;
  v_valid boolean;
  v_new_rev bigint;
BEGIN
  IF v_user_id IS NULL THEN
    PERFORM public.raise_game_error('unauthenticated', 'Authentication required');
  END IF;

  PERFORM public.enforce_rpc_rate_limit('declare_and_end_game', 10, 60);

  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Room not found');
  END IF;

  IF v_room.game_status <> 'playing' THEN
    PERFORM public.raise_game_error('game_not_active', 'Game is not currently active');
  END IF;

  SELECT * INTO v_player
  FROM public.players
  WHERE room_id = p_room_id AND user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('not_room_member', 'Player is not in this room');
  END IF;

  IF v_room.current_player_id <> v_player.id THEN
    PERFORM public.raise_game_error('not_your_turn', 'Only the active player can declare');
  END IF;

  v_valid := public.validate_show(p_room_id, v_player.id, p_grouped_card_ids);

  IF NOT v_valid THEN
    UPDATE public.players
    SET score = COALESCE(score, 0) - 40
    WHERE id = v_player.id;

    IF v_room.turn_phase = 'must_discard' THEN
      PERFORM public._auto_discard_one_card(p_room_id, v_player.id);
    END IF;

    v_next_player := public.next_connected_player(p_room_id, v_player.seat_index);

    UPDATE public.rooms
    SET
      current_player_id = v_next_player.id,
      turn_phase = 'must_draw',
      turn_deadline = now() + make_interval(secs => COALESCE(v_room.timeout_seconds, 30)),
      revision = revision + 1,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING revision INTO v_new_rev;

    PERFORM public.append_game_event(
      p_room_id,
      v_new_rev,
      'invalid_show',
      format('%s declared an invalid show (-40 penalty)', v_player.display_name),
      jsonb_build_object('player_id', v_player.id, 'penalty', 40)
    );

    RETURN jsonb_build_object(
      'success', false,
      'penalty', 40,
      'message', 'Invalid sets declared. 40 point penalty applied.'
    );
  END IF;

  PERFORM public.calculate_rankings(p_room_id, v_player.id);
  PERFORM public.finish_game(p_room_id);

  RETURN jsonb_build_object('success', true);
END;
$$;

REVOKE ALL ON FUNCTION public.declare_and_end_game(text, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.declare_and_end_game(text, jsonb) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.resolve_turn_timeout(p_room_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
  v_current public.players%ROWTYPE;
  v_next public.players%ROWTYPE;
  v_new_rev bigint;
BEGIN
  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('resolved', false, 'reason', 'room_not_found');
  END IF;

  IF v_room.game_status <> 'playing' OR v_room.turn_deadline IS NULL OR v_room.turn_deadline > now() THEN
    RETURN jsonb_build_object('resolved', false, 'reason', 'not_timed_out');
  END IF;

  SELECT * INTO v_current
  FROM public.players
  WHERE id = v_room.current_player_id AND room_id = p_room_id
  FOR UPDATE;

  IF v_room.turn_phase = 'must_discard' AND v_current.id IS NOT NULL THEN
    PERFORM public._auto_discard_one_card(p_room_id, v_current.id);
  END IF;

  v_next := public.next_connected_player(p_room_id, COALESCE(v_current.seat_index, -1));

  IF v_next.id IS NULL THEN
    PERFORM public.finish_game(p_room_id);
    RETURN jsonb_build_object('resolved', true, 'finished', true);
  END IF;

  UPDATE public.rooms
  SET
    current_player_id = v_next.id,
    turn_phase = 'must_draw',
    turn_deadline = now() + make_interval(secs => COALESCE(v_room.timeout_seconds, 30)),
    revision = revision + 1,
    updated_at = now()
  WHERE id = p_room_id
  RETURNING revision INTO v_new_rev;

  PERFORM public.append_game_event(
    p_room_id,
    v_new_rev,
    'turn_timeout',
    format('Turn timed out; play moved to %s', v_next.display_name),
    jsonb_build_object('previous_player_id', v_room.current_player_id, 'next_player_id', v_next.id)
  );

  RETURN jsonb_build_object(
    'resolved', true,
    'next_player_id', v_next.id,
    'revision', v_new_rev
  );
END;
$$;

REVOKE ALL ON FUNCTION public.resolve_turn_timeout(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.resolve_turn_timeout(text) TO service_role;
