-- v301: Tresor. The investigation notebook: passages a person marks in a
-- file, with colour and note. Every person sees and changes only own rows,
-- and only while the Tresor is open for them. Idempotent, runs on every push.

CREATE TABLE IF NOT EXISTS public.tresor_marks (
  id          uuid PRIMARY KEY,
  user_id     uuid NOT NULL DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE CASCADE,
  entry_id    text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  entry_title text NOT NULL DEFAULT '' CHECK (length(entry_title) <= 300),
  place       text NOT NULL CHECK (length(place) BETWEEN 1 AND 200),
  place_title text NOT NULL DEFAULT '' CHECK (length(place_title) <= 300),
  start_pos   integer NOT NULL CHECK (start_pos >= 0),
  end_pos     integer NOT NULL CHECK (end_pos > start_pos AND end_pos - start_pos <= 5000),
  quote       text NOT NULL CHECK (length(btrim(quote)) BETWEEN 1 AND 5000),
  color       text NOT NULL DEFAULT 'gelb' CHECK (color IN ('gelb', 'gruen', 'rosa', 'blau')),
  note        text NOT NULL DEFAULT '' CHECK (length(note) <= 4000),
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS tresor_marks_user_idx ON public.tresor_marks (user_id, entry_id);

ALTER TABLE public.tresor_marks ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT policyname FROM pg_policies
           WHERE schemaname = 'public' AND tablename = 'tresor_marks' LOOP
    EXECUTE format('DROP POLICY %I ON public.tresor_marks', r.policyname);
  END LOOP;
END $$;

REVOKE ALL ON public.tresor_marks FROM anon;
REVOKE ALL ON public.tresor_marks FROM PUBLIC;
GRANT ALL ON public.tresor_marks TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.tresor_marks TO authenticated;

CREATE POLICY tresor_marks_own ON public.tresor_marks FOR ALL TO authenticated
  USING (public.tresor_allowed() AND user_id = public.my_profile_id())
  WITH CHECK (public.tresor_allowed() AND user_id = public.my_profile_id());

-- The owner is always the person writing and never changes; the time of the
-- last change is set by the database.
CREATE OR REPLACE FUNCTION public.tresor_marks_stamp() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    NEW.user_id := public.my_profile_id();
    NEW.created_at := now();
  ELSE
    NEW.user_id := OLD.user_id;
    NEW.created_at := OLD.created_at;
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.tresor_marks_stamp() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS tresor_marks_stamp ON public.tresor_marks;
CREATE TRIGGER tresor_marks_stamp BEFORE INSERT OR UPDATE ON public.tresor_marks
  FOR EACH ROW EXECUTE FUNCTION public.tresor_marks_stamp();
