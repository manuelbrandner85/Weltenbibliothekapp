-- Tresor, second part: everybody sees the door, the rest stays locked.
--
--  1. New columns of the entries: a real photo with its credit and the long
--     story in German. The texts come with a later migration.
--  2. Requests: a member asks for access, the root admin says yes or no.
--  3. What a person has read and solved, for the ranks of the Tresor.
-- Runs again on every push, so everything here can be repeated.

-- ── 1. Columns ────────────────────────────────────────────────────────────
ALTER TABLE public.tresor_entries ADD COLUMN IF NOT EXISTS image_url    text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_entries ADD COLUMN IF NOT EXISTS image_credit text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_entries ADD COLUMN IF NOT EXISTS story        text NOT NULL DEFAULT '';

-- Same places as for the pinboard (tresorBildErlaubt in the app), and no
-- picture without its credit.
ALTER TABLE public.tresor_entries DROP CONSTRAINT IF EXISTS tresor_entries_image_host;
ALTER TABLE public.tresor_entries ADD CONSTRAINT tresor_entries_image_host CHECK (
  image_url = '' OR (image_credit <> '' AND
  image_url ~ '^https://(upload\.wikimedia\.org|commons\.wikimedia\.org|weltenbibliothek-web\.pages\.dev|ia[0-9]+\.us\.archive\.org|archive\.org/(download|services/img)|adtviduaftdquvfjpojb\.supabase\.co/storage/v1/object/public)/[^[:space:]@]*$')
) NOT VALID;

-- ── 2. Requests ───────────────────────────────────────────────────────────
-- One row per person, so a second request can never pile up.
CREATE TABLE IF NOT EXISTS public.tresor_requests (
  user_id    uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  message    text NOT NULL DEFAULT '' CHECK (length(message) <= 300),
  status     text NOT NULL DEFAULT 'offen' CHECK (status IN ('offen', 'ja', 'nein')),
  created_at timestamptz NOT NULL DEFAULT now(),
  decided_at timestamptz
);

-- ── 3. Read and solved ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.tresor_reads (
  user_id  uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  entry_id text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  read_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, entry_id)
);
CREATE TABLE IF NOT EXISTS public.tresor_solved (
  user_id   uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  case_id   text NOT NULL REFERENCES public.tresor_cases(id) ON DELETE CASCADE,
  solved_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, case_id)
);

-- ── Who may read: only one's own rows, requests also the root admin ───────
-- Writing goes through the functions below.
DO $$
DECLARE t text; r record;
BEGIN
  FOREACH t IN ARRAY ARRAY['tresor_requests', 'tresor_reads', 'tresor_solved'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    FOR r IN SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = t LOOP
      EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, t);
    END LOOP;
    EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
    EXECUTE format('GRANT SELECT ON public.%I TO authenticated', t);
    EXECUTE format('CREATE POLICY tresor_own ON public.%I FOR SELECT TO authenticated '
                   'USING (user_id = public.my_profile_id())', t);
  END LOOP;
  CREATE POLICY tresor_root ON public.tresor_requests FOR SELECT TO authenticated
    USING (public.tresor_is_root());
END $$;

-- ── Functions ─────────────────────────────────────────────────────────────
-- A notice that cannot be sent never stops what caused it.
CREATE OR REPLACE FUNCTION public.tresor_tell(p_user uuid, p_type text, p_title text, p_body text)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  PERFORM public.fn_insert_notification_both(p_user, p_type, p_title, p_body,
    jsonb_build_object('type', p_type));
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'tresor notice not sent: %', SQLSTATE;
END $$;
REVOKE ALL ON FUNCTION public.tresor_tell(uuid, text, text, text) FROM PUBLIC, anon, authenticated;

-- Where the request of the caller stands: '' (may ask), 'offen' or 'nein'.
-- After a no the person may ask again two weeks later.
CREATE OR REPLACE FUNCTION public.tresor_request_state() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE((
    SELECT CASE WHEN q.status = 'offen' THEN 'offen'
                WHEN q.status = 'nein' AND q.decided_at > now() - interval '14 days' THEN 'nein'
                ELSE '' END
    FROM public.tresor_requests q WHERE q.user_id = public.my_profile_id()), '')
$$;
REVOKE ALL ON FUNCTION public.tresor_request_state() FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.tresor_status() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object('allowed', public.tresor_allowed(), 'root', public.tresor_is_root(),
                            'me', CASE WHEN public.tresor_allowed() THEN public.my_profile_id() END,
                            'request', public.tresor_request_state())
$$;
REVOKE ALL ON FUNCTION public.tresor_status() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_status() TO authenticated;

CREATE OR REPLACE FUNCTION public.tresor_request(p_message text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_me uuid := public.my_profile_id();
  v_name text;
  v_text text := left(btrim(COALESCE(p_message, '')), 300);
  v_new uuid;
  r record;
BEGIN
  SELECT COALESCE(NULLIF(btrim(p.display_name), ''), p.username, '') INTO v_name
  FROM public.profiles p WHERE p.id = v_me;
  IF v_me IS NULL OR v_name IS NULL THEN
    RETURN jsonb_build_object('error', 'Bitte melde dich zuerst an.');
  END IF;
  IF public.tresor_allowed() THEN
    RETURN jsonb_build_object('error', 'Der Tresor ist für dich schon offen.');
  END IF;
  IF public.tresor_request_state() = 'nein' THEN
    RETURN jsonb_build_object('error', 'Deine Anfrage wurde abgelehnt. Nach zwei Wochen kannst du noch einmal fragen.');
  END IF;
  -- Two taps at the same time: only the first one gets a row back.
  INSERT INTO public.tresor_requests AS q (user_id, message) VALUES (v_me, v_text)
  ON CONFLICT (user_id) DO UPDATE
    SET message = EXCLUDED.message, status = 'offen', created_at = now(), decided_at = NULL
    WHERE q.status <> 'offen'
  RETURNING q.user_id INTO v_new;
  IF v_new IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'request', 'offen', 'again', true);
  END IF;
  FOR r IN SELECT p.id FROM public.profiles p WHERE p.role = 'root_admin' LOOP
    PERFORM public.tresor_tell(r.id, 'tresor_anfrage', 'Anfrage für den Tresor',
      v_name || ' möchte den Tresor öffnen.' || CASE WHEN v_text = '' THEN '' ELSE ' „' || v_text || '“' END);
  END LOOP;
  RETURN jsonb_build_object('ok', true, 'request', 'offen');
END $$;
REVOKE ALL ON FUNCTION public.tresor_request(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_request(text) TO authenticated;

CREATE OR REPLACE FUNCTION public.tresor_request_list()
RETURNS TABLE (user_id uuid, username text, display_name text, message text, created_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT q.user_id, p.username, p.display_name, q.message, q.created_at
  FROM public.tresor_requests q JOIN public.profiles p ON p.id = q.user_id
  WHERE public.tresor_is_root() AND q.status = 'offen'
  ORDER BY q.created_at
$$;
REVOKE ALL ON FUNCTION public.tresor_request_list() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_request_list() TO authenticated;

-- An unlock, however it was given, answers an open request.
CREATE OR REPLACE FUNCTION public.tresor_answer_request() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  UPDATE public.tresor_requests SET status = 'ja', decided_at = now()
  WHERE user_id = NEW.user_id AND status = 'offen';
  IF FOUND THEN
    PERFORM public.tresor_tell(NEW.user_id, 'tresor_antwort', 'Der Tresor ist offen',
      'Deine Anfrage wurde angenommen. Du kannst den Tresor jetzt betreten.');
  END IF;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.tresor_answer_request() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS tresor_access_answers ON public.tresor_access;
CREATE TRIGGER tresor_access_answers AFTER INSERT ON public.tresor_access
  FOR EACH ROW EXECUTE FUNCTION public.tresor_answer_request();

CREATE OR REPLACE FUNCTION public.tresor_decide(p_user uuid, p_yes boolean) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NOT public.tresor_is_root() THEN
    RETURN jsonb_build_object('error', 'Nur der Hauptadmin entscheidet über den Tresor.');
  END IF;
  PERFORM 1 FROM public.tresor_requests q
  WHERE q.user_id = p_user AND q.status = 'offen' FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', 'Diese Anfrage ist schon beantwortet.');
  END IF;
  IF p_yes IS TRUE THEN
    RETURN public.tresor_grant_user(p_user);
  END IF;
  UPDATE public.tresor_requests SET status = 'nein', decided_at = now() WHERE user_id = p_user;
  PERFORM public.tresor_tell(p_user, 'tresor_antwort', 'Der Tresor bleibt zu',
    'Deine Anfrage wurde diesmal nicht angenommen.');
  RETURN jsonb_build_object('ok', true);
END $$;
REVOKE ALL ON FUNCTION public.tresor_decide(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_decide(uuid, boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.tresor_mark(p_kind text, p_id text) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_me uuid := public.my_profile_id();
BEGIN
  IF NOT public.tresor_allowed()
     OR NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = v_me) THEN
    RETURN false;
  END IF;
  IF p_kind = 'akte' AND EXISTS (SELECT 1 FROM public.tresor_entries e WHERE e.id = p_id) THEN
    INSERT INTO public.tresor_reads (user_id, entry_id) VALUES (v_me, p_id) ON CONFLICT DO NOTHING;
    RETURN true;
  ELSIF p_kind = 'fall' AND EXISTS (SELECT 1 FROM public.tresor_cases c WHERE c.id = p_id) THEN
    INSERT INTO public.tresor_solved (user_id, case_id) VALUES (v_me, p_id) ON CONFLICT DO NOTHING;
    RETURN true;
  END IF;
  RETURN false;
END $$;
REVOKE ALL ON FUNCTION public.tresor_mark(text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_mark(text, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.tresor_progress() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT CASE WHEN public.tresor_allowed() THEN jsonb_build_object(
    'read', COALESCE((SELECT jsonb_agg(r.entry_id) FROM public.tresor_reads r
                      WHERE r.user_id = public.my_profile_id()), '[]'::jsonb),
    'solved', COALESCE((SELECT jsonb_agg(s.case_id) FROM public.tresor_solved s
                        WHERE s.user_id = public.my_profile_id()), '[]'::jsonb))
  ELSE '{"read": [], "solved": []}'::jsonb END
$$;
REVOKE ALL ON FUNCTION public.tresor_progress() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_progress() TO authenticated;
