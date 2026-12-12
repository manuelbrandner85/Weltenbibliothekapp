-- v152 2026-12-12: schema fixes for columns/tables the app already uses.
-- Idempotent: safe to run several times. No data is deleted.

-- 1. prediction_votes: v97 created the table with vote_probability NOT NULL
--    and without vote/updated_at; v125's CREATE TABLE IF NOT EXISTS was then
--    skipped. The event predictor upserts {vote, updated_at}, so every vote
--    failed ("Vote derzeit nicht moeglich") and the ranking stayed empty.
ALTER TABLE public.prediction_votes
  ADD COLUMN IF NOT EXISTS vote smallint NOT NULL DEFAULT 1;
ALTER TABLE public.prediction_votes
  ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'prediction_votes'
      AND column_name = 'vote_probability' AND is_nullable = 'NO'
  ) THEN
    ALTER TABLE public.prediction_votes ALTER COLUMN vote_probability DROP NOT NULL;
  END IF;
END $$;

-- 2. message_reactions: the live chats read and write `username`, which no
--    migration created, so reactions vanished after a reload.
ALTER TABLE public.message_reactions
  ADD COLUMN IF NOT EXISTS username text;

-- 3. mentor_live_sessions: used by MentorService, never created.
CREATE TABLE IF NOT EXISTS public.mentor_live_sessions (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       text NOT NULL,
  world         text NOT NULL,
  personality   text NOT NULL,
  started_at    timestamptz NOT NULL DEFAULT now(),
  ended_at      timestamptz,
  message_count integer NOT NULL DEFAULT 0,
  livekit_room  text
);
CREATE INDEX IF NOT EXISTS idx_mentor_live_sessions_user
  ON public.mentor_live_sessions (user_id, started_at DESC);
ALTER TABLE public.mentor_live_sessions ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS mentor_live_sessions_own ON public.mentor_live_sessions;
CREATE POLICY mentor_live_sessions_own ON public.mentor_live_sessions
  FOR ALL TO authenticated
  USING (user_id = auth.uid()::text)
  WITH CHECK (user_id = auth.uid()::text);
GRANT SELECT, INSERT, UPDATE ON public.mentor_live_sessions TO authenticated;

-- 4. username_change_requests: UNIQUE(profile_id, status) allowed only one
--    approved and one rejected request per person ever; from the second
--    decision on, the status update failed. Only one OPEN request is meant.
ALTER TABLE public.username_change_requests
  DROP CONSTRAINT IF EXISTS one_pending_per_user;
CREATE UNIQUE INDEX IF NOT EXISTS one_pending_per_user_idx
  ON public.username_change_requests (profile_id)
  WHERE status = 'pending';
