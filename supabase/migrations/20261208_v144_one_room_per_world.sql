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
  created_name text NOT NULL DEFAULT '' CHECK (char_length(created_name) <= 60),
  reminded boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS live_schedules_next ON public.live_schedules (world, starts_at);

CREATE TABLE IF NOT EXISTS public.shared_answers (
  topic text NOT NULL CHECK (char_length(topic) BETWEEN 1 AND 120),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '' CHECK (char_length(name) <= 60),
  answer text NOT NULL CHECK (char_length(answer) BETWEEN 1 AND 500),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (topic, user_id)
);

ALTER TABLE public.live_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shared_answers ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.live_schedules, public.shared_answers FROM anon, authenticated;
GRANT SELECT, DELETE ON public.live_schedules TO authenticated;
GRANT INSERT (world, topic, starts_at, created_name) ON public.live_schedules TO authenticated;
GRANT SELECT, DELETE ON public.shared_answers TO authenticated;
-- topic is writable so that an upsert on (topic, user_id) is allowed.
GRANT INSERT (topic, name, answer), UPDATE (topic, name, answer) ON public.shared_answers TO authenticated;
GRANT ALL ON public.live_schedules, public.shared_answers TO service_role;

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
