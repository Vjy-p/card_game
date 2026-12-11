-- Forward migration addressing Supabase Database Linter performance findings:
-- 1. 0003_auth_rls_initplan: wrap auth.uid() in (select auth.uid()) across RLS policies
-- 2. 0001_unindexed_foreign_keys: add covering B-tree indexes for all 8 unindexed FKs
-- 3. 0005_unused_index: drop duplicate/unused non-FK indexes and align rooms_public_waiting_idx
--    with list_public_tables; retain FK-covering and cron/query partial indexes.

-- ============================================================================
-- 1. AUTH RLS INITPLAN OPTIMIZATION (0003)
-- ============================================================================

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
      AND user_id = (select auth.uid())
  );
$$;

DROP POLICY IF EXISTS "members can read game events" ON public.game_events;
CREATE POLICY "members can read game events"
  ON public.game_events
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.players p
      WHERE p.room_id = game_events.room_id
        AND p.user_id = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "host_or_member_can_read_rooms" ON public.rooms;
CREATE POLICY "host_or_member_can_read_rooms"
  ON public.rooms
  FOR SELECT
  TO authenticated
  USING (
    host_user_id = (select auth.uid())
    OR private.is_room_member(id)
  );

DROP POLICY IF EXISTS "Users can read own profile" ON public.profiles;
CREATE POLICY "Users can read own profile"
  ON public.profiles
  FOR SELECT
  TO authenticated
  USING (id = (select auth.uid()));

DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile"
  ON public.profiles
  FOR UPDATE
  TO authenticated
  USING (id = (select auth.uid()))
  WITH CHECK (id = (select auth.uid()));

DROP POLICY IF EXISTS "Users can view own payments" ON public.payments;
CREATE POLICY "Users can view own payments"
  ON public.payments
  FOR SELECT
  TO authenticated
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can view own payment attempts" ON public.payment_attempts;
CREATE POLICY "Users can view own payment attempts"
  ON public.payment_attempts
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.payments p
      WHERE p.id = payment_attempts.payment_id
        AND p.user_id = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Users can view own refunds" ON public.payment_refunds;
CREATE POLICY "Users can view own refunds"
  ON public.payment_refunds
  FOR SELECT
  TO authenticated
  USING ((select auth.uid()) = user_id);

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
            WHERE p.user_id = (select auth.uid())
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
              AND p.user_id = (select auth.uid())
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

-- ============================================================================
-- 2. COVERING INDEXES FOR UNINDEXED FOREIGN KEYS (0001)
-- ============================================================================

CREATE INDEX IF NOT EXISTS backend_audit_log_actor_user_id_idx
  ON public.backend_audit_log USING btree (actor_user_id);

CREATE INDEX IF NOT EXISTS backend_audit_log_room_id_idx
  ON public.backend_audit_log USING btree (room_id);

CREATE INDEX IF NOT EXISTS game_command_receipts_user_id_idx
  ON public.game_command_receipts USING btree (user_id);

CREATE INDEX IF NOT EXISTS room_secrets_joker_card_id_idx
  ON public.room_secrets USING btree (joker_card_id);

CREATE INDEX IF NOT EXISTS rooms_current_player_id_idx
  ON public.rooms USING btree (current_player_id);

CREATE INDEX IF NOT EXISTS rooms_host_user_id_idx
  ON public.rooms USING btree (host_user_id);

CREATE INDEX IF NOT EXISTS rooms_joker_card_id_idx
  ON public.rooms USING btree (joker_card_id);

CREATE INDEX IF NOT EXISTS rooms_open_card_id_idx
  ON public.rooms USING btree (open_card_id);

-- ============================================================================
-- 3. DROP DUPLICATE / UNUSED NON-FK INDEXES & ALIGN PUBLIC TABLE INDEX (0005)
-- ============================================================================

-- Duplicate of profiles_email_key unique constraint index
DROP INDEX IF EXISTS public.idx_profiles_email;

-- Unused non-FK indexes with no matching query predicates
DROP INDEX IF EXISTS public.idx_profiles_display_name;
DROP INDEX IF EXISTS public.payments_status_idx;
DROP INDEX IF EXISTS public.payments_created_at_idx;
DROP INDEX IF EXISTS public.payment_refunds_status_idx;

-- Align partial index predicate with list_public_tables()
DROP INDEX IF EXISTS public.rooms_public_waiting_idx;
CREATE INDEX rooms_public_waiting_idx
  ON public.rooms USING btree (created_at)
  WHERE (game_status = 'waiting' AND visibility IN ('public', 'matchmaking'));
