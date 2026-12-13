-- v175: subtitles of a live talk that the room leader chose to share.
-- Members find them in the app search. Only signed-in members read, everyone
-- writes and deletes only own rows. Nothing is stored unless shared.
CREATE TABLE IF NOT EXISTS public.live_transcripts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  world text NOT NULL CHECK (world IN ('materie','energie','ursprung','vorhang')),
  title text NOT NULL CHECK (char_length(title) BETWEEN 1 AND 120),
  body text NOT NULL CHECK (char_length(body) BETWEEN 1 AND 60000),
  created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS live_transcripts_new ON public.live_transcripts (created_at DESC);

ALTER TABLE public.live_transcripts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.live_transcripts FROM anon, authenticated;
GRANT SELECT, DELETE ON public.live_transcripts TO authenticated;
GRANT INSERT (world, title, body) ON public.live_transcripts TO authenticated;
GRANT ALL ON public.live_transcripts TO service_role;

-- Name from the profile; restricted members cannot share (v144).
DROP TRIGGER IF EXISTS live_transcripts_stamp ON public.live_transcripts;
CREATE TRIGGER live_transcripts_stamp BEFORE INSERT ON public.live_transcripts
  FOR EACH ROW EXECUTE FUNCTION public.stamp_member_row();

DROP POLICY IF EXISTS live_transcripts_read ON public.live_transcripts;
CREATE POLICY live_transcripts_read ON public.live_transcripts FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS live_transcripts_add ON public.live_transcripts;
CREATE POLICY live_transcripts_add ON public.live_transcripts FOR INSERT TO authenticated
  WITH CHECK (created_by = (SELECT auth.uid()));
DROP POLICY IF EXISTS live_transcripts_remove ON public.live_transcripts;
CREATE POLICY live_transcripts_remove ON public.live_transcripts FOR DELETE TO authenticated
  USING (created_by = (SELECT auth.uid()));
