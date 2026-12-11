-- Restore online profile statistics updates when any online game finishes.
-- In 20261204144000_audit_fixes.sql, declare_and_end_game stopped calling
-- update_profile_statistics(p_room_id), and finish_game() (also used by
-- leave_game and resolve_turn_timeout) did not invoke it either.

CREATE OR REPLACE FUNCTION public.update_profile_statistics(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_rec RECORD;
BEGIN
  FOR v_rec IN
    SELECT
      p.user_id,
      GREATEST(0, COALESCE(p.score, 0)) AS score,
      p.final_rank
    FROM public.players p
    WHERE p.room_id = p_room_id
      AND p.final_rank IS NOT NULL
    ORDER BY p.user_id
  LOOP
    UPDATE public.profiles
    SET
      games_played = games_played + 1,
      games_won = games_won + CASE WHEN v_rec.final_rank = 1 THEN 1 ELSE 0 END,
      total_score = total_score + v_rec.score,
      total_points = total_points + CASE
        WHEN v_rec.final_rank = 1 THEN 50
        WHEN v_rec.final_rank = 2 THEN 30
        WHEN v_rec.final_rank = 3 THEN 20
        ELSE 10
      END,
      first_place = first_place + CASE WHEN v_rec.final_rank = 1 THEN 1 ELSE 0 END,
      second_place = second_place + CASE WHEN v_rec.final_rank = 2 THEN 1 ELSE 0 END,
      third_place = third_place + CASE WHEN v_rec.final_rank = 3 THEN 1 ELSE 0 END,
      current_win_streak = CASE
        WHEN v_rec.final_rank = 1 THEN current_win_streak + 1
        ELSE 0
      END,
      longest_win_streak = GREATEST(
        longest_win_streak,
        CASE
          WHEN v_rec.final_rank = 1 THEN current_win_streak + 1
          ELSE current_win_streak
        END
      ),
      updated_at = now()
    WHERE id = v_rec.user_id;
  END LOOP;
END;
$$;

REVOKE ALL ON FUNCTION public.update_profile_statistics(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_profile_statistics(text) TO service_role;

CREATE OR REPLACE FUNCTION public.finish_game(p_room_id text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_room public.rooms%ROWTYPE;
  v_secret public.room_secrets%ROWTYPE;
BEGIN
  SELECT * INTO v_room
  FROM public.rooms
  WHERE id = p_room_id
  FOR UPDATE;

  -- Guard against double-counting if finish_game is invoked after the room already finished.
  IF NOT FOUND OR v_room.game_status NOT IN ('playing', 'round_ended') THEN
    RETURN;
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.players
    WHERE room_id = p_room_id AND final_rank IS NULL
  ) THEN
    PERFORM public.calculate_rankings(p_room_id, NULL);
  END IF;

  PERFORM public.update_profile_statistics(p_room_id);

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
GRANT EXECUTE ON FUNCTION public.finish_game(text) TO service_role;
