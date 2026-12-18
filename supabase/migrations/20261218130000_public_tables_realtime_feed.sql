-- Real-time feed for Open Public Tables so devices on OnlineHomeScreen
-- receive instant updates when public/matchmaking rooms are created, joined,
-- left, started, or cleaned up—without relaxing RLS on public.rooms.

-- ============================================================================
-- 1. PUBLIC TABLES FEED TABLE (NO ROOM SECRETS OR PII)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.public_tables_feed (
  id smallint PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  revision bigint NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.public_tables_feed (id, revision)
VALUES (1, 0)
ON CONFLICT (id) DO NOTHING;

ALTER TABLE public.public_tables_feed ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.public_tables_feed FROM PUBLIC, anon;
GRANT SELECT ON TABLE public.public_tables_feed TO authenticated;
GRANT ALL ON TABLE public.public_tables_feed TO service_role;

DROP POLICY IF EXISTS "authenticated can read public tables feed" ON public.public_tables_feed;
CREATE POLICY "authenticated can read public tables feed"
  ON public.public_tables_feed
  FOR SELECT
  TO authenticated
  USING (true);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'public_tables_feed'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.public_tables_feed;
  END IF;
END;
$$;

-- ============================================================================
-- 2. TRIGGER FUNCTIONS TO BUMP FEED ON PUBLIC WAITING ROOM CHANGES
-- ============================================================================

CREATE OR REPLACE FUNCTION public.bump_public_tables_feed()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  INSERT INTO public.public_tables_feed (id, revision, updated_at)
  VALUES (1, 1, now())
  ON CONFLICT (id) DO UPDATE
  SET
    revision = public.public_tables_feed.revision + 1,
    updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.on_public_room_changed()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_was_public_waiting boolean := false;
  v_is_public_waiting  boolean := false;
BEGIN
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    v_was_public_waiting :=
      OLD.visibility IN ('public', 'matchmaking')
      AND OLD.game_status = 'waiting';
  END IF;

  IF TG_OP IN ('INSERT', 'UPDATE') THEN
    v_is_public_waiting :=
      NEW.visibility IN ('public', 'matchmaking')
      AND NEW.game_status = 'waiting';
  END IF;

  IF NOT (v_was_public_waiting OR v_is_public_waiting) THEN
    RETURN NULL;
  END IF;

  IF TG_OP = 'UPDATE'
     AND OLD.game_status IS NOT DISTINCT FROM NEW.game_status
     AND OLD.visibility IS NOT DISTINCT FROM NEW.visibility
     AND OLD.max_players IS NOT DISTINCT FROM NEW.max_players
     AND OLD.table_name IS NOT DISTINCT FROM NEW.table_name
     AND OLD.revision IS NOT DISTINCT FROM NEW.revision THEN
    RETURN NULL;
  END IF;

  PERFORM public.bump_public_tables_feed();
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION public.on_public_room_player_changed()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room_id text;
BEGIN
  IF TG_OP = 'UPDATE' AND OLD.is_connected IS NOT DISTINCT FROM NEW.is_connected THEN
    RETURN NULL;
  END IF;

  v_room_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.room_id ELSE NEW.room_id END;

  IF EXISTS (
    SELECT 1
    FROM public.rooms r
    WHERE r.id = v_room_id
      AND r.game_status = 'waiting'
      AND r.visibility IN ('public', 'matchmaking')
  ) THEN
    PERFORM public.bump_public_tables_feed();
  END IF;

  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION public.bump_public_tables_feed() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.bump_public_tables_feed() TO service_role;

REVOKE ALL ON FUNCTION public.on_public_room_changed() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.on_public_room_changed() TO service_role;

REVOKE ALL ON FUNCTION public.on_public_room_player_changed() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.on_public_room_player_changed() TO service_role;

DROP TRIGGER IF EXISTS trg_rooms_public_tables_feed ON public.rooms;
CREATE TRIGGER trg_rooms_public_tables_feed
  AFTER INSERT OR UPDATE OR DELETE ON public.rooms
  FOR EACH ROW
  EXECUTE FUNCTION public.on_public_room_changed();

DROP TRIGGER IF EXISTS trg_players_public_tables_feed ON public.players;
CREATE TRIGGER trg_players_public_tables_feed
  AFTER INSERT OR UPDATE OF is_connected OR DELETE ON public.players
  FOR EACH ROW
  EXECUTE FUNCTION public.on_public_room_player_changed();
