-- Expose waiting Quick Match ('matchmaking') rooms in Open Public Tables
-- and allow joining them via join_public_table or join_matchmaking.

CREATE OR REPLACE FUNCTION public.list_public_tables(
  p_limit integer DEFAULT 30
)
RETURNS jsonb
LANGUAGE sql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT COALESCE(jsonb_agg(row_data ORDER BY created_at), '[]'::jsonb)
  FROM (
    SELECT
      r.created_at,
      jsonb_build_object(
        'room_id', r.id,
        'table_name', COALESCE(NULLIF(trim(r.table_name), ''), 'Public Table'),
        'max_players', r.max_players,
        'player_count', COUNT(p.id),
        'created_at', r.created_at
      ) AS row_data
    FROM public.rooms r
    LEFT JOIN public.players p ON p.room_id = r.id AND p.is_connected = true
    WHERE r.game_status = 'waiting'
      AND r.visibility IN ('public', 'matchmaking')
    GROUP BY r.id
    HAVING COUNT(p.id) > 0
       AND COUNT(p.id) < r.max_players
    ORDER BY r.created_at ASC
    LIMIT LEAST(GREATEST(p_limit, 1), 100)
  ) t;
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
    AND visibility IN ('public', 'matchmaking')
  FOR UPDATE;

  IF NOT FOUND THEN
    PERFORM public.raise_game_error('room_not_found', 'Public table not found');
  END IF;
  IF v_room.game_status <> 'waiting' THEN
    PERFORM public.raise_game_error('game_already_started', 'Table is closed');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.players WHERE room_id = p_room_id AND user_id = v_user_id
  ) THEN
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
    SET display_name = EXCLUDED.display_name, is_connected = true;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = p_room_id;

  RETURN public.get_room_lobby_snapshot(p_room_id);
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
  WHERE r.visibility IN ('matchmaking', 'public')
    AND r.game_status = 'waiting'
    AND r.max_players = p_max_players
    AND (SELECT COUNT(*) FROM public.players p WHERE p.room_id = r.id) < r.max_players
  ORDER BY (r.visibility = 'matchmaking') DESC, r.created_at ASC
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
    SET is_connected = true, display_name = EXCLUDED.display_name;

  UPDATE public.rooms
  SET revision = revision + 1, updated_at = now()
  WHERE id = v_room.id;

  RETURN public.get_room_lobby_snapshot(v_room.id);
END;
$$;

REVOKE ALL ON FUNCTION public.list_public_tables(integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_public_tables(integer) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_public_table(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_public_table(text, text) TO authenticated, service_role;

REVOKE ALL ON FUNCTION public.join_matchmaking(text, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.join_matchmaking(text, integer) TO authenticated, service_role;
