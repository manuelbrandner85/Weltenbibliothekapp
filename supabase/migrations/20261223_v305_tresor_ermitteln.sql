-- v305: own investigations of a file in the Tresor. A finished investigation
-- counts for the ranks like two read files. Same readers as the Tresor.
-- Runs again on every push, so everything here can be repeated.

CREATE TABLE IF NOT EXISTS public.tresor_investigations (
  user_id  uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  entry_id text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  correct  integer NOT NULL DEFAULT 0 CHECK (correct BETWEEN 0 AND 20),
  total    integer NOT NULL DEFAULT 0 CHECK (total BETWEEN 0 AND 20),
  verdict  text NOT NULL DEFAULT '' CHECK (verdict IN ('', 'belegt', 'umstritten', 'widerlegt', 'faelschung')),
  done_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, entry_id)
);

-- Only one's own rows can be read; writing goes through the function below.
ALTER TABLE public.tresor_investigations ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS tresor_own ON public.tresor_investigations;
REVOKE ALL ON public.tresor_investigations FROM anon, authenticated;
GRANT ALL ON public.tresor_investigations TO service_role;
GRANT SELECT ON public.tresor_investigations TO authenticated;
CREATE POLICY tresor_own ON public.tresor_investigations FOR SELECT TO authenticated
  USING (user_id = public.my_profile_id());

-- Records a finished investigation. The best result stays.
CREATE OR REPLACE FUNCTION public.tresor_investigate(p_entry text, p_correct integer,
  p_total integer, p_verdict text) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_me uuid := public.my_profile_id();
  v_total integer := LEAST(GREATEST(COALESCE(p_total, 0), 1), 20);
  v_correct integer := LEAST(GREATEST(COALESCE(p_correct, 0), 0), v_total);
  v_verdict text := CASE WHEN p_verdict IN ('belegt', 'umstritten', 'widerlegt', 'faelschung')
                         THEN p_verdict ELSE '' END;
BEGIN
  IF NOT public.tresor_allowed()
     OR NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = v_me)
     OR NOT EXISTS (SELECT 1 FROM public.tresor_entries e WHERE e.id = p_entry) THEN
    RETURN false;
  END IF;
  -- At least half right, or it does not count as solved.
  IF v_correct * 2 < v_total THEN
    RETURN false;
  END IF;
  INSERT INTO public.tresor_investigations AS t (user_id, entry_id, correct, total, verdict)
  VALUES (v_me, p_entry, v_correct, v_total, v_verdict)
  ON CONFLICT (user_id, entry_id) DO UPDATE
    SET correct = EXCLUDED.correct, total = EXCLUDED.total, verdict = EXCLUDED.verdict, done_at = now()
    WHERE EXCLUDED.correct::numeric / EXCLUDED.total > t.correct::numeric / GREATEST(t.total, 1);
  RETURN true;
END $$;
REVOKE ALL ON FUNCTION public.tresor_investigate(text, integer, integer, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_investigate(text, integer, integer, text) TO authenticated;

-- The progress also names the investigated files.
CREATE OR REPLACE FUNCTION public.tresor_progress() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT CASE WHEN public.tresor_allowed() THEN jsonb_build_object(
    'read', COALESCE((SELECT jsonb_agg(r.entry_id) FROM public.tresor_reads r
                      WHERE r.user_id = public.my_profile_id()), '[]'::jsonb),
    'solved', COALESCE((SELECT jsonb_agg(s.case_id) FROM public.tresor_solved s
                        WHERE s.user_id = public.my_profile_id()), '[]'::jsonb),
    'investigated', COALESCE((SELECT jsonb_agg(i.entry_id) FROM public.tresor_investigations i
                              WHERE i.user_id = public.my_profile_id()), '[]'::jsonb))
  ELSE '{"read": [], "solved": [], "investigated": []}'::jsonb END
$$;
REVOKE ALL ON FUNCTION public.tresor_progress() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_progress() TO authenticated;

-- The dossier of a person may carry a real photo with its credit and a longer
-- life story with its source. Empty until filled; the app shows a photo only
-- with a credit and from a trusted archive.
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS image_url text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS image_credit text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS bio text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS bio_source text NOT NULL DEFAULT '';
