-- v144: ein Chatraum je Welt, gemeinsame Live-Termine, gemeinsame Antworten
-- (Abstimmungen, Teilnahme, "Ich komme"). Nur angemeldete Mitglieder lesen,
-- jeder schreibt nur eigene Zeilen.
INSERT INTO public.chat_rooms (id, name, world, is_active) VALUES
  ('materie-allgemein',  'Materie',  'materie',  true),
  ('energie-allgemein',  'Energie',  'energie',  true),
  ('ursprung-allgemein', 'Ursprung', 'ursprung', true),
  ('vorhang-allgemein',  'Vorhang',  'vorhang',  true)
ON CONFLICT (id) DO UPDATE SET is_active = true;

CREATE TABLE IF NOT EXISTS public.live_schedules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  world text NOT NULL CHECK (world IN ('materie','energie','ursprung','vorhang')),
  topic text NOT NULL CHECK (char_length(topic) BETWEEN 1 AND 120),
  starts_at timestamptz NOT NULL,
  created_by uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '',
  reminded boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS live_schedules_next ON public.live_schedules (world, starts_at);

CREATE TABLE IF NOT EXISTS public.shared_answers (
  topic text NOT NULL CHECK (char_length(topic) BETWEEN 1 AND 120),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '',
  answer text NOT NULL CHECK (char_length(answer) BETWEEN 1 AND 500),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (topic, user_id)
);

ALTER TABLE public.live_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shared_answers ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.live_schedules, public.shared_answers FROM anon, authenticated;
GRANT SELECT, DELETE ON public.live_schedules TO authenticated;
GRANT INSERT (world, topic, starts_at) ON public.live_schedules TO authenticated;
GRANT SELECT, DELETE ON public.shared_answers TO authenticated;
-- topic is writable so that an upsert on (topic, user_id) is allowed.
GRANT INSERT (topic, answer), UPDATE (topic, answer) ON public.shared_answers TO authenticated;
GRANT ALL ON public.live_schedules, public.shared_answers TO service_role;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS shadow_banned boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS muted_until timestamptz;

-- True when a member may not write here at the moment.
CREATE OR REPLACE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH me AS (
    SELECT member::text AS key, NULL::text AS username, false AS banned
    UNION ALL
    SELECT COALESCE(p.legacy_user_id, member::text), p.username,
      COALESCE(p.is_banned, false) OR COALESCE(p.shadow_banned, false) OR COALESCE(p.muted_until > now(), false)
    FROM public.profiles p WHERE p.id = member
  )
  SELECT EXISTS (SELECT 1 FROM me WHERE banned)
    OR EXISTS (
      SELECT 1 FROM public.admin_bans b JOIN me ON b.user_id = me.key OR b.username = me.username
      WHERE b.is_permanent OR b.expires_at IS NULL OR b.expires_at > now())
    OR EXISTS (
      SELECT 1 FROM public.user_restrictions r JOIN me ON r.user_id = me.key OR r.username = me.username
      WHERE (r.scope IN ('all', 'chat', 'shadow_mute') OR (live AND r.scope = 'livestream'))
        AND (r.is_permanent OR r.expires_at IS NULL OR r.expires_at > now()));
$$;
REVOKE ALL ON FUNCTION public.member_blocked(uuid, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.member_blocked(uuid, boolean) TO service_role;

-- The name comes from the profile, and blocked members cannot write.
CREATE OR REPLACE FUNCTION public.stamp_member_row() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NEW; -- service role
  END IF;
  IF public.member_blocked(auth.uid(), TG_TABLE_NAME = 'live_schedules') THEN
    RAISE EXCEPTION 'member is restricted' USING ERRCODE = '42501';
  END IF;
  NEW.name := COALESCE((SELECT left(p.username, 60) FROM public.profiles p WHERE p.id = auth.uid()), '');
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.stamp_member_row() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS live_schedules_stamp ON public.live_schedules;
CREATE TRIGGER live_schedules_stamp BEFORE INSERT ON public.live_schedules
  FOR EACH ROW EXECUTE FUNCTION public.stamp_member_row();
DROP TRIGGER IF EXISTS shared_answers_stamp ON public.shared_answers;
CREATE TRIGGER shared_answers_stamp BEFORE INSERT OR UPDATE ON public.shared_answers
  FOR EACH ROW EXECUTE FUNCTION public.stamp_member_row();

DROP POLICY IF EXISTS live_schedules_read ON public.live_schedules;
CREATE POLICY live_schedules_read ON public.live_schedules FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS live_schedules_add ON public.live_schedules;
CREATE POLICY live_schedules_add ON public.live_schedules FOR INSERT TO authenticated
  WITH CHECK (created_by = (SELECT auth.uid()));
DROP POLICY IF EXISTS live_schedules_remove ON public.live_schedules;
CREATE POLICY live_schedules_remove ON public.live_schedules FOR DELETE TO authenticated
  USING (created_by = (SELECT auth.uid()));

DROP POLICY IF EXISTS shared_answers_read ON public.shared_answers;
CREATE POLICY shared_answers_read ON public.shared_answers FOR SELECT TO authenticated USING (true);
DROP POLICY IF EXISTS shared_answers_add ON public.shared_answers;
CREATE POLICY shared_answers_add ON public.shared_answers FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS shared_answers_change ON public.shared_answers;
CREATE POLICY shared_answers_change ON public.shared_answers FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS shared_answers_remove ON public.shared_answers;
CREATE POLICY shared_answers_remove ON public.shared_answers FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

-- Deletes must carry the topic so that filtered listeners see them.
ALTER TABLE public.shared_answers REPLICA IDENTITY FULL;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['live_schedules', 'shared_answers'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                   WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = t) THEN
      EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', t);
    END IF;
  END LOOP;
END $$;
