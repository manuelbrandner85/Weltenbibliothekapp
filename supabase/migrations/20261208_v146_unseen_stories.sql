-- v146: eigene Erlebnisse im Bereich "Uebernatuerliches". Ohne Namen moeglich,
-- die Kennung des Mitglieds ist fuer andere nie lesbar.
CREATE TABLE IF NOT EXISTS public.unseen_stories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '',
  with_name boolean NOT NULL DEFAULT false,
  story text NOT NULL CHECK (char_length(story) BETWEEN 20 AND 3000),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS unseen_stories_new ON public.unseen_stories (created_at DESC);
CREATE INDEX IF NOT EXISTS unseen_stories_user ON public.unseen_stories (user_id);

ALTER TABLE public.unseen_stories ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.unseen_stories FROM anon, authenticated;
GRANT SELECT (id, name, story, created_at), INSERT (story, with_name), DELETE
  ON public.unseen_stories TO authenticated;
GRANT ALL ON public.unseen_stories TO service_role;

CREATE OR REPLACE FUNCTION public.stamp_unseen_story() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NEW; -- service role
  END IF;
  IF public.member_blocked(auth.uid(), false) THEN
    RAISE EXCEPTION 'member is restricted' USING ERRCODE = '42501';
  END IF;
  IF (SELECT count(*) FROM public.unseen_stories s
      WHERE s.user_id = auth.uid() AND s.created_at > now() - interval '1 day') >= 5 THEN
    RAISE EXCEPTION 'too many stories today' USING ERRCODE = '54000';
  END IF;
  NEW.name := CASE WHEN NEW.with_name
    THEN COALESCE((SELECT left(p.username, 60) FROM public.profiles p WHERE p.id = auth.uid()), '')
    ELSE '' END;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.stamp_unseen_story() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS unseen_stories_stamp ON public.unseen_stories;
CREATE TRIGGER unseen_stories_stamp BEFORE INSERT ON public.unseen_stories
  FOR EACH ROW EXECUTE FUNCTION public.stamp_unseen_story();

DROP POLICY IF EXISTS unseen_stories_read ON public.unseen_stories;
CREATE POLICY unseen_stories_read ON public.unseen_stories FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS unseen_stories_add ON public.unseen_stories;
CREATE POLICY unseen_stories_add ON public.unseen_stories FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
-- Own stories, for admins all. Nobody sees who wrote a story.
CREATE OR REPLACE FUNCTION public.removable_unseen_stories() RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT s.id FROM public.unseen_stories s WHERE s.user_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.profiles p
               WHERE p.id = auth.uid() AND p.role IN ('admin', 'root_admin'));
$$;
REVOKE ALL ON FUNCTION public.removable_unseen_stories() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.removable_unseen_stories() TO authenticated;

DROP POLICY IF EXISTS unseen_stories_remove ON public.unseen_stories;
CREATE POLICY unseen_stories_remove ON public.unseen_stories FOR DELETE TO authenticated
  USING (id IN (SELECT public.removable_unseen_stories()));
