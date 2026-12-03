-- Fix players.display_name references

CREATE OR REPLACE FUNCTION public.get_game_state_snapshot (
  p_room_id        text,
  p_after_revision bigint DEFAULT 0
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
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
$function$;
-- Fix leave_game player name reference

CREATE OR REPLACE FUNCTION public.leave_game (
  p_room_id text,
  p_expected_revision bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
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
$function$;
-- debug_auth must never be available to normal clients

REVOKE EXECUTE
ON FUNCTION public.debug_auth()
FROM PUBLIC, anon, authenticated;
