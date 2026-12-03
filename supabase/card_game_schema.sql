


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";





SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."game_events" (
    "id" bigint NOT NULL,
    "room_id" "text" NOT NULL,
    "revision" bigint NOT NULL,
    "event_type" "text" NOT NULL,
    "message" "text" NOT NULL,
    "payload" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."game_events" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."append_game_event"("p_room_id" "text", "p_revision" bigint, "p_event_type" "text", "p_message" "text", "p_payload" "jsonb" DEFAULT '{}'::"jsonb") RETURNS "public"."game_events"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_event public.game_events;
begin
  insert into public.game_events(
    room_id, revision, event_type, message, payload
  ) values (
    p_room_id,
    p_revision,
    p_event_type,
    p_message,
    coalesce(p_payload, '{}'::jsonb) || jsonb_build_object('revision', p_revision)
  )
  returning * into v_event;

  return v_event;
end;
$$;


ALTER FUNCTION "public"."append_game_event"("p_room_id" "text", "p_revision" bigint, "p_event_type" "text", "p_message" "text", "p_payload" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."backend_health"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  return jsonb_build_object(
    'status', 'ok',
    'checked_at', now(),
    'rooms', (select count(*) from public.rooms),
    'players', (select count(*) from public.players),
    'stale_command_receipts', (
      select count(*) from public.game_command_receipts
      where created_at < now() - interval '24 hours'
    ),
    'due_turn_timeouts', (
      select count(*) from public.rooms
      where game_status = 'playing'
        and turn_deadline is not null
        and turn_deadline <= now()
    )
  );
end;
$$;


ALTER FUNCTION "public"."backend_health"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_player_round_penalty"("p_room_id" "text", "p_player_id" bigint) RETURNS integer
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(
    sum(
      case
        when c.rank = 1 then 10
        when c.rank between 11 and 13 then 10
        else least(c.rank, 10)
      end
    ),
    0
  )::integer
  from public.game_cards c
  where c.room_id = p_room_id
    and c.owner_player_id = p_player_id
    and c.zone = 'player_hand';
$$;


ALTER FUNCTION "public"."calculate_player_round_penalty"("p_room_id" "text", "p_player_id" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_rankings"("p_room_id" "text", "p_winner_player_id" bigint) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_player record;
    v_score integer;
BEGIN
    -- Calculate score for every player.
    FOR v_player IN
        SELECT id
        FROM public.players
        WHERE room_id::text = p_room_id::text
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

    -- Assign rankings (highest score first).
    WITH ranked AS (
        SELECT
            id,
            ROW_NUMBER() OVER (
                ORDER BY score DESC,
                         card_count DESC,
                         seat_index ASC
            ) AS new_rank
        FROM public.players
        WHERE room_id::text = p_room_id::text
    )
    UPDATE public.players p
    SET final_rank = r.new_rank
    FROM ranked r
    WHERE p.id = r.id;

END;
$$;


ALTER FUNCTION "public"."calculate_rankings"("p_room_id" "text", "p_winner_player_id" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_score_for_player"("p_room_id" "text", "p_player_id" bigint, "p_is_show_called_player" boolean DEFAULT false) RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_room public.rooms%ROWTYPE;
    v_player public.players%ROWTYPE;

    v_total_score integer := 0;
    v_remaining_jokers integer := 0;
    v_fourth_card_used boolean := false;

    v_rank integer;
    v_count integer;

    v_result record;
BEGIN
    --------------------------------------------------------------------
    -- Load room/player
    --------------------------------------------------------------------
    SELECT *
    INTO v_room
    FROM public.rooms
    WHERE id::text = p_room_id::text;

    SELECT *
    INTO v_player
    FROM public.players
    WHERE id = p_player_id;

    --------------------------------------------------------------------
    -- Count all usable jokers
    --------------------------------------------------------------------
    IF v_player.is_joker_unlocked THEN
        SELECT COUNT(*)
        INTO v_remaining_jokers
        FROM public.game_cards
        WHERE owner_player_id = p_player_id
          AND zone='player_hand'
          AND rank = v_room.joker_rank;
    END IF;

    --------------------------------------------------------------------
    -- Process natural groups (largest first)
    --------------------------------------------------------------------
    FOR v_rank,v_count IN
        SELECT
            rank,
            COUNT(*)::int
        FROM public.game_cards
        WHERE owner_player_id = p_player_id
          AND zone='player_hand'
          AND (
                NOT v_player.is_joker_unlocked
                OR rank <> v_room.joker_rank
              )
        GROUP BY rank
        ORDER BY COUNT(*) DESC, rank DESC
    LOOP

        SELECT *
        INTO v_result
        FROM public.process_rank_group(
            v_count,
            v_remaining_jokers,
            v_fourth_card_used
        );

        v_total_score :=
            v_total_score + v_result.earned_score;

        v_remaining_jokers :=
            v_result.remaining_jokers;

        v_fourth_card_used :=
            v_result.fourth_card_used;

    END LOOP;

    --------------------------------------------------------------------
    -- Remaining joker bonus
    --------------------------------------------------------------------
    IF v_remaining_jokers >= 6 THEN
        v_total_score := v_total_score + 40;
    ELSIF v_remaining_jokers > 3 THEN
        v_total_score := v_total_score + 30;
    ELSIF v_remaining_jokers = 3 THEN
        v_total_score := v_total_score + 20;
    END IF;

    --------------------------------------------------------------------
    -- Successful show bonus
    --------------------------------------------------------------------
    IF p_is_show_called_player THEN
        v_total_score := v_total_score + 40;
    END IF;

    RETURN v_total_score;
END;
$$;


ALTER FUNCTION "public"."calculate_score_for_player"("p_room_id" "text", "p_player_id" bigint, "p_is_show_called_player" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."calculate_set_score"("p_count" integer, "p_joker_count" integer, "p_fourth_card_used" boolean, "p_current_score" integer) RETURNS "jsonb"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
    v_score integer := p_current_score;
    v_joker_count integer := p_joker_count;
    v_fourth_card_used boolean := p_fourth_card_used;
BEGIN
    IF p_count = 4 THEN
        IF NOT v_fourth_card_used THEN
            -- First Fourth Card
            v_score := v_score + 20;
            v_fourth_card_used := TRUE;
        ELSE
            -- Pure Set
            v_score := v_score + 20;

            -- Leftover card (using Jokers)
            IF v_joker_count >= 2 THEN
                v_score := v_score + 15;
                v_joker_count := v_joker_count - 2;
            END IF;
        END IF;

    ELSIF p_count = 3 THEN
        v_score := v_score + 20;

    ELSIF p_count = 2 THEN
        IF v_joker_count >= 1 THEN
            v_score := v_score + 15;
            v_joker_count := v_joker_count - 1;
        ELSE
            v_score := v_score + 10;
        END IF;

    ELSIF p_count = 1 THEN
        IF v_joker_count >= 2 THEN
            v_score := v_score + 15;
            v_joker_count := v_joker_count - 2;
        END IF;
    END IF;

    -- Return all updated values so they can be used in the main function
    RETURN jsonb_build_object(
        'new_score', v_score,
        'remaining_jokers', v_joker_count,
        'fourth_card_used', v_fourth_card_used
    );
END;
$$;


ALTER FUNCTION "public"."calculate_set_score"("p_count" integer, "p_joker_count" integer, "p_fourth_card_used" boolean, "p_current_score" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."check_email_exists"("p_email" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1
        FROM public.users
        WHERE lower(email) = lower(p_email)
    );
END;
$$;


ALTER FUNCTION "public"."check_email_exists"("p_email" "text") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."payments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "client_request_id" "uuid" NOT NULL,
    "razorpay_order_id" "text",
    "razorpay_payment_id" "text",
    "amount" bigint NOT NULL,
    "currency" "text" DEFAULT 'INR'::"text" NOT NULL,
    "status" "text" DEFAULT 'created'::"text" NOT NULL,
    "razorpay_status" "text",
    "payment_method" "text",
    "signature" "text",
    "error_code" "text",
    "error_description" "text",
    "error_reason" "text",
    "receipt" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "paid_at" timestamp with time zone,
    "failed_at" timestamp with time zone,
    "fulfilment_status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "amount_refunded" bigint DEFAULT 0 NOT NULL,
    "refund_status" "text" DEFAULT 'none'::"text" NOT NULL,
    "refund_requested_at" timestamp with time zone,
    CONSTRAINT "payments_amount_check" CHECK (("amount" > 0)),
    CONSTRAINT "payments_currency_check" CHECK (("currency" = 'INR'::"text")),
    CONSTRAINT "payments_fulfilment_status_check" CHECK (("fulfilment_status" = ANY (ARRAY['pending'::"text", 'processing'::"text", 'completed'::"text", 'failed'::"text"]))),
    CONSTRAINT "payments_status_check" CHECK (("status" = ANY (ARRAY['created'::"text", 'checkout_started'::"text", 'pending'::"text", 'authorized'::"text", 'captured'::"text", 'failed'::"text", 'cancelled'::"text", 'refunded'::"text", 'refund_pending'::"text", 'refund_failed'::"text"])))
);


ALTER TABLE "public"."payments" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."claim_full_refund"("p_payment_id" "uuid", "p_user_id" "uuid") RETURNS "public"."payments"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
    v_payment public.payments;
begin

    select *
    into v_payment
    from public.payments
    where id = p_payment_id
      and user_id = p_user_id
    for update;

    if not found then
        raise exception 'payment_not_found';
    end if;

    if v_payment.status <> 'captured' then
        raise exception 'payment_not_refundable';
    end if;

    if v_payment.razorpay_payment_id is null then
        raise exception 'razorpay_payment_id_missing';
    end if;

    if coalesce(v_payment.amount_refunded, 0)
       >= v_payment.amount then
        raise exception 'already_refunded';
    end if;

    if v_payment.refund_requested_at is not null then
        raise exception 'refund_already_requested';
    end if;

    update public.payments
    set
        refund_requested_at = now(),
        updated_at = now()
    where id = p_payment_id
    returning *
    into v_payment;

    return v_payment;

end;
$$;


ALTER FUNCTION "public"."claim_full_refund"("p_payment_id" "uuid", "p_user_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."cleanup_abandoned_game_rooms"("p_older_than_hours" integer DEFAULT 24, "p_limit" integer DEFAULT 100) RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_count integer;
begin
  with doomed as (
    select id
    from public.rooms
    where game_status in ('abandoned', 'finished')
      and updated_at < now() - make_interval(hours => p_older_than_hours)
    order by updated_at
    limit greatest(1, least(p_limit, 500))
  )
  delete from public.rooms r
  using doomed d
  where r.id = d.id;

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;


ALTER FUNCTION "public"."cleanup_abandoned_game_rooms"("p_older_than_hours" integer, "p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."cleanup_backend_operational_data"() RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_receipts integer;
  v_rate_buckets integer;
  v_audit_rows integer;
begin
  delete from public.game_command_receipts
    where created_at < now() - interval '24 hours';
  get diagnostics v_receipts = row_count;

  delete from public.rpc_rate_limits
    where updated_at < now() - interval '1 day';
  get diagnostics v_rate_buckets = row_count;

  delete from public.backend_audit_log
    where created_at < now() - interval '30 days';
  get diagnostics v_audit_rows = row_count;

  return jsonb_build_object(
    'deleted_command_receipts', v_receipts,
    'deleted_rate_limit_buckets', v_rate_buckets,
    'deleted_audit_rows', v_audit_rows
  );
end;
$$;


ALTER FUNCTION "public"."cleanup_backend_operational_data"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."cleanup_finished_games"() RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    -- Remove FK references first
    UPDATE public.rooms
    SET
        joker_card_id = NULL,
        open_card_id = NULL,
        joker_rank = NULL,
        joker_suit = NULL,
        open_card_rank = NULL,
        open_card_suit = NULL
    WHERE game_status = 'finished'
      AND updated_at < NOW() - INTERVAL '2 hours';

    -- Delete cards
    DELETE FROM public.game_cards gc
    USING public.rooms r
    WHERE gc.room_id = r.id
      AND r.game_status = 'finished'
      AND r.updated_at < NOW() - INTERVAL '2 hours';

    -- Delete players
    DELETE FROM public.players p
    USING public.rooms r
    WHERE p.room_id = r.id
      AND r.game_status = 'finished'
      AND r.updated_at < NOW() - INTERVAL '2 hours';

    -- Delete rooms
    DELETE FROM public.rooms
    WHERE game_status = 'finished'
      AND updated_at < NOW() - INTERVAL '2 hours';
END;
$$;


ALTER FUNCTION "public"."cleanup_finished_games"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."create_table"("p_display_name" "text", "p_table_name" "text", "p_max_players" integer DEFAULT 4, "p_visibility" "text" DEFAULT 'private'::"text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_room_id text;
BEGIN
    --------------------------------------------------------------------------
    -- Authentication
    --------------------------------------------------------------------------
    IF v_user_id IS NULL THEN
        PERFORM public.raise_game_error(
            'unauthenticated',
            'Authentication required'
        );
    END IF;

    --------------------------------------------------------------------------
    -- Validation
    --------------------------------------------------------------------------
    p_display_name := trim(coalesce(p_display_name, ''));

    IF p_display_name = '' THEN
        PERFORM public.raise_game_error(
            'invalid_display_name',
            'Display name is required'
        );
    END IF;

    p_table_name := nullif(trim(coalesce(p_table_name, '')), '');

    IF p_max_players < 2 OR p_max_players > 10 THEN
        PERFORM public.raise_game_error(
            'invalid_player_limit',
            'Player limit must be between 2 and 10'
        );
    END IF;

    IF p_visibility NOT IN ('public', 'private') THEN
        PERFORM public.raise_game_error(
            'invalid_visibility',
            'Invalid table visibility'
        );
    END IF;

    --------------------------------------------------------------------------
    -- Rate Limit
    --------------------------------------------------------------------------
    PERFORM public.enforce_rpc_rate_limit(
        'create_table',
        10,
        60
    );

    --------------------------------------------------------------------------
    -- Create Room
    --------------------------------------------------------------------------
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
    RETURNING id
    INTO v_room_id;

    --------------------------------------------------------------------------
    -- Host Player
    --------------------------------------------------------------------------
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
    auth.jwt()->>'email',
    p_display_name,
    0,
    true
);

    --------------------------------------------------------------------------
    -- Return Lobby Snapshot
    --------------------------------------------------------------------------
    RETURN public.get_room_lobby_snapshot(v_room_id);

EXCEPTION
    WHEN unique_violation THEN
        PERFORM public.raise_game_error(
            'duplicate_room',
            'Unable to create room'
        );

    WHEN foreign_key_violation THEN
        PERFORM public.raise_game_error(
            'invalid_user',
            'User does not exist'
        );

    WHEN OTHERS THEN
    RAISE LOG
        'create_table() failed. user=%, error=%',
        v_user_id,
        SQLERRM;

    RAISE;

END;
$$;


ALTER FUNCTION "public"."create_table"("p_display_name" "text", "p_table_name" "text", "p_max_players" integer, "p_visibility" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."debug_auth"() RETURNS "jsonb"
    LANGUAGE "plpgsql"
    AS $$
begin
    return jsonb_build_object(
        'uid', auth.uid(),
        'jwt', auth.jwt(),
        'role', current_setting('request.jwt.claim.role', true),
        'sub', current_setting('request.jwt.claim.sub', true)
    );
end;
$$;


ALTER FUNCTION "public"."debug_auth"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."declare_and_end_game"("p_room_id" "text", "p_grouped_card_ids" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_room public.rooms%ROWTYPE;
    v_player public.players%ROWTYPE;
    v_valid boolean;
BEGIN
    --------------------------------------------------------------------
    -- Lock room and load caller
    --------------------------------------------------------------------
    SELECT *
    INTO v_room
    FROM public.rooms
    WHERE id::text = p_room_id::text
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Room not found'
        );
    END IF;

    SELECT *
    INTO v_player
    FROM public.players
    WHERE room_id::text = p_room_id::text
      AND user_id = v_user_id;

    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Player not found'
        );
    END IF;

    --------------------------------------------------------------------
    -- Turn validation
    --------------------------------------------------------------------
    IF v_room.current_player_id <> v_player.id THEN
        RETURN jsonb_build_object(
            'success', false,
            'message', 'Not your turn'
        );
    END IF;

    --------------------------------------------------------------------
    -- Validate submitted groups
    --------------------------------------------------------------------
    v_valid := public.validate_show(
        p_room_id,
        v_player.id,
        p_grouped_card_ids
    );

    --------------------------------------------------------------------
    -- Wrong show
    --------------------------------------------------------------------
    IF NOT v_valid THEN

        UPDATE public.players
        SET score = score + 80
        WHERE id = v_player.id;

        UPDATE public.rooms
        SET
            revision = revision + 1,
            updated_at = now()
        WHERE id::text = p_room_id::text;

        RETURN jsonb_build_object(
            'success', false,
            'message', 'Invalid declaration',
            'penalty', 80
        );
    END IF;

    --------------------------------------------------------------------
    -- Calculate scores and rankings
    --------------------------------------------------------------------
    PERFORM public.calculate_rankings(
        p_room_id,
        v_player.id
    );

    --------------------------------------------------------------------
    -- Update profile statistics
    --------------------------------------------------------------------

    PERFORM public.update_profile_statistics(
        p_room_id
    );

    --------------------------------------------------------------------
    -- Finish game
    --------------------------------------------------------------------
    PERFORM public.finish_game(
        p_room_id
    );

    --------------------------------------------------------------------
    -- Return final standings
    --------------------------------------------------------------------
    RETURN jsonb_build_object(
        'success', true,
        'winner_player_id', v_player.id,
        'rankings',
        (
            SELECT jsonb_agg(
                jsonb_build_object(
                    'player_id', id,
                    'score', score,
                    'rank', final_rank
                )
                ORDER BY final_rank
            )
            FROM public.players
            WHERE room_id::text = p_room_id::text
        )
    );
END;
$$;


ALTER FUNCTION "public"."declare_and_end_game"("p_room_id" "text", "p_grouped_card_ids" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."declare_game_end"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    -- 1. Mark Game as Finished
    UPDATE public.rooms 
    SET game_status = 'finished', updated_at = NOW() 
    WHERE id = p_room_id;

    -- 2. Logic to calculate ranking based on points
    -- This is a simplified version; you can expand with your RuleEngine logic
    UPDATE public.players
    SET seat_index = r.rank_pos -- Reusing seat_index or a new score column
    FROM (
        SELECT id, ROW_NUMBER() OVER (ORDER BY card_count ASC) as rank_pos
        FROM public.players WHERE room_id = p_room_id
    ) r
    WHERE public.players.id = r.id;

    RETURN jsonb_build_object('status', 'finished');
END;
$$;


ALTER FUNCTION "public"."declare_game_end"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."discard_card"("p_room_id" "text", "p_card_id" bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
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
    SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM public.raise_game_error('room_not_found', 'Room not found');
    END IF;

    SELECT * INTO v_player FROM public.players WHERE room_id = p_room_id AND user_id = v_user_id;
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
        WHERE id = p_card_id AND room_id = p_room_id
          AND owner_player_id = v_player.id AND zone = 'player_hand'
    ) THEN
        PERFORM public.raise_game_error('invalid_card', 'You do not own this card');
    END IF;

    SELECT COALESCE(MAX(pile_position), 0) INTO v_max_pile_pos
    FROM public.game_cards WHERE room_id = p_room_id AND zone = 'discard_pile';

    UPDATE public.game_cards
    SET zone = 'discard_pile', owner_player_id = NULL, pile_position = v_max_pile_pos + 1
    WHERE id = p_card_id
    RETURNING rank, suit INTO v_card_rank, v_card_suit;

    UPDATE public.players SET card_count = card_count - 1 WHERE id = v_player.id;

    SELECT id INTO v_next_player_id
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true
      AND seat_index > v_player.seat_index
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
        open_card_rank = v_card_rank,
        open_card_suit = v_card_suit,
        current_player_id = v_next_player_id,
        turn_phase = 'must_draw',
        revision = revision + 1,
        updated_at = NOW()
    WHERE id = p_room_id;

    RETURN jsonb_build_object('success', true, 'next_player_id', v_next_player_id);
END;
$$;


ALTER FUNCTION "public"."discard_card"("p_room_id" "text", "p_card_id" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."discover_rejoinable_sessions"() RETURNS "jsonb"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'room_id', r.id,
    'table_name', coalesce(r.table_name, 'Card Table'),
    'status', r.game_status,
    'revision', r.revision,
    'seat_index', p.seat_index,
    'is_host', r.host_user_id = auth.uid(),
    'updated_at', r.updated_at
  ) order by r.updated_at desc), '[]'::jsonb)
  from public.players p
  join public.rooms r on r.id = p.room_id
  where p.user_id = auth.uid()
    and r.game_status in ('waiting', 'playing');
$$;


ALTER FUNCTION "public"."discover_rejoinable_sessions"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."draw_card"("p_room_id" "text", "p_source" "text", "p_expected_revision" bigint, "p_command_id" "uuid") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_user_id uuid := auth.uid();
  v_room public.rooms%rowtype;
  v_player public.players%rowtype;
  v_card public.game_cards%rowtype;
  v_cached jsonb;
  v_response jsonb;
begin
  if v_user_id is null then
    perform public.raise_game_error('unauthenticated', 'Authentication required');
  end if;
  if p_source not in ('closed_pile', 'open_pile') then
    perform public.raise_game_error('invalid_draw_source', 'Unknown draw source');
  end if;

  select response into v_cached
  from public.game_command_receipts
  where room_id = p_room_id and user_id = v_user_id and command_id = p_command_id;
  if v_cached is not null then return v_cached; end if;

  select * into v_room from public.rooms where id = p_room_id for update;
  if not found then perform public.raise_game_error('room_not_found', 'Room not found'); end if;
  if v_room.revision <> p_expected_revision then perform public.raise_game_error('revision_conflict', 'Game state changed'); end if;
  if v_room.game_status <> 'playing' or v_room.turn_phase <> 'must_draw' then perform public.raise_game_error('invalid_phase', 'Draw is not available'); end if;

  select * into v_player
  from public.players
  where room_id = p_room_id and user_id = v_user_id
  for update;
  if not found or v_player.id <> v_room.current_player_id then perform public.raise_game_error('not_your_turn', 'It is not your turn'); end if;

  if p_source = 'closed_pile' then
    select * into v_card
    from public.game_cards
    where room_id = p_room_id and zone = 'draw_pile'
    order by pile_position asc
    limit 1 for update skip locked;
  else
    select * into v_card
    from public.game_cards
    where room_id = p_room_id and zone = 'discard_pile'
    order by pile_position desc
    limit 1 for update;
  end if;
  if not found then perform public.raise_game_error('draw_pile_empty', 'No card available'); end if;

  update public.game_cards
  set zone = 'player_hand', owner_player_id = v_player.id, pile_position = null
  where id = v_card.id;

  update public.players set card_count = card_count + 1 where id = v_player.id;

  update public.rooms
  set turn_phase = 'must_discard', revision = revision + 1, updated_at = now()
  where id = p_room_id returning * into v_room;

  perform public.append_game_event(
    p_room_id, v_room.revision, 'card_drawn', 'A player drew a card',
    jsonb_build_object('player_id', v_player.id, 'source', p_source)
  );

  v_response := jsonb_build_object(
    'room_id', p_room_id,
    'revision', v_room.revision,
    'turn_phase', v_room.turn_phase,
    'drawn_card_id', v_card.id
  );

  insert into public.game_command_receipts(room_id, user_id, command_id, command_name, response)
  values (p_room_id, v_user_id, p_command_id, 'draw_card', v_response);

  return v_response;
end;
$$;


ALTER FUNCTION "public"."draw_card"("p_room_id" "text", "p_source" "text", "p_expected_revision" bigint, "p_command_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."draw_from_deck"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_player_id bigint;
    v_room public.rooms%ROWTYPE;
    v_card_id bigint;
BEGIN
    SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM public.raise_game_error('room_not_found', 'Room not found');
    END IF;

    SELECT id INTO v_player_id FROM public.players
    WHERE room_id = p_room_id AND user_id = v_user_id;

    IF v_player_id IS NULL THEN
        PERFORM public.raise_game_error('not_a_player', 'You are not part of this room');
    END IF;

    IF v_room.game_status <> 'playing' THEN
        PERFORM public.raise_game_error('game_not_active', 'Game is not currently in progress');
    END IF;

    IF v_room.current_player_id <> v_player_id THEN
        PERFORM public.raise_game_error('not_your_turn', 'It is not your turn');
    END IF;

    IF v_room.turn_phase <> 'must_draw' THEN
        PERFORM public.raise_game_error('invalid_phase', 'You have already drawn a card');
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.game_cards WHERE room_id = p_room_id AND zone = 'draw_pile') THEN
        PERFORM public.reshuffle_discard_pile(p_room_id);
    END IF;

    SELECT id INTO v_card_id FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'draw_pile'
    ORDER BY pile_position ASC LIMIT 1;

    IF v_card_id IS NULL THEN
        PERFORM public.raise_game_error('no_cards_left', 'No cards available in deck or discard pile');
    END IF;

    UPDATE public.game_cards
    SET zone = 'player_hand', owner_player_id = v_player_id, pile_position = NULL
    WHERE id = v_card_id;

    UPDATE public.players SET card_count = card_count + 1 WHERE id = v_player_id;

    UPDATE public.rooms
    SET turn_phase = 'must_discard', revision = revision + 1, updated_at = NOW()
    WHERE id = p_room_id;

    RETURN jsonb_build_object('success', true, 'card_id', v_card_id);
END;
$$;


ALTER FUNCTION "public"."draw_from_deck"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."draw_from_open_card"("p_room_id" "text", "p_expected_open_card_id" bigint DEFAULT NULL::bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_player_id bigint;
    v_room public.rooms%ROWTYPE;
    v_card_to_draw public.game_cards%ROWTYPE;
    v_next_open_card public.game_cards%ROWTYPE;
BEGIN
    SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM public.raise_game_error('room_not_found', 'Room not found');
    END IF;

    SELECT id INTO v_player_id FROM public.players
    WHERE room_id = p_room_id AND user_id = v_user_id;

    IF v_player_id IS NULL THEN
        PERFORM public.raise_game_error('not_a_player', 'You are not part of this room');
    END IF;

    IF v_room.game_status <> 'playing' THEN
        PERFORM public.raise_game_error('game_not_active', 'Game is not currently in progress');
    END IF;

    IF v_room.current_player_id <> v_player_id THEN
        PERFORM public.raise_game_error('not_your_turn', 'It is not your turn');
    END IF;

    IF v_room.turn_phase <> 'must_draw' THEN
        PERFORM public.raise_game_error('invalid_phase', 'You must draw first');
    END IF;

    SELECT * INTO v_card_to_draw
    FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'discard_pile'
    ORDER BY pile_position DESC
    LIMIT 1;

    IF v_card_to_draw.id IS NULL THEN
        PERFORM public.raise_game_error('no_open_card', 'The discard pile is empty');
    END IF;

    IF p_expected_open_card_id IS NOT NULL
       AND v_card_to_draw.id <> p_expected_open_card_id THEN
        PERFORM public.raise_game_error('open_card_changed', 'The open card has changed, please refresh');
    END IF;

    UPDATE public.game_cards
    SET zone = 'player_hand', owner_player_id = v_player_id, pile_position = NULL
    WHERE id = v_card_to_draw.id;

    UPDATE public.players SET card_count = card_count + 1 WHERE id = v_player_id;

    SELECT * INTO v_next_open_card
    FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'discard_pile'
    ORDER BY pile_position DESC
    LIMIT 1;

    UPDATE public.rooms
    SET
        turn_phase = 'must_discard',
        open_card_id = v_next_open_card.id,
        open_card_rank = v_next_open_card.rank,
        open_card_suit = v_next_open_card.suit,
        revision = revision + 1,
        updated_at = NOW()
    WHERE id = p_room_id;

    RETURN jsonb_build_object(
        'success', true,
        'drawn_card_id', v_card_to_draw.id,
        'new_open_card_id', v_next_open_card.id
    );
END;
$$;


ALTER FUNCTION "public"."draw_from_open_card"("p_room_id" "text", "p_expected_open_card_id" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."enforce_rpc_rate_limit"("p_scope" "text", "p_limit" integer, "p_window_seconds" integer) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_key text;
  v_row public.rpc_rate_limits%rowtype;
begin
  v_key := p_scope || ':' || coalesce(auth.uid()::text, 'anonymous');
  insert into public.rpc_rate_limits(
    bucket_key, window_started_at, request_count, updated_at
  ) values (v_key, now(), 1, now())
  on conflict (bucket_key) do update set
    window_started_at = case
      when public.rpc_rate_limits.window_started_at
        <= now() - make_interval(secs => p_window_seconds)
      then now() else public.rpc_rate_limits.window_started_at end,
    request_count = case
      when public.rpc_rate_limits.window_started_at
        <= now() - make_interval(secs => p_window_seconds)
      then 1 else public.rpc_rate_limits.request_count + 1 end,
    updated_at = now()
  returning * into v_row;

  if v_row.request_count > p_limit then
    perform public.raise_game_error('rate_limited', 'Too many requests');
  end if;
end;
$$;


ALTER FUNCTION "public"."enforce_rpc_rate_limit"("p_scope" "text", "p_limit" integer, "p_window_seconds" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."finish_game"("p_room_id" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
    UPDATE public.rooms
    SET
        game_status = 'finished',
        current_player_id = NULL,
        turn_phase = NULL,
        turn_deadline = NULL,
        revision = revision + 1,
        updated_at = NOW()
    WHERE id::text = p_room_id::text;
END;
$$;


ALTER FUNCTION "public"."finish_game"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."generate_join_code"() RETURNS "text"
    LANGUAGE "plpgsql"
    AS $$
declare
    v_code text;
begin
    loop
        v_code := upper(
            substr(
                replace(gen_random_uuid()::text, '-', ''),
                1,
                8
            )
        );

        exit when not exists (
            select 1
            from public.rooms
            where join_code = v_code
        );
    end loop;

    return v_code;
end;
$$;


ALTER FUNCTION "public"."generate_join_code"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_game_state_snapshot"("p_room_id" "text", "p_after_revision" bigint DEFAULT 0) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
  v_room public.rooms%rowtype;
  v_local_player_id bigint;
  v_now timestamptz := now();
BEGIN
  PERFORM public.assert_room_member(p_room_id);

  SELECT *
  INTO v_room
  FROM public.rooms
  WHERE id = p_room_id;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error(
      'room_not_found',
      'Room not found'
    );
  END IF;

  SELECT id
  INTO v_local_player_id
  FROM public.players
  WHERE room_id = p_room_id
    AND user_id = auth.uid();

  RETURN jsonb_build_object(
    'revision', v_room.revision,

    'current_turn_player_name',
    COALESCE(
      (
        SELECT p.display_name
        FROM public.players p
        WHERE p.id = v_room.current_player_id
      ),
      ''
    ),

    'turn_seconds_remaining',
    GREATEST(
      0,
      FLOOR(
        EXTRACT(
          EPOCH FROM (
            COALESCE(v_room.turn_deadline, v_now) - v_now
          )
        )
      )::integer
    ),

    'turn_phase',
    COALESCE(v_room.turn_phase, 'waiting_for_turn'),

    'players',
    COALESCE(
      (
        SELECT jsonb_agg(
          jsonb_build_object(
            'player_id', p.id,
            'display_name', p.display_name,
            'card_count', p.card_count,
            'is_current_turn', p.id = v_room.current_player_id,
            'is_connected', p.is_connected,
            'is_local_player', p.id = v_local_player_id
          )
          ORDER BY p.seat_index
        )
        FROM public.players p
        WHERE p.room_id = p_room_id
      ),
      '[]'::jsonb
    ),

    'local_hand',
    COALESCE(
      (
        SELECT jsonb_agg(
          jsonb_build_object(
            'card_id', c.id,
            'rank', c.rank,
            'suit', c.suit
          )
          ORDER BY c.id
        )
        FROM public.game_cards c
        WHERE c.room_id = p_room_id
          AND c.zone = 'player_hand'
          AND c.owner_player_id = v_local_player_id
      ),
      '[]'::jsonb
    )
  );
END;
$$;


ALTER FUNCTION "public"."get_game_state_snapshot"("p_room_id" "text", "p_after_revision" bigint) OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "display_name" "text" NOT NULL,
    "email" "text" NOT NULL,
    "photo_url" "text",
    "coins" integer DEFAULT 0 NOT NULL,
    "level" integer DEFAULT 1 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "notification_topic" "text",
    "games_played" integer DEFAULT 0 NOT NULL,
    "games_won" integer DEFAULT 0 NOT NULL,
    "total_score" integer DEFAULT 0 NOT NULL,
    "total_points" integer DEFAULT 0 NOT NULL,
    "first_place" integer DEFAULT 0 NOT NULL,
    "second_place" integer DEFAULT 0 NOT NULL,
    "third_place" integer DEFAULT 0 NOT NULL,
    "longest_win_streak" integer DEFAULT 0 NOT NULL,
    "current_win_streak" integer DEFAULT 0 NOT NULL
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_or_create_profile"("p_display_name" "text", "p_email" "text", "p_photo_url" "text") RETURNS "public"."profiles"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
    v_profile public.profiles;
    v_user_id uuid := auth.uid();
BEGIN

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'User is not authenticated';
    END IF;

    ------------------------------------------------------------------
    -- Existing profile
    ------------------------------------------------------------------

    SELECT *
    INTO v_profile
    FROM profiles
    WHERE id = v_user_id;

    IF FOUND THEN

        UPDATE profiles
        SET
            display_name = p_display_name,
            email = lower(p_email),
            photo_url = p_photo_url,
            notification_topic = v_user_id::text,
            updated_at = now()
        WHERE id = v_user_id
        RETURNING *
        INTO v_profile;

        RETURN v_profile;

    END IF;

    ------------------------------------------------------------------
    -- New profile
    ------------------------------------------------------------------

    INSERT INTO profiles(
        id,
        display_name,
        email,
        photo_url,
        notification_topic
    )
    VALUES(
        v_user_id,
        p_display_name,
        lower(p_email),
        p_photo_url,
        v_user_id::text
    )
    RETURNING *
    INTO v_profile;

    RETURN v_profile;

END;
$$;


ALTER FUNCTION "public"."get_or_create_profile"("p_display_name" "text", "p_email" "text", "p_photo_url" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_or_create_user"("p_name" "text", "p_email" "text", "p_firebase_uid" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user public.users%ROWTYPE;
BEGIN

    SELECT *
    INTO v_user
    FROM public.users
    WHERE lower(email) = lower(p_email);

    IF NOT FOUND THEN

        INSERT INTO public.users(
            name,
            email,
            firebase_uid
        )
        VALUES(
            p_name,
            lower(p_email),
            p_firebase_uid
        )
        RETURNING *
        INTO v_user;

    END IF;

    RETURN jsonb_build_object(
        'id', v_user.id,
        'firebase_uid', v_user.firebase_uid,
        'name', v_user.name,
        'email', v_user.email,
        'created_at', v_user.created_at
    );

END;
$$;


ALTER FUNCTION "public"."get_or_create_user"("p_name" "text", "p_email" "text", "p_firebase_uid" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_player_rank_groups"("p_room_id" "text", "p_player_id" bigint) RETURNS TABLE("rank" integer, "natural_count" integer)
    LANGUAGE "sql" STABLE
    AS $$
SELECT
    gc.rank,
    COUNT(*)::integer AS natural_count
FROM public.game_cards gc
JOIN public.rooms r
    ON r.id::text = p_room_id::text
JOIN public.players p
    ON p.id = p_player_id
WHERE
    gc.room_id::text = p_room_id::text
    AND gc.owner_player_id = p_player_id
    AND gc.zone = 'player_hand'
    AND (
        p.is_joker_unlocked = FALSE
        OR gc.rank <> r.joker_rank
    )
GROUP BY gc.rank
ORDER BY
    COUNT(*) DESC,
    gc.rank DESC;
$$;


ALTER FUNCTION "public"."get_player_rank_groups"("p_room_id" "text", "p_player_id" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_private_hand_snapshot"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_player_id bigint;
  v_revision bigint;
begin
  select p.id into v_player_id
  from public.players p
  where p.room_id = p_room_id and p.user_id = auth.uid();

  if v_player_id is null then
    perform public.raise_game_error('not_room_member', 'Player is not in this room');
  end if;

  select revision into v_revision from public.rooms where id = p_room_id;

  return jsonb_build_object(
    'room_id', p_room_id,
    'player_id', v_player_id,
    'revision', v_revision,
    'cards', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', c.id,
        'rank', c.rank,
        'suit', c.suit,
        'deck_index', c.deck_index
      ) order by c.id)
      from public.game_cards c
      where c.room_id = p_room_id
        and c.zone = 'player_hand'
        and c.owner_player_id = v_player_id
    ), '[]'::jsonb)
  );
end;
$$;


ALTER FUNCTION "public"."get_private_hand_snapshot"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_private_invite"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
begin
  select * into v_room from public.rooms where id = p_room_id;
  if not found or not public.is_room_member(p_room_id) then
    perform public.raise_game_error('forbidden', 'Room membership required');
  end if;
  if v_room.visibility <> 'private' then
    perform public.raise_game_error('invalid_room_type', 'Not a private room');
  end if;

  return jsonb_build_object(
    'room_id', v_room.id,
    'join_code', v_room.join_code,
    'invite_token', v_room.invite_token
  );
end;
$$;


ALTER FUNCTION "public"."get_private_invite"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_public_game_snapshot"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
begin
  perform public.assert_room_member(p_room_id);

  select * into v_room from public.rooms where id = p_room_id;
  if not found then
    perform public.raise_game_error('room_not_found', 'Room not found');
  end if;

  return jsonb_build_object(
    'room_id', v_room.id,
    'status', v_room.game_status,
    'revision', v_room.revision,
    'current_player_id', v_room.current_player_id,
    'turn_phase', v_room.turn_phase,
    'turn_deadline', v_room.turn_deadline,
    'players', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id,
        'name', p.name,
        'seat_index', p.seat_index,
        'hand_count', p.card_count,
        'is_current_turn', p.id = v_room.current_player_id,
        'is_connected', p.is_connected
      ) order by p.seat_index)
      from public.players p
      where p.room_id = p_room_id
    ), '[]'::jsonb),
    'open_discard', (
      select jsonb_build_object(
        'id', c.id,
        'rank', c.rank,
        'suit', c.suit
      )
      from public.game_cards c
      where c.room_id = p_room_id and c.zone = 'discard_pile'
      order by c.pile_position desc
      limit 1
    ),
    'draw_pile_count', (
      select count(*) from public.game_cards c
      where c.room_id = p_room_id and c.zone = 'draw_pile'
    )
  );
end;
$$;


ALTER FUNCTION "public"."get_public_game_snapshot"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_room_lobby_snapshot"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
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

    IF NOT public.is_room_member(p_room_id) THEN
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


ALTER FUNCTION "public"."get_room_lobby_snapshot"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."heartbeat_game_presence"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_player public.players%rowtype;
begin
  update public.players
  set is_connected = true,
      disconnected_at = null,
      last_seen_at = now()
  where room_id = p_room_id and user_id = auth.uid()
  returning * into v_player;

  if not found then
    perform public.raise_game_error('not_room_member', 'Player is not in this room');
  end if;

  return jsonb_build_object(
    'player_id', v_player.id,
    'last_seen_at', v_player.last_seen_at
  );
end;
$$;


ALTER FUNCTION "public"."heartbeat_game_presence"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_room_member"("p_room_id" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select exists (
    select 1 from public.players
    where room_id = p_room_id and user_id = auth.uid()
  );
$$;


ALTER FUNCTION "public"."is_room_member"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."join_game_room"("p_join_code" "text", "p_display_name" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
declare
  v_user_id uuid := auth.uid();
  v_room public.rooms%rowtype;
  v_player_count integer;
  v_seat_index integer;
begin
  if v_user_id is null then perform public.raise_game_error('unauthenticated', 'Authentication required'); end if;
  
  -- 1. Find Room
  select * into v_room from public.rooms
  where join_code = upper(replace(trim(p_join_code), ' ', ''))
  for update;

  if not found then perform public.raise_game_error('room_not_found', 'Room code not found'); end if;
  if v_room.game_status <> 'waiting' then perform public.raise_game_error('game_already_started', 'Room is not accepting players'); end if;

  -- 2. Check Capacity
  select count(*) into v_player_count from public.players where room_id = v_room.id;
  if v_player_count >= v_room.max_players then perform public.raise_game_error('room_full', 'Room is full'); end if;

  -- 3. Determine Seat
  select coalesce(max(seat_index), -1) + 1 into v_seat_index from public.players where room_id = v_room.id;

  -- 4. Insert/Update Player (Set is_ready to true for smooth start)
  insert into public.players(room_id, user_id, display_name, seat_index, is_ready, is_connected)
  values (v_room.id, v_user_id, trim(p_display_name), v_seat_index, true, true)
  on conflict (room_id, user_id) do update set
    display_name = excluded.display_name,
    is_ready = true,
    is_connected = true;

  -- 5. Increment Revision
  update public.rooms set revision = revision + 1, updated_at = now() where id = v_room.id;
  
  return public.get_room_lobby_snapshot(v_room.id);
end;
$$;


ALTER FUNCTION "public"."join_game_room"("p_join_code" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."join_matchmaking"("p_display_name" "text", "p_max_players" integer DEFAULT 4) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
  v_seat integer;
begin
  perform public.enforce_rpc_rate_limit('join_matchmaking', 20, 60);

  select r.* into v_room
  from public.rooms r
  where r.visibility = 'matchmaking'
    and r.game_status = 'waiting'
    and r.max_players = p_max_players
    and (select count(*) from public.players p where p.room_id = r.id)
      < r.max_players
  order by r.created_at
  for update skip locked
  limit 1;

  if not found then
    insert into public.rooms(
      join_code, host_user_id, max_players, visibility, table_name
    )
    values (
      public.generate_join_code(), auth.uid(), p_max_players,
      'matchmaking', 'Quick Match'
    )
    returning * into v_room;
  end if;

  select coalesce(max(seat_index), -1) + 1 into v_seat
  from public.players where room_id = v_room.id;

  insert into public.players(room_id, user_id, display_name, seat_index, is_ready)
  values (
    v_room.id, auth.uid(), trim(p_display_name), v_seat,
    auth.uid() = v_room.host_user_id
  )
  on conflict (room_id, user_id) do update
    set is_connected = true, display_name = excluded.display_name;

  update public.rooms
  set revision = revision + 1, updated_at = now()
  where id = v_room.id;

  return public.get_room_lobby_snapshot(v_room.id);
end;
$$;


ALTER FUNCTION "public"."join_matchmaking"("p_display_name" "text", "p_max_players" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."join_private_invite"("p_invite_token" "uuid", "p_display_name" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_code text;
begin
  select join_code into v_code
  from public.rooms
  where invite_token = p_invite_token
    and visibility = 'private'
    and game_status = 'waiting';

  if v_code is null then
    perform public.raise_game_error('invite_invalid', 'Invite is invalid or expired');
  end if;

  return public.join_game_room(v_code, p_display_name);
end;
$$;


ALTER FUNCTION "public"."join_private_invite"("p_invite_token" "uuid", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."join_public_table"("p_room_id" "text", "p_display_name" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
  v_count integer;
  v_seat integer;
begin
  perform public.enforce_rpc_rate_limit('join_public_table', 30, 60);

  select * into v_room
  from public.rooms
  where id = p_room_id
    and visibility = 'public'
  for update;

  if not found then
    perform public.raise_game_error('room_not_found', 'Public table not found');
  end if;
  if v_room.game_status <> 'waiting' then
    perform public.raise_game_error('game_already_started', 'Table is closed');
  end if;

  select count(*) into v_count from public.players where room_id = p_room_id;
  if v_count >= v_room.max_players then
    perform public.raise_game_error('room_full', 'Table is full');
  end if;

  select coalesce(max(seat_index), -1) + 1 into v_seat
  from public.players where room_id = p_room_id;

  insert into public.players(room_id, user_id, display_name, seat_index)
  values (p_room_id, auth.uid(), trim(p_display_name), v_seat)
  on conflict (room_id, user_id) do update
    set display_name = excluded.display_name, is_connected = true;

  update public.rooms
  set revision = revision + 1, updated_at = now()
  where id = p_room_id;

  return public.get_room_lobby_snapshot(p_room_id);
end;
$$;


ALTER FUNCTION "public"."join_public_table"("p_room_id" "text", "p_display_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."leave_game"("p_room_id" "text", "p_expected_revision" bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
DECLARE
  v_room public.rooms%rowtype;
  v_player public.players%rowtype;
  v_next public.players%rowtype;
  v_connected_count integer;
BEGIN

  SELECT *
  INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error(
      'room_not_found',
      'Room not found'
    );
  END IF;

  IF v_room.revision <> p_expected_revision THEN
    PERFORM public.raise_game_error(
      'revision_conflict',
      'Game state changed'
    );
  END IF;

  SELECT *
  INTO v_player
  FROM public.players
  WHERE room_id = p_room_id
    AND user_id = auth.uid()
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error(
      'not_room_member',
      'Player is not in this room'
    );
  END IF;

  UPDATE public.players
  SET
    is_connected = false,
    disconnected_at = now(),
    rematch_requested = false
  WHERE id = v_player.id;

  SELECT count(*)
  INTO v_connected_count
  FROM public.players
  WHERE room_id = p_room_id
    AND is_connected;

  IF v_connected_count = 0 THEN

    UPDATE public.rooms
    SET
      game_status = 'abandoned',
      current_player_id = NULL,
      turn_phase = NULL,
      turn_deadline = NULL,
      revision = revision + 1,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING *
    INTO v_room;

  ELSIF v_room.current_player_id = v_player.id
        AND v_room.game_status = 'playing' THEN

    SELECT *
    INTO v_next
    FROM public.next_connected_player(
      p_room_id,
      v_player.seat_index
    );

    UPDATE public.rooms
    SET
      current_player_id = v_next.id,
      turn_phase = 'must_draw',
      turn_deadline =
        now() + make_interval(secs => timeout_seconds),
      revision = revision + 1,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING *
    INTO v_room;

  ELSE

    UPDATE public.rooms
    SET
      revision = revision + 1,
      updated_at = now()
    WHERE id = p_room_id
    RETURNING *
    INTO v_room;

  END IF;

  PERFORM public.append_game_event(
    p_room_id,
    v_room.revision,
    'player_left',
    v_player.display_name || ' left the game',
    jsonb_build_object(
      'player_id', v_player.id,
      'current_player_id', v_room.current_player_id,
      'status', v_room.game_status
    )
  );

  RETURN jsonb_build_object(
    'revision', v_room.revision,
    'current_player_id', v_room.current_player_id,
    'status', v_room.game_status
  );

END;
$$;


ALTER FUNCTION "public"."leave_game"("p_room_id" "text", "p_expected_revision" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."list_public_tables"("p_limit" integer DEFAULT 30) RETURNS "jsonb"
    LANGUAGE "sql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
  select coalesce(jsonb_agg(row_data order by created_at), '[]'::jsonb)
  from (
    select
      r.created_at,
      jsonb_build_object(
        'room_id', r.id,
        'table_name', coalesce(r.table_name, 'Public Table'),
        'max_players', r.max_players,
        'player_count', count(p.id),
        'created_at', r.created_at
      ) as row_data
    from public.rooms r
    left join public.players p on p.room_id = r.id and p.is_connected
    where r.game_status = 'waiting'
      and r.visibility = 'public'
    group by r.id
    having count(p.id) < r.max_players
    limit least(greatest(p_limit, 1), 100)
  ) available;
$$;


ALTER FUNCTION "public"."list_public_tables"("p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."mark_stale_game_presence"("p_stale_after_seconds" integer DEFAULT 45) RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_count integer;
begin
  update public.players
  set is_connected = false,
      disconnected_at = coalesce(disconnected_at, now())
  where is_connected
    and last_seen_at < now() - make_interval(secs => p_stale_after_seconds);

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;


ALTER FUNCTION "public"."mark_stale_game_presence"("p_stale_after_seconds" integer) OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."players" (
    "id" bigint NOT NULL,
    "room_id" "text" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "display_name" "text" NOT NULL,
    "seat_index" integer NOT NULL,
    "is_ready" boolean DEFAULT false NOT NULL,
    "is_connected" boolean DEFAULT true NOT NULL,
    "card_count" integer DEFAULT 0 NOT NULL,
    "joined_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "rematch_requested" boolean DEFAULT false NOT NULL,
    "disconnected_at" timestamp with time zone,
    "last_seen_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "email" "text",
    "is_joker_unlocked" boolean DEFAULT false,
    "score" integer DEFAULT 0,
    "final_rank" integer,
    CONSTRAINT "players_card_count_check" CHECK (("card_count" >= 0)),
    CONSTRAINT "players_display_name_check" CHECK ((("char_length"(TRIM(BOTH FROM "display_name")) >= 1) AND ("char_length"(TRIM(BOTH FROM "display_name")) <= 40))),
    CONSTRAINT "players_seat_index_check" CHECK (("seat_index" >= 0))
);


ALTER TABLE "public"."players" OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."next_connected_player"("p_room_id" "text", "p_after_seat_index" integer) RETURNS "public"."players"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_player public.players;
begin
  select * into v_player
  from public.players
  where room_id = p_room_id
    and is_connected
    and seat_index > p_after_seat_index
  order by seat_index
  limit 1;

  if not found then
    select * into v_player
    from public.players
    where room_id = p_room_id and is_connected
    order by seat_index
    limit 1;
  end if;

  return v_player;
end;
$$;


ALTER FUNCTION "public"."next_connected_player"("p_room_id" "text", "p_after_seat_index" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."process_rank_group"("p_natural_count" integer, "p_remaining_jokers" integer, "p_fourth_card_used" boolean) RETURNS TABLE("earned_score" integer, "remaining_jokers" integer, "fourth_card_used" boolean)
    LANGUAGE "plpgsql"
    AS $$
DECLARE
    v_score integer := 0;
    v_jokers integer := p_remaining_jokers;
    v_fourth boolean := p_fourth_card_used;
BEGIN

    ------------------------------------------------------------------
    -- 4 Natural Cards
    ------------------------------------------------------------------
    IF p_natural_count = 4 THEN

        -- First pure fourth card
        IF NOT v_fourth THEN
            v_score := 20;
            v_fourth := TRUE;

        -- Second/Further fourth cards
        ELSE
            -- Pure set of three
            v_score := 20;

            -- Remaining single card
            IF v_jokers >= 2 THEN
                v_score := v_score + 15;
                v_jokers := v_jokers - 2;
            END IF;
        END IF;

    ------------------------------------------------------------------
    -- 3 Natural Cards
    ------------------------------------------------------------------
    ELSIF p_natural_count = 3 THEN

        v_score := 20;

    ------------------------------------------------------------------
    -- Pair
    ------------------------------------------------------------------
    ELSIF p_natural_count = 2 THEN

        IF v_jokers >= 1 THEN
            v_score := 15;
            v_jokers := v_jokers - 1;
        ELSE
            v_score := 10;
        END IF;

    ------------------------------------------------------------------
    -- Single Card
    ------------------------------------------------------------------
    ELSIF p_natural_count = 1 THEN

        IF v_jokers >= 2 THEN
            v_score := 15;
            v_jokers := v_jokers - 2;
        END IF;

    END IF;

    ------------------------------------------------------------------
    -- Return
    ------------------------------------------------------------------
    earned_score := v_score;
    remaining_jokers := v_jokers;
    fourth_card_used := v_fourth;

    RETURN NEXT;
END;
$$;


ALTER FUNCTION "public"."process_rank_group"("p_natural_count" integer, "p_remaining_jokers" integer, "p_fourth_card_used" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."raise_game_error"("p_code" "text", "p_message" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
begin
  raise exception using errcode = 'P0001', message = p_code || ': ' || p_message;
end;
$$;


ALTER FUNCTION "public"."raise_game_error"("p_code" "text", "p_message" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."recover_game_session"("p_room_id" "text", "p_after_revision" bigint DEFAULT 0) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_player public.players%rowtype;
  v_snapshot jsonb;
begin
  update public.players
  set is_connected = true,
      disconnected_at = null,
      last_seen_at = now()
  where room_id = p_room_id and user_id = auth.uid()
  returning * into v_player;

  if not found then
    perform public.raise_game_error('not_room_member', 'Player is not in this room');
  end if;

  v_snapshot := public.get_game_state_snapshot(p_room_id, p_after_revision);

  return jsonb_build_object(
    'player_id', v_player.id,
    'snapshot', v_snapshot,
    'events', coalesce((
      select jsonb_agg(to_jsonb(e) order by e.revision)
      from public.game_events e
      where e.room_id = p_room_id
        and e.revision > p_after_revision
    ), '[]'::jsonb)
  );
end;
$$;


ALTER FUNCTION "public"."recover_game_session"("p_room_id" "text", "p_after_revision" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."reorder_hand"("p_room_id" "text", "p_card_ids" bigint[]) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_room_id text;
    v_player_id bigint;
    v_hand_count integer;
BEGIN
    ----------------------------------------------------------------------
    -- Find room
    ----------------------------------------------------------------------
    SELECT id
INTO v_room_id
FROM public.rooms
WHERE id = p_room_id;

IF NOT FOUND THEN
    PERFORM public.raise_game_error(
        'room_not_found',
        'Room not found'
    );
END IF;

    ----------------------------------------------------------------------
    -- Find player
    ----------------------------------------------------------------------
    SELECT id
    INTO v_player_id
    FROM public.players
    WHERE room_id = v_room_id
      AND user_id = v_user_id;

    IF v_player_id IS NULL THEN
        PERFORM public.raise_game_error(
            'player_not_found',
            'You are not a player in this room'
        );
    END IF;

    ----------------------------------------------------------------------
    -- Lock player's cards
    ----------------------------------------------------------------------
    PERFORM 1
    FROM public.game_cards
    WHERE room_id = v_room_id
      AND owner_player_id = v_player_id
      AND zone = 'player_hand'
    FOR UPDATE;

    ----------------------------------------------------------------------
    -- Ensure no duplicate ids
    ----------------------------------------------------------------------
    IF (
        SELECT COUNT(*)
        FROM unnest(p_card_ids)
    ) <>
    (
        SELECT COUNT(DISTINCT x)
        FROM unnest(p_card_ids) AS t(x)
    ) THEN
        PERFORM public.raise_game_error(
            'duplicate_cards',
            'Duplicate card ids supplied'
        );
    END IF;

    ----------------------------------------------------------------------
    -- Ensure complete hand is supplied
    ----------------------------------------------------------------------
    SELECT COUNT(*)
    INTO v_hand_count
    FROM public.game_cards
    WHERE room_id = v_room_id
      AND owner_player_id = v_player_id
      AND zone = 'player_hand';

    IF array_length(p_card_ids, 1) <> v_hand_count THEN
        PERFORM public.raise_game_error(
            'invalid_hand',
            'Entire hand must be supplied'
        );
    END IF;

    ----------------------------------------------------------------------
    -- Verify ownership
    ----------------------------------------------------------------------
    IF EXISTS (
        SELECT 1
        FROM unnest(p_card_ids) c(card_id)
        WHERE NOT EXISTS (
            SELECT 1
            FROM public.game_cards gc
            WHERE gc.id = c.card_id
              AND gc.room_id = v_room_id
              AND gc.owner_player_id = v_player_id
              AND gc.zone = 'player_hand'
        )
    ) THEN
        PERFORM public.raise_game_error(
            'invalid_cards',
            'One or more cards do not belong to you'
        );
    END IF;

    ----------------------------------------------------------------------
    -- Update positions
    ----------------------------------------------------------------------
    WITH new_order AS (
        SELECT
            card_id,
            ordinality - 1 AS new_position
        FROM unnest(p_card_ids)
        WITH ORDINALITY AS t(card_id, ordinality)
    )
    UPDATE public.game_cards gc
    SET pile_position = n.new_position
    FROM new_order n
    WHERE gc.id = n.card_id
      AND gc.owner_player_id = v_player_id
      AND gc.room_id = v_room_id
      AND gc.zone = 'player_hand';

    ----------------------------------------------------------------------
    -- Success
    ----------------------------------------------------------------------
    RETURN jsonb_build_object(
        'success', true,
        'room_id', v_room_id,
        'cards_reordered', v_hand_count,
        'cards',
        (
            SELECT jsonb_agg(
                jsonb_build_object(
                    'id', id,
                    'position', pile_position
                )
                ORDER BY pile_position
            )
            FROM public.game_cards
            WHERE room_id = v_room_id
              AND owner_player_id = v_player_id
              AND zone = 'player_hand'
        )
    );
END;
$$;


ALTER FUNCTION "public"."reorder_hand"("p_room_id" "text", "p_card_ids" bigint[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."request_rematch"("p_room_id" "text", "p_expected_revision" bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
  v_player public.players%rowtype;
  v_connected_count integer;
  v_ready_count integer;
begin
  select * into v_room from public.rooms where id = p_room_id for update;
  if not found then perform public.raise_game_error('room_not_found', 'Room not found'); end if;
  if v_room.revision <> p_expected_revision then
    perform public.raise_game_error('revision_conflict', 'Game state changed');
  end if;
  if v_room.game_status <> 'round_ended' then
    perform public.raise_game_error('invalid_action', 'Rematch is not available');
  end if;

  select * into v_player
  from public.players
  where room_id = p_room_id and user_id = auth.uid() and is_connected;
  if not found then perform public.raise_game_error('not_room_member', 'Connected player required'); end if;

  update public.players set rematch_requested = true where id = v_player.id;

  select count(*) into v_connected_count
  from public.players where room_id = p_room_id and is_connected;
  select count(*) into v_ready_count
  from public.players
  where room_id = p_room_id and is_connected and rematch_requested;

  if v_connected_count >= 2 and v_ready_count = v_connected_count then
    update public.players
    set rematch_requested = false, is_ready = false
    where room_id = p_room_id;

    update public.rooms
    set game_status = 'waiting',
        current_player_id = null,
        turn_phase = null,
        turn_deadline = null,
        revision = revision + 1,
        updated_at = now()
    where id = p_room_id returning * into v_room;

    perform public.append_game_event(
      p_room_id, v_room.revision, 'rematch_ready', 'All players accepted the rematch',
      jsonb_build_object('status', v_room.game_status)
    );
  else
    update public.rooms
    set revision = revision + 1, updated_at = now()
    where id = p_room_id returning * into v_room;

    perform public.append_game_event(
      p_room_id, v_room.revision, 'rematch_requested',
      v_player.name || ' requested a rematch',
      jsonb_build_object('player_id', v_player.id)
    );
  end if;

  return jsonb_build_object(
    'revision', v_room.revision,
    'status', v_room.game_status,
    'rematch_ready_count', v_ready_count,
    'connected_player_count', v_connected_count
  );
end;
$$;


ALTER FUNCTION "public"."request_rematch"("p_room_id" "text", "p_expected_revision" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."reshuffle_discard_pile"("p_room_id" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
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
        RAISE NOTICE 'Reshuffle skipped for room % — discard pile is empty', p_room_id;
        RETURN;
    END IF;

    UPDATE public.game_cards
    SET zone = 'draw_pile', pile_position = sub.new_pos
    FROM (
        SELECT id, ROW_NUMBER() OVER (ORDER BY random()) as new_pos
        FROM public.game_cards
        WHERE room_id = p_room_id AND zone = 'discard_pile' AND id <> v_open_card_id
    ) AS sub
    WHERE public.game_cards.id = sub.id;

    UPDATE public.game_cards SET pile_position = 0 WHERE id = v_open_card_id;

    RAISE NOTICE 'Discard pile reshuffled into draw pile for room %', p_room_id;
END;
$$;


ALTER FUNCTION "public"."reshuffle_discard_pile"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."resolve_due_game_timeouts"("p_limit" integer DEFAULT 100) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room record;
  v_results jsonb := '[]'::jsonb;
begin
  for v_room in
    select id
    from public.rooms
    where game_status = 'playing'
      and turn_deadline is not null
      and turn_deadline <= now()
    order by turn_deadline
    limit greatest(1, least(p_limit, 500))
  loop
    v_results := v_results || jsonb_build_array(
      public.resolve_turn_timeout(v_room.id)
    );
  end loop;

  return v_results;
end;
$$;


ALTER FUNCTION "public"."resolve_due_game_timeouts"("p_limit" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."resolve_turn_timeout"("p_room_id" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_room public.rooms%rowtype;
  v_current public.players%rowtype;
  v_next public.players%rowtype;
begin
  select * into v_room from public.rooms where id = p_room_id for update;
  if not found then return jsonb_build_object('resolved', false, 'reason', 'room_not_found'); end if;
  if v_room.game_status <> 'playing' then return jsonb_build_object('resolved', false, 'reason', 'not_playing'); end if;
  if v_room.turn_deadline is null or v_room.turn_deadline > now() then
    return jsonb_build_object('resolved', false, 'reason', 'not_due');
  end if;

  select * into v_current from public.players where id = v_room.current_player_id;
  select * into v_next
  from public.next_connected_player(p_room_id, coalesce(v_current.seat_index, -1));

  if v_next.id is null then
    update public.rooms
    set game_status = 'abandoned',
        current_player_id = null,
        turn_phase = null,
        turn_deadline = null,
        revision = revision + 1,
        updated_at = now()
    where id = p_room_id returning * into v_room;
  else
    update public.rooms
    set current_player_id = v_next.id,
        turn_phase = 'must_draw',
        turn_deadline = now() + make_interval(secs => timeout_seconds),
        revision = revision + 1,
        updated_at = now()
    where id = p_room_id returning * into v_room;
  end if;

  perform public.append_game_event(
    p_room_id,
    v_room.revision,
    'turn_timeout',
    'Turn timed out',
    jsonb_build_object(
      'timed_out_player_id', v_current.id,
      'next_player_id', v_room.current_player_id,
      'turn_deadline', v_room.turn_deadline
    )
  );

  return jsonb_build_object(
    'resolved', true,
    'revision', v_room.revision,
    'current_player_id', v_room.current_player_id,
    'turn_deadline', v_room.turn_deadline
  );
end;
$$;


ALTER FUNCTION "public"."resolve_turn_timeout"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rls_auto_enable"() RETURNS "event_trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."rls_auto_enable"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_game_connection_state"("p_room_id" "text", "p_is_connected" boolean) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_player public.players%rowtype;
begin
  if auth.uid() is null then
    perform public.raise_game_error('unauthenticated', 'Authentication required');
  end if;

  update public.players
  set is_connected = p_is_connected,
      disconnected_at = case when p_is_connected then null else now() end
  where room_id = p_room_id and user_id = auth.uid()
  returning * into v_player;

  if not found then
    perform public.raise_game_error('not_room_member', 'Player is not in this room');
  end if;

  return jsonb_build_object(
    'player_id', v_player.id,
    'is_connected', v_player.is_connected
  );
end;
$$;


ALTER FUNCTION "public"."set_game_connection_state"("p_room_id" "text", "p_is_connected" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_payment_updated_at"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
    new.updated_at = now();
    return new;
end;
$$;


ALTER FUNCTION "public"."set_payment_updated_at"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."set_player_ready"("p_room_id" "text", "p_is_ready" boolean, "p_expected_revision" bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare v_room public.rooms%rowtype;
begin
  select * into v_room from public.rooms where id = p_room_id for update;
  if not found then perform public.raise_game_error('room_not_found', 'Room not found'); end if;
  if not public.is_room_member(p_room_id) then perform public.raise_game_error('forbidden', 'Room membership required'); end if;
  if v_room.revision <> p_expected_revision then perform public.raise_game_error('revision_conflict', 'Lobby changed'); end if;
  if v_room.game_status <> 'waiting' then perform public.raise_game_error('invalid_status', 'Game already started'); end if;

  update public.players set is_ready = p_is_ready, is_connected = true
  where room_id = p_room_id and user_id = auth.uid();
  update public.rooms set revision = revision + 1, updated_at = now() where id = p_room_id;
  return public.get_room_lobby_snapshot(p_room_id);
end;
$$;


ALTER FUNCTION "public"."set_player_ready"("p_room_id" "text", "p_is_ready" boolean, "p_expected_revision" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."start_game"("p_room_id" "text", "p_expected_revision" bigint) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_room public.rooms%ROWTYPE;
    v_player_count integer;
    v_deck_count integer;
    v_open_card public.game_cards%ROWTYPE;
    v_joker_card public.game_cards%ROWTYPE;
BEGIN
    -- 1. Lock the room row to prevent concurrent start attempts
    SELECT * INTO v_room FROM public.rooms WHERE id = p_room_id FOR UPDATE;

    -- 2. Basic Validations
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

    -- 3. Check for enough connected players
    SELECT COUNT(*) INTO v_player_count
    FROM public.players
    WHERE room_id = p_room_id AND is_connected = true;

    IF v_player_count < 2 THEN
        PERFORM public.raise_game_error('not_enough_players', 'At least 2 players are required');
    END IF;

    -- 4. Clean up and Create New Deck
    -- Decide deck count: 2 decks for up to 4 players, 3 decks for more.
    v_deck_count := CASE WHEN v_player_count <= 4 THEN 2 ELSE 3 END;

    DELETE FROM public.game_cards WHERE room_id = p_room_id;

    -- Generate shuffled deck into draw_pile
    INSERT INTO public.game_cards (room_id, deck_index, suit, rank, zone, pile_position, is_printed_joker)
    SELECT
        p_room_id, d.idx, s.suit, r.rank, 'draw_pile',
        ROW_NUMBER() OVER (ORDER BY random()),
        false
    FROM generate_series(1, v_deck_count) d(idx)
    CROSS JOIN (VALUES ('clubs'), ('diamonds'), ('hearts'), ('spades')) s(suit)
    CROSS JOIN generate_series(1, 13) r(rank);

    -- 5. Deal 13 Cards to each player with specific positions (0-12)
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
        pile_position = d.hand_idx -- Assigns 0, 1, 2...12 for sorting
    FROM dealt_cards d
    JOIN active_players p ON p.player_num = d.assigned_player_num
    WHERE gc.id = d.id;

    -- 6. Select Joker Card (the indicator card)
    SELECT * INTO v_joker_card
    FROM public.game_cards
    WHERE room_id = p_room_id AND zone = 'draw_pile'
    ORDER BY pile_position ASC
    LIMIT 1;

    UPDATE public.rooms SET
        joker_card_id = v_joker_card.id,
        joker_rank = v_joker_card.rank,
        joker_suit = v_joker_card.suit,
        joker_zone = 'joker_indicator'
    WHERE id = p_room_id;

    UPDATE public.game_cards
    SET zone = 'joker_indicator', pile_position = 0
    WHERE id = v_joker_card.id;

    -- 7. Select Open Card (top of discard pile)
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

    UPDATE public.rooms
    SET open_card_id = v_open_card.id,
        open_card_rank = v_open_card.rank,
        open_card_suit = v_open_card.suit
    WHERE id = p_room_id;

    -- 8. Finalize Room state and Players
    -- Reset card counts for all players
    UPDATE public.players SET card_count = 13 
    WHERE room_id = p_room_id AND is_connected = true;

    -- Set game to playing status and assign first turn
    UPDATE public.rooms SET
        game_status = 'playing',
        turn_phase = 'must_draw',
        current_player_id = (
            SELECT id FROM public.players 
            WHERE room_id = p_room_id AND is_connected = true 
            ORDER BY seat_index LIMIT 1
        ),
        revision = revision + 1,
        updated_at = NOW()
    WHERE id = p_room_id;

    -- 9. Return success info
    RETURN jsonb_build_object(
        'status', 'started', 
        'cards_dealt', v_player_count * 13,
        'deck_count', v_deck_count
    );
END;
$$;


ALTER FUNCTION "public"."start_game"("p_room_id" "text", "p_expected_revision" bigint) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."toggle_ready"("p_room_id" "text", "p_is_ready" boolean) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN
  UPDATE public.players 
  SET is_ready = p_is_ready 
  WHERE room_id = p_room_id AND user_id = auth.uid();

  UPDATE public.rooms 
  SET revision = revision + 1 
  WHERE id = p_room_id;

  RETURN public.get_room_lobby_snapshot(p_room_id);
END;
$$;


ALTER FUNCTION "public"."toggle_ready"("p_room_id" "text", "p_is_ready" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."unlock_joker_with_set"("p_room_id" "text", "p_card_ids" bigint[]) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_player_id bigint;
    v_rank_count integer;
BEGIN
    SELECT id INTO v_player_id FROM public.players WHERE room_id = p_room_id AND user_id = v_user_id;

    -- 1. Validate: Exactly 4 cards, all owned by player, all same rank
    SELECT COUNT(DISTINCT rank) INTO v_rank_count
    FROM public.game_cards
    WHERE id = ANY(p_card_ids) 
      AND owner_player_id = v_player_id 
      AND zone = 'player_hand';

    IF v_rank_count = 1 AND array_length(p_card_ids, 1) = 4 THEN
        UPDATE public.players SET is_joker_unlocked = true WHERE id = v_player_id;
        
        -- Increment revision so others see the "Joker Unlocked" status
        UPDATE public.rooms SET revision = revision + 1 WHERE id = p_room_id;
        
        RETURN jsonb_build_object('success', true, 'message', 'Joker Unlocked!');
    ELSE
        RETURN jsonb_build_object('success', false, 'message', 'Invalid 4th card set');
    END IF;
END;
$$;


ALTER FUNCTION "public"."unlock_joker_with_set"("p_room_id" "text", "p_card_ids" bigint[]) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_ai_game_statistics"("p_player_score" integer, "p_player_rank" integer) RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
BEGIN

    UPDATE public.profiles
    SET
        games_played = games_played + 1,

        games_won = games_won +
            CASE
                WHEN p_player_rank = 1 THEN 1
                ELSE 0
            END,

        total_score = total_score + p_player_score,

        total_points = total_points +
            CASE
                WHEN p_player_rank = 1 THEN 50
                WHEN p_player_rank = 2 THEN 30
                WHEN p_player_rank = 3 THEN 20
                ELSE 10
            END,

        first_place = first_place +
            CASE WHEN p_player_rank = 1 THEN 1 ELSE 0 END,

        second_place = second_place +
            CASE WHEN p_player_rank = 2 THEN 1 ELSE 0 END,

        third_place = third_place +
            CASE WHEN p_player_rank = 3 THEN 1 ELSE 0 END,

        current_win_streak =
            CASE
                WHEN p_player_rank = 1
                    THEN current_win_streak + 1
                ELSE 0
            END,

        longest_win_streak =
            GREATEST(
                longest_win_streak,
                CASE
                    WHEN p_player_rank = 1
                        THEN current_win_streak + 1
                    ELSE current_win_streak
                END
            ),

        updated_at = now()

    WHERE id = auth.uid();

END;
$$;


ALTER FUNCTION "public"."update_ai_game_statistics"("p_player_score" integer, "p_player_rank" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_profile_statistics"("p_room_id" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_rec RECORD;
BEGIN

    FOR v_rec IN
        SELECT
            p.user_id,
            p.score,
            p.final_rank
        FROM public.players p
        WHERE p.room_id = p_room_id
    LOOP

        UPDATE public.profiles
        SET
            games_played = games_played + 1,

            games_won =
                games_won +
                CASE
                    WHEN v_rec.final_rank = 1 THEN 1
                    ELSE 0
                END,

            total_score = total_score + v_rec.score,

            total_points = total_points +
                CASE
                    WHEN v_rec.final_rank = 1 THEN 50
                    WHEN v_rec.final_rank = 2 THEN 30
                    WHEN v_rec.final_rank = 3 THEN 20
                    ELSE 10
                END,

            first_place =
                first_place +
                CASE
                    WHEN v_rec.final_rank = 1 THEN 1
                    ELSE 0
                END,

            second_place =
                second_place +
                CASE
                    WHEN v_rec.final_rank = 2 THEN 1
                    ELSE 0
                END,

            third_place =
                third_place +
                CASE
                    WHEN v_rec.final_rank = 3 THEN 1
                    ELSE 0
                END,

            current_win_streak =
                CASE
                    WHEN v_rec.final_rank = 1
                        THEN current_win_streak + 1
                    ELSE 0
                END,

            longest_win_streak =
                GREATEST(
                    longest_win_streak,
                    CASE
                        WHEN v_rec.final_rank = 1
                            THEN current_win_streak + 1
                        ELSE current_win_streak
                    END
                ),

            updated_at = now()

        WHERE id = v_rec.user_id;

    END LOOP;

END;
$$;


ALTER FUNCTION "public"."update_profile_statistics"("p_room_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."validate_show"("p_room_id" "text", "p_player_id" bigint, "p_grouped_card_ids" "jsonb") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    AS $$
DECLARE
    v_room public.rooms%ROWTYPE;
    v_player public.players%ROWTYPE;
    v_group jsonb;
    v_ids bigint[];
    v_group_size int;
    v_natural_count int;
    v_joker_count int;
    v_distinct_rank_count int;
    v_fourth_used boolean := false;
    v_total_cards int := 0;
    v_distinct_cards int := 0;
BEGIN
    SELECT * INTO v_room
    FROM public.rooms
    WHERE id::text = p_room_id::text;

    SELECT * INTO v_player
    FROM public.players
    WHERE id = p_player_id;

    -- Every card must be unique.
    SELECT COUNT(*) INTO v_total_cards
    FROM jsonb_array_elements(p_grouped_card_ids) g,
         jsonb_array_elements(g) c;

    SELECT COUNT(DISTINCT (c.value)::bigint)
    INTO v_distinct_cards
    FROM jsonb_array_elements(p_grouped_card_ids) g,
         jsonb_array_elements(g) c;

    IF v_total_cards <> v_distinct_cards THEN
        RETURN FALSE;
    END IF;

    -- Validate every group.
    FOR v_group IN
        SELECT jsonb_array_elements(p_grouped_card_ids)
    LOOP
        SELECT array_agg((x.value)::bigint)
        INTO v_ids
        FROM jsonb_array_elements(v_group) x;

        v_group_size := array_length(v_ids,1);

        IF v_group_size NOT IN (3,4) THEN
            RETURN FALSE;
        END IF;

        SELECT
            COUNT(*) FILTER (
                WHERE NOT (
                    v_player.is_joker_unlocked
                    AND rank = v_room.joker_rank
                )
            ),
            COUNT(*) FILTER (
                WHERE (
                    v_player.is_joker_unlocked
                    AND rank = v_room.joker_rank
                )
            ),
            COUNT(DISTINCT rank) FILTER (
                WHERE NOT (
                    v_player.is_joker_unlocked
                    AND rank = v_room.joker_rank
                )
            )
        INTO
            v_natural_count,
            v_joker_count,
            v_distinct_rank_count
        FROM public.game_cards
        WHERE id = ANY(v_ids);

        IF v_distinct_rank_count > 1 THEN
            RETURN FALSE;
        END IF;

        IF v_group_size = 4 THEN
            IF v_joker_count > 0 THEN
                RETURN FALSE;
            END IF;

            IF v_natural_count <> 4 THEN
                RETURN FALSE;
            END IF;

            IF v_fourth_used THEN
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

    RETURN TRUE;
END;
$$;


ALTER FUNCTION "public"."validate_show"("p_room_id" "text", "p_player_id" bigint, "p_grouped_card_ids" "jsonb") OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."backend_audit_log" (
    "id" bigint NOT NULL,
    "room_id" "text",
    "actor_user_id" "uuid",
    "action" "text" NOT NULL,
    "outcome" "text" NOT NULL,
    "request_id" "uuid",
    "revision" bigint,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "backend_audit_log_outcome_check" CHECK (("outcome" = ANY (ARRAY['success'::"text", 'rejected'::"text", 'failure'::"text"])))
);


ALTER TABLE "public"."backend_audit_log" OWNER TO "postgres";


ALTER TABLE "public"."backend_audit_log" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."backend_audit_log_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."game_cards" (
    "id" bigint NOT NULL,
    "room_id" "text" NOT NULL,
    "deck_index" integer NOT NULL,
    "suit" "text" NOT NULL,
    "rank" integer NOT NULL,
    "zone" "text" NOT NULL,
    "owner_player_id" bigint,
    "pile_position" integer,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "is_printed_joker" boolean DEFAULT false,
    CONSTRAINT "game_cards_rank_check" CHECK ((("rank" >= 1) AND ("rank" <= 13))),
    CONSTRAINT "game_cards_suit_check" CHECK (("suit" = ANY (ARRAY['clubs'::"text", 'diamonds'::"text", 'hearts'::"text", 'spades'::"text"]))),
    CONSTRAINT "game_cards_zone_check" CHECK (("zone" = ANY (ARRAY['draw_pile'::"text", 'discard_pile'::"text", 'player_hand'::"text", 'joker_indicator'::"text"])))
);


ALTER TABLE "public"."game_cards" OWNER TO "postgres";


ALTER TABLE "public"."game_cards" ALTER COLUMN "id" ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME "public"."game_cards_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."game_command_receipts" (
    "room_id" "text" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "command_id" "uuid" NOT NULL,
    "command_name" "text" NOT NULL,
    "response" "jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."game_command_receipts" OWNER TO "postgres";


ALTER TABLE "public"."game_events" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."game_events_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."payment_attempts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "payment_id" "uuid" NOT NULL,
    "attempt_number" integer NOT NULL,
    "razorpay_payment_id" "text",
    "status" "text" NOT NULL,
    "error_code" "text",
    "error_description" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."payment_attempts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."payment_refunds" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "payment_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "razorpay_refund_id" "text",
    "razorpay_payment_id" "text" NOT NULL,
    "amount" bigint NOT NULL,
    "currency" "text" DEFAULT 'INR'::"text" NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "speed_requested" "text",
    "speed_processed" "text",
    "receipt" "text",
    "reason" "text",
    "error_code" "text",
    "error_description" "text",
    "acquirer_data" "jsonb",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "processed_at" timestamp with time zone,
    "failed_at" timestamp with time zone,
    CONSTRAINT "payment_refunds_amount_check" CHECK (("amount" > 0)),
    CONSTRAINT "payment_refunds_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'processed'::"text", 'failed'::"text"])))
);


ALTER TABLE "public"."payment_refunds" OWNER TO "postgres";


CREATE OR REPLACE VIEW "public"."player_results" WITH ("security_invoker"='true') AS
 SELECT "p"."id",
    "p"."room_id",
    "p"."display_name",
    "p"."score",
    "p"."final_rank",
    "json_agg"("gc".* ORDER BY "gc"."rank") AS "cards"
   FROM ("public"."players" "p"
     LEFT JOIN "public"."game_cards" "gc" ON ((("gc"."owner_player_id" = "p"."id") AND ("gc"."zone" = 'player_hand'::"text"))))
  GROUP BY "p"."id", "p"."room_id", "p"."display_name", "p"."score", "p"."final_rank";


ALTER VIEW "public"."player_results" OWNER TO "postgres";


ALTER TABLE "public"."players" ALTER COLUMN "id" ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME "public"."players_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."razorpay_webhook_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "event_id" "text" NOT NULL,
    "event_type" "text" NOT NULL,
    "payload" "jsonb" NOT NULL,
    "processed" boolean DEFAULT false NOT NULL,
    "processing_error" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "processed_at" timestamp with time zone
);


ALTER TABLE "public"."razorpay_webhook_events" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rooms" (
    "id" "text" DEFAULT ("gen_random_uuid"())::"text" NOT NULL,
    "join_code" "text" NOT NULL,
    "host_user_id" "uuid" NOT NULL,
    "max_players" integer DEFAULT 4 NOT NULL,
    "revision" bigint DEFAULT 0 NOT NULL,
    "game_status" "text" DEFAULT 'waiting'::"text" NOT NULL,
    "current_player_id" bigint,
    "turn_phase" "text",
    "turn_deadline" timestamp with time zone,
    "timeout_seconds" integer DEFAULT 30 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "visibility" "text" DEFAULT 'private'::"text" NOT NULL,
    "table_name" "text",
    "invite_token" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "joker_rank" integer,
    "joker_suit" "text",
    "joker_card_id" bigint,
    "joker_zone" "text",
    "open_card_id" bigint,
    "open_card_rank" "text",
    "open_card_suit" "text",
    CONSTRAINT "rooms_game_status_check" CHECK (("game_status" = ANY (ARRAY['waiting'::"text", 'playing'::"text", 'round_ended'::"text", 'finished'::"text", 'abandoned'::"text"]))),
    CONSTRAINT "rooms_max_players_check" CHECK ((("max_players" >= 2) AND ("max_players" <= 10))),
    CONSTRAINT "rooms_timeout_seconds_check" CHECK ((("timeout_seconds" >= 5) AND ("timeout_seconds" <= 300))),
    CONSTRAINT "rooms_visibility_check" CHECK (("visibility" = ANY (ARRAY['private'::"text", 'public'::"text", 'matchmaking'::"text"])))
);


ALTER TABLE "public"."rooms" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."rpc_rate_limits" (
    "bucket_key" "text" NOT NULL,
    "window_started_at" timestamp with time zone NOT NULL,
    "request_count" integer DEFAULT 0 NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "rpc_rate_limits_request_count_check" CHECK (("request_count" >= 0))
);


ALTER TABLE "public"."rpc_rate_limits" OWNER TO "postgres";


ALTER TABLE ONLY "public"."backend_audit_log"
    ADD CONSTRAINT "backend_audit_log_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."game_cards"
    ADD CONSTRAINT "game_cards_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."game_cards"
    ADD CONSTRAINT "game_cards_room_id_deck_index_suit_rank_key" UNIQUE ("room_id", "deck_index", "suit", "rank");



ALTER TABLE ONLY "public"."game_command_receipts"
    ADD CONSTRAINT "game_command_receipts_pkey" PRIMARY KEY ("room_id", "user_id", "command_id");



ALTER TABLE ONLY "public"."game_events"
    ADD CONSTRAINT "game_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."game_events"
    ADD CONSTRAINT "game_events_room_id_revision_key" UNIQUE ("room_id", "revision");



ALTER TABLE ONLY "public"."payment_attempts"
    ADD CONSTRAINT "payment_attempts_payment_id_attempt_number_key" UNIQUE ("payment_id", "attempt_number");



ALTER TABLE ONLY "public"."payment_attempts"
    ADD CONSTRAINT "payment_attempts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."payment_refunds"
    ADD CONSTRAINT "payment_refunds_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."payment_refunds"
    ADD CONSTRAINT "payment_refunds_razorpay_refund_id_key" UNIQUE ("razorpay_refund_id");



ALTER TABLE ONLY "public"."payments"
    ADD CONSTRAINT "payments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."payments"
    ADD CONSTRAINT "payments_razorpay_order_id_key" UNIQUE ("razorpay_order_id");



ALTER TABLE ONLY "public"."payments"
    ADD CONSTRAINT "payments_razorpay_payment_id_key" UNIQUE ("razorpay_payment_id");



ALTER TABLE ONLY "public"."payments"
    ADD CONSTRAINT "payments_receipt_key" UNIQUE ("receipt");



ALTER TABLE ONLY "public"."players"
    ADD CONSTRAINT "players_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."players"
    ADD CONSTRAINT "players_room_id_seat_index_key" UNIQUE ("room_id", "seat_index");



ALTER TABLE ONLY "public"."players"
    ADD CONSTRAINT "players_room_id_user_id_key" UNIQUE ("room_id", "user_id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_notification_topic_key" UNIQUE ("notification_topic");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."razorpay_webhook_events"
    ADD CONSTRAINT "razorpay_webhook_events_event_id_key" UNIQUE ("event_id");



ALTER TABLE ONLY "public"."razorpay_webhook_events"
    ADD CONSTRAINT "razorpay_webhook_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_join_code_key" UNIQUE ("join_code");



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."rpc_rate_limits"
    ADD CONSTRAINT "rpc_rate_limits_pkey" PRIMARY KEY ("bucket_key");



CREATE INDEX "attempts_payment_id_idx" ON "public"."payment_attempts" USING "btree" ("payment_id");



CREATE INDEX "game_cards_owner_idx" ON "public"."game_cards" USING "btree" ("owner_player_id");



CREATE INDEX "game_cards_room_pile_position_idx" ON "public"."game_cards" USING "btree" ("room_id", "zone", "pile_position");



CREATE INDEX "game_cards_room_zone_idx" ON "public"."game_cards" USING "btree" ("room_id", "zone");



CREATE INDEX "game_events_room_revision_idx" ON "public"."game_events" USING "btree" ("room_id", "revision");



CREATE INDEX "idx_profiles_display_name" ON "public"."profiles" USING "btree" ("display_name");



CREATE INDEX "idx_profiles_email" ON "public"."profiles" USING "btree" ("email");



CREATE UNIQUE INDEX "payment_refunds_one_active_refund_idx" ON "public"."payment_refunds" USING "btree" ("payment_id") WHERE ("status" = ANY (ARRAY['pending'::"text", 'processed'::"text"]));



CREATE INDEX "payment_refunds_payment_id_idx" ON "public"."payment_refunds" USING "btree" ("payment_id");



CREATE INDEX "payment_refunds_status_idx" ON "public"."payment_refunds" USING "btree" ("status");



CREATE INDEX "payment_refunds_user_id_idx" ON "public"."payment_refunds" USING "btree" ("user_id");



CREATE INDEX "payments_created_at_idx" ON "public"."payments" USING "btree" ("created_at");



CREATE INDEX "payments_order_id_idx" ON "public"."payments" USING "btree" ("razorpay_order_id");



CREATE INDEX "payments_status_idx" ON "public"."payments" USING "btree" ("status");



CREATE INDEX "payments_user_id_idx" ON "public"."payments" USING "btree" ("user_id");



CREATE INDEX "players_presence_idx" ON "public"."players" USING "btree" ("room_id", "is_connected", "last_seen_at");



CREATE INDEX "players_room_id_idx" ON "public"."players" USING "btree" ("room_id");



CREATE INDEX "players_user_id_idx" ON "public"."players" USING "btree" ("user_id");



CREATE INDEX "rooms_cleanup_idx" ON "public"."rooms" USING "btree" ("updated_at") WHERE ("game_status" = ANY (ARRAY['abandoned'::"text", 'finished'::"text"]));



CREATE INDEX "rooms_due_turn_timeout_idx" ON "public"."rooms" USING "btree" ("turn_deadline") WHERE (("game_status" = 'playing'::"text") AND ("turn_deadline" IS NOT NULL));



CREATE INDEX "rooms_join_code_idx" ON "public"."rooms" USING "btree" ("join_code");



CREATE INDEX "rooms_matchmaking_waiting_idx" ON "public"."rooms" USING "btree" ("max_players", "created_at") WHERE (("game_status" = 'waiting'::"text") AND ("visibility" = 'matchmaking'::"text"));



CREATE INDEX "rooms_public_waiting_idx" ON "public"."rooms" USING "btree" ("created_at") WHERE (("game_status" = 'waiting'::"text") AND ("visibility" = 'public'::"text"));



CREATE OR REPLACE TRIGGER "payment_attempts_updated_at" BEFORE UPDATE ON "public"."payment_attempts" FOR EACH ROW EXECUTE FUNCTION "public"."set_payment_updated_at"();



CREATE OR REPLACE TRIGGER "payments_updated_at" BEFORE UPDATE ON "public"."payments" FOR EACH ROW EXECUTE FUNCTION "public"."set_payment_updated_at"();



ALTER TABLE ONLY "public"."backend_audit_log"
    ADD CONSTRAINT "backend_audit_log_actor_user_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "auth"."users"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."backend_audit_log"
    ADD CONSTRAINT "backend_audit_log_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "public"."rooms"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."game_cards"
    ADD CONSTRAINT "game_cards_owner_player_id_fkey" FOREIGN KEY ("owner_player_id") REFERENCES "public"."players"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."game_cards"
    ADD CONSTRAINT "game_cards_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "public"."rooms"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."game_command_receipts"
    ADD CONSTRAINT "game_command_receipts_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "public"."rooms"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."game_command_receipts"
    ADD CONSTRAINT "game_command_receipts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."game_events"
    ADD CONSTRAINT "game_events_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "public"."rooms"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."payment_attempts"
    ADD CONSTRAINT "payment_attempts_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."payments"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."payment_refunds"
    ADD CONSTRAINT "payment_refunds_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."payments"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."payment_refunds"
    ADD CONSTRAINT "payment_refunds_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."payments"
    ADD CONSTRAINT "payments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id");



ALTER TABLE ONLY "public"."players"
    ADD CONSTRAINT "players_room_id_fkey" FOREIGN KEY ("room_id") REFERENCES "public"."rooms"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."players"
    ADD CONSTRAINT "players_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY ("id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_current_player_id_fkey" FOREIGN KEY ("current_player_id") REFERENCES "public"."players"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_host_user_id_fkey" FOREIGN KEY ("host_user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_joker_card_id_fkey" FOREIGN KEY ("joker_card_id") REFERENCES "public"."game_cards"("id");



ALTER TABLE ONLY "public"."rooms"
    ADD CONSTRAINT "rooms_open_card_id_fkey" FOREIGN KEY ("open_card_id") REFERENCES "public"."game_cards"("id") ON DELETE SET NULL;



CREATE POLICY "Users can read own profile" ON "public"."profiles" FOR SELECT TO "authenticated" USING (("id" = "auth"."uid"()));



CREATE POLICY "Users can update own profile" ON "public"."profiles" FOR UPDATE TO "authenticated" USING (("id" = "auth"."uid"())) WITH CHECK (("id" = "auth"."uid"()));



CREATE POLICY "Users can view own payment attempts" ON "public"."payment_attempts" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."payments" "p"
  WHERE (("p"."id" = "payment_attempts"."payment_id") AND ("p"."user_id" = "auth"."uid"())))));



CREATE POLICY "Users can view own payments" ON "public"."payments" FOR SELECT TO "authenticated" USING (("auth"."uid"() = "user_id"));



CREATE POLICY "Users can view own refunds" ON "public"."payment_refunds" FOR SELECT TO "authenticated" USING (("auth"."uid"() = "user_id"));



ALTER TABLE "public"."backend_audit_log" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."game_cards" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."game_command_receipts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."game_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "host_or_member_can_read_rooms" ON "public"."rooms" FOR SELECT TO "authenticated" USING ((("host_user_id" = "auth"."uid"()) OR "public"."is_room_member"("id")));



CREATE POLICY "host_updates_room" ON "public"."rooms" FOR UPDATE TO "authenticated" USING (("host_user_id" = "auth"."uid"())) WITH CHECK (("host_user_id" = "auth"."uid"()));



CREATE POLICY "members can read game events" ON "public"."game_events" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."players" "p"
  WHERE (("p"."room_id" = "game_events"."room_id") AND ("p"."user_id" = "auth"."uid"())))));



CREATE POLICY "members can read public card zones" ON "public"."game_cards" FOR SELECT TO "authenticated" USING (("public"."is_room_member"("room_id") AND (("zone" <> 'player_hand'::"text") OR ("owner_player_id" IN ( SELECT "players"."id"
   FROM "public"."players"
  WHERE ("players"."user_id" = "auth"."uid"()))))));



CREATE POLICY "members can read room players" ON "public"."players" FOR SELECT TO "authenticated" USING ("public"."is_room_member"("room_id"));



CREATE POLICY "members_can_read_rooms" ON "public"."rooms" FOR SELECT TO "authenticated" USING ("public"."is_room_member"("id"));



ALTER TABLE "public"."payment_attempts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."payment_refunds" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."payments" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."players" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."razorpay_webhook_events" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rooms" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."rpc_rate_limits" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";






ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."game_cards";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."players";



ALTER PUBLICATION "supabase_realtime" ADD TABLE ONLY "public"."rooms";



GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";






















































































































































GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."game_events" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."game_events" TO "authenticated";
GRANT ALL ON TABLE "public"."game_events" TO "service_role";



GRANT ALL ON FUNCTION "public"."append_game_event"("p_room_id" "text", "p_revision" bigint, "p_event_type" "text", "p_message" "text", "p_payload" "jsonb") TO "anon";
GRANT ALL ON FUNCTION "public"."append_game_event"("p_room_id" "text", "p_revision" bigint, "p_event_type" "text", "p_message" "text", "p_payload" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."append_game_event"("p_room_id" "text", "p_revision" bigint, "p_event_type" "text", "p_message" "text", "p_payload" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."backend_health"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."backend_health"() TO "service_role";



GRANT ALL ON FUNCTION "public"."calculate_player_round_penalty"("p_room_id" "text", "p_player_id" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."calculate_player_round_penalty"("p_room_id" "text", "p_player_id" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."calculate_player_round_penalty"("p_room_id" "text", "p_player_id" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."calculate_rankings"("p_room_id" "text", "p_winner_player_id" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."calculate_rankings"("p_room_id" "text", "p_winner_player_id" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."calculate_rankings"("p_room_id" "text", "p_winner_player_id" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."calculate_score_for_player"("p_room_id" "text", "p_player_id" bigint, "p_is_show_called_player" boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."calculate_score_for_player"("p_room_id" "text", "p_player_id" bigint, "p_is_show_called_player" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."calculate_score_for_player"("p_room_id" "text", "p_player_id" bigint, "p_is_show_called_player" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."calculate_set_score"("p_count" integer, "p_joker_count" integer, "p_fourth_card_used" boolean, "p_current_score" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."calculate_set_score"("p_count" integer, "p_joker_count" integer, "p_fourth_card_used" boolean, "p_current_score" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."calculate_set_score"("p_count" integer, "p_joker_count" integer, "p_fourth_card_used" boolean, "p_current_score" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."check_email_exists"("p_email" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."check_email_exists"("p_email" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."check_email_exists"("p_email" "text") TO "service_role";



GRANT ALL ON TABLE "public"."payments" TO "anon";
GRANT ALL ON TABLE "public"."payments" TO "authenticated";
GRANT ALL ON TABLE "public"."payments" TO "service_role";



GRANT ALL ON FUNCTION "public"."claim_full_refund"("p_payment_id" "uuid", "p_user_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."claim_full_refund"("p_payment_id" "uuid", "p_user_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."claim_full_refund"("p_payment_id" "uuid", "p_user_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."cleanup_abandoned_game_rooms"("p_older_than_hours" integer, "p_limit" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cleanup_abandoned_game_rooms"("p_older_than_hours" integer, "p_limit" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."cleanup_backend_operational_data"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cleanup_backend_operational_data"() TO "service_role";



GRANT ALL ON FUNCTION "public"."cleanup_finished_games"() TO "anon";
GRANT ALL ON FUNCTION "public"."cleanup_finished_games"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."cleanup_finished_games"() TO "service_role";



GRANT ALL ON FUNCTION "public"."create_table"("p_display_name" "text", "p_table_name" "text", "p_max_players" integer, "p_visibility" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."create_table"("p_display_name" "text", "p_table_name" "text", "p_max_players" integer, "p_visibility" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."create_table"("p_display_name" "text", "p_table_name" "text", "p_max_players" integer, "p_visibility" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."debug_auth"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."debug_auth"() TO "service_role";



GRANT ALL ON FUNCTION "public"."declare_and_end_game"("p_room_id" "text", "p_grouped_card_ids" "jsonb") TO "anon";
GRANT ALL ON FUNCTION "public"."declare_and_end_game"("p_room_id" "text", "p_grouped_card_ids" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."declare_and_end_game"("p_room_id" "text", "p_grouped_card_ids" "jsonb") TO "service_role";



GRANT ALL ON FUNCTION "public"."declare_game_end"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."declare_game_end"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."declare_game_end"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."discard_card"("p_room_id" "text", "p_card_id" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."discard_card"("p_room_id" "text", "p_card_id" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."discard_card"("p_room_id" "text", "p_card_id" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."discover_rejoinable_sessions"() TO "anon";
GRANT ALL ON FUNCTION "public"."discover_rejoinable_sessions"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."discover_rejoinable_sessions"() TO "service_role";



GRANT ALL ON FUNCTION "public"."draw_card"("p_room_id" "text", "p_source" "text", "p_expected_revision" bigint, "p_command_id" "uuid") TO "anon";
GRANT ALL ON FUNCTION "public"."draw_card"("p_room_id" "text", "p_source" "text", "p_expected_revision" bigint, "p_command_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."draw_card"("p_room_id" "text", "p_source" "text", "p_expected_revision" bigint, "p_command_id" "uuid") TO "service_role";



GRANT ALL ON FUNCTION "public"."draw_from_deck"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."draw_from_deck"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."draw_from_deck"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."draw_from_open_card"("p_room_id" "text", "p_expected_open_card_id" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."draw_from_open_card"("p_room_id" "text", "p_expected_open_card_id" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."draw_from_open_card"("p_room_id" "text", "p_expected_open_card_id" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."enforce_rpc_rate_limit"("p_scope" "text", "p_limit" integer, "p_window_seconds" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."enforce_rpc_rate_limit"("p_scope" "text", "p_limit" integer, "p_window_seconds" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."enforce_rpc_rate_limit"("p_scope" "text", "p_limit" integer, "p_window_seconds" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."finish_game"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."finish_game"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."finish_game"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."generate_join_code"() TO "anon";
GRANT ALL ON FUNCTION "public"."generate_join_code"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."generate_join_code"() TO "service_role";



GRANT ALL ON FUNCTION "public"."get_game_state_snapshot"("p_room_id" "text", "p_after_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."get_game_state_snapshot"("p_room_id" "text", "p_after_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_game_state_snapshot"("p_room_id" "text", "p_after_revision" bigint) TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "anon";
GRANT ALL ON TABLE "public"."profiles" TO "authenticated";
GRANT ALL ON TABLE "public"."profiles" TO "service_role";



GRANT ALL ON FUNCTION "public"."get_or_create_profile"("p_display_name" "text", "p_email" "text", "p_photo_url" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_or_create_profile"("p_display_name" "text", "p_email" "text", "p_photo_url" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_or_create_profile"("p_display_name" "text", "p_email" "text", "p_photo_url" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_or_create_user"("p_name" "text", "p_email" "text", "p_firebase_uid" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_or_create_user"("p_name" "text", "p_email" "text", "p_firebase_uid" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_or_create_user"("p_name" "text", "p_email" "text", "p_firebase_uid" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_player_rank_groups"("p_room_id" "text", "p_player_id" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."get_player_rank_groups"("p_room_id" "text", "p_player_id" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_player_rank_groups"("p_room_id" "text", "p_player_id" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."get_private_hand_snapshot"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_private_hand_snapshot"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_private_hand_snapshot"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_private_invite"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_private_invite"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_private_invite"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_public_game_snapshot"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_public_game_snapshot"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_public_game_snapshot"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."get_room_lobby_snapshot"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."get_room_lobby_snapshot"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_room_lobby_snapshot"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."heartbeat_game_presence"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."heartbeat_game_presence"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."heartbeat_game_presence"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."is_room_member"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."is_room_member"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."is_room_member"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."join_game_room"("p_join_code" "text", "p_display_name" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."join_game_room"("p_join_code" "text", "p_display_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."join_game_room"("p_join_code" "text", "p_display_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."join_matchmaking"("p_display_name" "text", "p_max_players" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."join_matchmaking"("p_display_name" "text", "p_max_players" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."join_matchmaking"("p_display_name" "text", "p_max_players" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."join_private_invite"("p_invite_token" "uuid", "p_display_name" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."join_private_invite"("p_invite_token" "uuid", "p_display_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."join_private_invite"("p_invite_token" "uuid", "p_display_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."join_public_table"("p_room_id" "text", "p_display_name" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."join_public_table"("p_room_id" "text", "p_display_name" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."join_public_table"("p_room_id" "text", "p_display_name" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."leave_game"("p_room_id" "text", "p_expected_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."leave_game"("p_room_id" "text", "p_expected_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."leave_game"("p_room_id" "text", "p_expected_revision" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."list_public_tables"("p_limit" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."list_public_tables"("p_limit" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."list_public_tables"("p_limit" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."mark_stale_game_presence"("p_stale_after_seconds" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."mark_stale_game_presence"("p_stale_after_seconds" integer) TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."players" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."players" TO "authenticated";
GRANT ALL ON TABLE "public"."players" TO "service_role";



REVOKE ALL ON FUNCTION "public"."next_connected_player"("p_room_id" "text", "p_after_seat_index" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."next_connected_player"("p_room_id" "text", "p_after_seat_index" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."process_rank_group"("p_natural_count" integer, "p_remaining_jokers" integer, "p_fourth_card_used" boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."process_rank_group"("p_natural_count" integer, "p_remaining_jokers" integer, "p_fourth_card_used" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."process_rank_group"("p_natural_count" integer, "p_remaining_jokers" integer, "p_fourth_card_used" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."raise_game_error"("p_code" "text", "p_message" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."raise_game_error"("p_code" "text", "p_message" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."raise_game_error"("p_code" "text", "p_message" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."recover_game_session"("p_room_id" "text", "p_after_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."recover_game_session"("p_room_id" "text", "p_after_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."recover_game_session"("p_room_id" "text", "p_after_revision" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."reorder_hand"("p_room_id" "text", "p_card_ids" bigint[]) TO "anon";
GRANT ALL ON FUNCTION "public"."reorder_hand"("p_room_id" "text", "p_card_ids" bigint[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."reorder_hand"("p_room_id" "text", "p_card_ids" bigint[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."request_rematch"("p_room_id" "text", "p_expected_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."request_rematch"("p_room_id" "text", "p_expected_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."request_rematch"("p_room_id" "text", "p_expected_revision" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."reshuffle_discard_pile"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."reshuffle_discard_pile"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."reshuffle_discard_pile"("p_room_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."resolve_due_game_timeouts"("p_limit" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."resolve_due_game_timeouts"("p_limit" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."resolve_turn_timeout"("p_room_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."resolve_turn_timeout"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "anon";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "service_role";



GRANT ALL ON FUNCTION "public"."set_game_connection_state"("p_room_id" "text", "p_is_connected" boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."set_game_connection_state"("p_room_id" "text", "p_is_connected" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_game_connection_state"("p_room_id" "text", "p_is_connected" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."set_payment_updated_at"() TO "anon";
GRANT ALL ON FUNCTION "public"."set_payment_updated_at"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_payment_updated_at"() TO "service_role";



GRANT ALL ON FUNCTION "public"."set_player_ready"("p_room_id" "text", "p_is_ready" boolean, "p_expected_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."set_player_ready"("p_room_id" "text", "p_is_ready" boolean, "p_expected_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."set_player_ready"("p_room_id" "text", "p_is_ready" boolean, "p_expected_revision" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."start_game"("p_room_id" "text", "p_expected_revision" bigint) TO "anon";
GRANT ALL ON FUNCTION "public"."start_game"("p_room_id" "text", "p_expected_revision" bigint) TO "authenticated";
GRANT ALL ON FUNCTION "public"."start_game"("p_room_id" "text", "p_expected_revision" bigint) TO "service_role";



GRANT ALL ON FUNCTION "public"."toggle_ready"("p_room_id" "text", "p_is_ready" boolean) TO "anon";
GRANT ALL ON FUNCTION "public"."toggle_ready"("p_room_id" "text", "p_is_ready" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."toggle_ready"("p_room_id" "text", "p_is_ready" boolean) TO "service_role";



GRANT ALL ON FUNCTION "public"."unlock_joker_with_set"("p_room_id" "text", "p_card_ids" bigint[]) TO "anon";
GRANT ALL ON FUNCTION "public"."unlock_joker_with_set"("p_room_id" "text", "p_card_ids" bigint[]) TO "authenticated";
GRANT ALL ON FUNCTION "public"."unlock_joker_with_set"("p_room_id" "text", "p_card_ids" bigint[]) TO "service_role";



GRANT ALL ON FUNCTION "public"."update_ai_game_statistics"("p_player_score" integer, "p_player_rank" integer) TO "anon";
GRANT ALL ON FUNCTION "public"."update_ai_game_statistics"("p_player_score" integer, "p_player_rank" integer) TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_ai_game_statistics"("p_player_score" integer, "p_player_rank" integer) TO "service_role";



GRANT ALL ON FUNCTION "public"."update_profile_statistics"("p_room_id" "text") TO "anon";
GRANT ALL ON FUNCTION "public"."update_profile_statistics"("p_room_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_profile_statistics"("p_room_id" "text") TO "service_role";



GRANT ALL ON FUNCTION "public"."validate_show"("p_room_id" "text", "p_player_id" bigint, "p_grouped_card_ids" "jsonb") TO "anon";
GRANT ALL ON FUNCTION "public"."validate_show"("p_room_id" "text", "p_player_id" bigint, "p_grouped_card_ids" "jsonb") TO "authenticated";
GRANT ALL ON FUNCTION "public"."validate_show"("p_room_id" "text", "p_player_id" bigint, "p_grouped_card_ids" "jsonb") TO "service_role";


















GRANT ALL ON TABLE "public"."backend_audit_log" TO "service_role";



GRANT ALL ON SEQUENCE "public"."backend_audit_log_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."backend_audit_log_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."backend_audit_log_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."game_cards" TO "anon";
GRANT ALL ON TABLE "public"."game_cards" TO "authenticated";
GRANT ALL ON TABLE "public"."game_cards" TO "service_role";



GRANT ALL ON SEQUENCE "public"."game_cards_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."game_cards_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."game_cards_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."game_command_receipts" TO "anon";
GRANT ALL ON TABLE "public"."game_command_receipts" TO "authenticated";
GRANT ALL ON TABLE "public"."game_command_receipts" TO "service_role";



GRANT ALL ON SEQUENCE "public"."game_events_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."game_events_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."game_events_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."payment_attempts" TO "anon";
GRANT ALL ON TABLE "public"."payment_attempts" TO "authenticated";
GRANT ALL ON TABLE "public"."payment_attempts" TO "service_role";



GRANT ALL ON TABLE "public"."payment_refunds" TO "anon";
GRANT ALL ON TABLE "public"."payment_refunds" TO "authenticated";
GRANT ALL ON TABLE "public"."payment_refunds" TO "service_role";



GRANT ALL ON TABLE "public"."player_results" TO "service_role";



GRANT ALL ON SEQUENCE "public"."players_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."players_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."players_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."razorpay_webhook_events" TO "anon";
GRANT ALL ON TABLE "public"."razorpay_webhook_events" TO "authenticated";
GRANT ALL ON TABLE "public"."razorpay_webhook_events" TO "service_role";



GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rooms" TO "anon";
GRANT SELECT,REFERENCES,TRIGGER,TRUNCATE,MAINTAIN ON TABLE "public"."rooms" TO "authenticated";
GRANT ALL ON TABLE "public"."rooms" TO "service_role";



GRANT ALL ON TABLE "public"."rpc_rate_limits" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";



































