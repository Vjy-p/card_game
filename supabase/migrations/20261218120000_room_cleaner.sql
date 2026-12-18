-- Room cleaner: automatic cleanup of stale waiting rooms, abandoned playing rooms,
-- finished/abandoned/round_ended rooms, and operational tables via pg_cron + RPCs.

-- ============================================================================
-- 1. ENSURE SAFE CASCADING DELETE ON ROOMS.JOKER_CARD_ID
-- ============================================================================

ALTER TABLE public.rooms
  DROP CONSTRAINT IF EXISTS rooms_joker_card_id_fkey,
  ADD CONSTRAINT rooms_joker_card_id_fkey
    FOREIGN KEY (joker_card_id) REFERENCES public.game_cards(id) ON DELETE SET NULL;

-- ============================================================================
-- 2. PARTIAL INDEXES FOR FAST ROOM CLEANER QUERIES
-- ============================================================================

CREATE INDEX IF NOT EXISTS rooms_waiting_cleanup_idx
  ON public.rooms USING btree (updated_at)
  WHERE (game_status = 'waiting');

CREATE INDEX IF NOT EXISTS rooms_playing_cleanup_idx
  ON public.rooms USING btree (updated_at)
  WHERE (game_status = 'playing');

DROP INDEX IF EXISTS public.rooms_cleanup_idx;
CREATE INDEX rooms_cleanup_idx
  ON public.rooms USING btree (updated_at)
  WHERE (game_status = ANY (ARRAY['abandoned'::text, 'finished'::text, 'round_ended'::text]));

-- ============================================================================
-- 3. ROOM CLEANER FUNCTIONS
-- ============================================================================

CREATE OR REPLACE FUNCTION public.cleanup_abandoned_game_rooms(
  p_older_than_hours integer DEFAULT 2,
  p_limit            integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_count integer;
  v_hours integer := GREATEST(0, COALESCE(p_older_than_hours, 2));
  v_limit integer := GREATEST(1, LEAST(COALESCE(p_limit, 100), 500));
BEGIN
  WITH doomed AS (
    SELECT r.id
    FROM public.rooms r
    WHERE r.game_status IN ('abandoned', 'finished', 'round_ended')
      AND r.updated_at < now() - make_interval(hours => v_hours)
    ORDER BY r.updated_at ASC
    FOR UPDATE OF r SKIP LOCKED
    LIMIT v_limit
  )
  DELETE FROM public.rooms r
  USING doomed d
  WHERE r.id = d.id;

  GET DIAGNOSTICS v_count = row_count;
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION public.cleanup_stale_game_rooms(
  p_waiting_stale_minutes       integer DEFAULT 30,
  p_playing_abandoned_minutes   integer DEFAULT 30,
  p_finished_older_than_minutes integer DEFAULT 120,
  p_limit                       integer DEFAULT 100
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_waiting_minutes  integer := GREATEST(1, COALESCE(p_waiting_stale_minutes, 30));
  v_playing_minutes  integer := GREATEST(1, COALESCE(p_playing_abandoned_minutes, 30));
  v_finished_minutes integer := GREATEST(1, COALESCE(p_finished_older_than_minutes, 120));
  v_batch_limit      integer := GREATEST(1, LEAST(COALESCE(p_limit, 100), 500));
  v_playing_abandoned integer := 0;
  v_waiting_deleted   integer := 0;
  v_finished_deleted  integer := 0;
BEGIN
  -- 1. Transition stalled playing rooms with no recent player activity to abandoned.
  WITH stalled_playing AS (
    SELECT r.id
    FROM public.rooms r
    WHERE r.game_status = 'playing'
      AND r.updated_at < now() - make_interval(mins => v_playing_minutes)
      AND (
        r.turn_deadline IS NULL
        OR r.turn_deadline < now() - make_interval(mins => v_playing_minutes)
      )
      AND NOT EXISTS (
        SELECT 1
        FROM public.players p
        WHERE p.room_id = r.id
          AND p.is_connected = true
          AND p.last_seen_at >= now() - make_interval(mins => v_playing_minutes)
      )
    ORDER BY r.updated_at ASC
    FOR UPDATE OF r SKIP LOCKED
    LIMIT v_batch_limit
  )
  UPDATE public.rooms r
  SET
    game_status = 'abandoned',
    current_player_id = NULL,
    turn_phase = NULL,
    turn_deadline = NULL,
    revision = r.revision + 1,
    updated_at = now()
  FROM stalled_playing sp
  WHERE r.id = sp.id;

  GET DIAGNOSTICS v_playing_abandoned = row_count;

  -- 2. Delete orphaned empty waiting rooms (>5 min) and stale inactive waiting rooms.
  WITH stale_waiting AS (
    SELECT r.id
    FROM public.rooms r
    WHERE r.game_status = 'waiting'
      AND (
        (
          r.updated_at < now() - interval '5 minutes'
          AND NOT EXISTS (
            SELECT 1
            FROM public.players p
            WHERE p.room_id = r.id
          )
        )
        OR (
          r.updated_at < now() - make_interval(mins => v_waiting_minutes)
          AND NOT EXISTS (
            SELECT 1
            FROM public.players p
            WHERE p.room_id = r.id
              AND p.last_seen_at >= now() - make_interval(mins => v_waiting_minutes)
          )
        )
      )
    ORDER BY r.updated_at ASC
    FOR UPDATE OF r SKIP LOCKED
    LIMIT v_batch_limit
  )
  DELETE FROM public.rooms r
  USING stale_waiting sw
  WHERE r.id = sw.id;

  GET DIAGNOSTICS v_waiting_deleted = row_count;

  -- 3. Delete finished, abandoned, and round_ended rooms past retention window.
  WITH doomed_finished AS (
    SELECT r.id
    FROM public.rooms r
    WHERE r.game_status IN ('abandoned', 'finished', 'round_ended')
      AND r.updated_at < now() - make_interval(mins => v_finished_minutes)
    ORDER BY r.updated_at ASC
    FOR UPDATE OF r SKIP LOCKED
    LIMIT v_batch_limit
  )
  DELETE FROM public.rooms r
  USING doomed_finished df
  WHERE r.id = df.id;

  GET DIAGNOSTICS v_finished_deleted = row_count;

  RETURN jsonb_build_object(
    'playing_marked_abandoned', v_playing_abandoned,
    'waiting_rooms_deleted', v_waiting_deleted,
    'finished_rooms_deleted', v_finished_deleted,
    'total_rooms_deleted', v_waiting_deleted + v_finished_deleted
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.run_room_cleaner(
  p_limit integer DEFAULT 100
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_batch_limit       integer := GREATEST(1, LEAST(COALESCE(p_limit, 100), 500));
  v_stale_players     integer := 0;
  v_timeout_results   jsonb := '[]'::jsonb;
  v_room_cleanup      jsonb := '{}'::jsonb;
BEGIN
  v_stale_players := public.mark_stale_game_presence(45);
  v_timeout_results := public.resolve_due_game_timeouts(v_batch_limit);
  v_room_cleanup := public.cleanup_stale_game_rooms(30, 30, 120, v_batch_limit);

  RETURN jsonb_build_object(
    'stale_players_marked', v_stale_players,
    'timeouts_resolved', jsonb_array_length(v_timeout_results),
    'room_cleanup', v_room_cleanup
  );
END;
$$;

REVOKE ALL ON FUNCTION public.cleanup_abandoned_game_rooms(integer, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_abandoned_game_rooms(integer, integer) TO service_role;

REVOKE ALL ON FUNCTION public.cleanup_stale_game_rooms(integer, integer, integer, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.cleanup_stale_game_rooms(integer, integer, integer, integer) TO service_role;

REVOKE ALL ON FUNCTION public.run_room_cleaner(integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.run_room_cleaner(integer) TO service_role;

-- ============================================================================
-- 4. AUTOMATIC PG_CRON SCHEDULE
-- ============================================================================

DO $$
BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_cron;
EXCEPTION
  WHEN insufficient_privilege OR undefined_file OR feature_not_supported THEN
    RAISE NOTICE 'pg_cron extension unavailable in this environment: %', SQLERRM;
END;
$$;

DO $$
BEGIN
  IF to_regnamespace('cron') IS NOT NULL AND to_regclass('cron.job') IS NOT NULL THEN
    PERFORM cron.unschedule(jobid)
    FROM cron.job
    WHERE jobname IN ('card_game_room_cleaner', 'card_game_operational_cleanup');

    PERFORM cron.schedule(
      'card_game_room_cleaner',
      '* * * * *',
      'SELECT public.run_room_cleaner(100);'
    );

    PERFORM cron.schedule(
      'card_game_operational_cleanup',
      '0 * * * *',
      'SELECT public.cleanup_backend_operational_data();'
    );
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'Skipping pg_cron schedule setup: %', SQLERRM;
END;
$$;
