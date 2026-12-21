-- v281: Lichtkreis. Members light a candle for somebody, others light along.
-- A light lives seven days. Who lit it is never readable for others, only the
-- name if the person wants it. Idempotent, runs again on every push.

-- ── 1. Tables ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.lichtkreis_lichter (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  -- First name or occasion.
  fuer text NOT NULL CHECK (char_length(btrim(fuer)) BETWEEN 2 AND 40),
  gruss text NOT NULL DEFAULT '' CHECK (char_length(gruss) <= 280),
  -- Country or large region only (ISO 3166), never coordinates.
  ort text NOT NULL CHECK (ort ~ '^[A-Z]{2}(-[A-Z0-9]{1,3})?$'),
  mit_name boolean NOT NULL DEFAULT false,
  name text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT now() + interval '7 days'
);
CREATE INDEX IF NOT EXISTS lichtkreis_lichter_ende ON public.lichtkreis_lichter (expires_at);
CREATE INDEX IF NOT EXISTS lichtkreis_lichter_person ON public.lichtkreis_lichter (user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS public.lichtkreis_mit (
  licht_id uuid NOT NULL REFERENCES public.lichtkreis_lichter(id) ON DELETE CASCADE,
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (licht_id, user_id)
);
CREATE INDEX IF NOT EXISTS lichtkreis_mit_person ON public.lichtkreis_mit (user_id, created_at DESC);

ALTER TABLE public.lichtkreis_lichter ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lichtkreis_mit ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.lichtkreis_lichter, public.lichtkreis_mit FROM anon, authenticated;
GRANT SELECT (id, fuer, gruss, ort, name, created_at, expires_at),
  INSERT (fuer, gruss, ort, mit_name), DELETE
  ON public.lichtkreis_lichter TO authenticated;
GRANT SELECT (licht_id, created_at), INSERT (licht_id), DELETE
  ON public.lichtkreis_mit TO authenticated;
GRANT ALL ON public.lichtkreis_lichter, public.lichtkreis_mit TO service_role;

-- ── 2. Who may see and remove what ────────────────────────────────────────
-- True for lights of a person I have blocked. It only answers what I decided
-- myself; the blocked person sees and notices nothing.
CREATE OR REPLACE FUNCTION public.lichtkreis_verborgen(p_licht uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.lichtkreis_lichter l
    WHERE l.id = p_licht AND public.has_blocked(auth.uid(), l.user_id))
$$;
REVOKE ALL ON FUNCTION public.lichtkreis_verborgen(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lichtkreis_verborgen(uuid) TO authenticated;

-- Own lights, also after a new sign-in of the same profile; for the team also
-- those of people below its own rank.
CREATE OR REPLACE FUNCTION public.lichtkreis_entfernbar(p_licht uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.lichtkreis_lichter l
    WHERE l.id = p_licht AND (l.user_id = auth.uid()
      OR public.person_profile(l.user_id) = public.my_profile_id()
      OR public.chat_may_moderate(l.user_id::text)))
$$;
REVOKE ALL ON FUNCTION public.lichtkreis_entfernbar(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lichtkreis_entfernbar(uuid) TO authenticated;

DROP POLICY IF EXISTS lichtkreis_lichter_lesen ON public.lichtkreis_lichter;
CREATE POLICY lichtkreis_lichter_lesen ON public.lichtkreis_lichter FOR SELECT TO authenticated
  USING (expires_at > now() AND NOT public.lichtkreis_verborgen(id));
DROP POLICY IF EXISTS lichtkreis_lichter_neu ON public.lichtkreis_lichter;
CREATE POLICY lichtkreis_lichter_neu ON public.lichtkreis_lichter FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS lichtkreis_lichter_weg ON public.lichtkreis_lichter;
CREATE POLICY lichtkreis_lichter_weg ON public.lichtkreis_lichter FOR DELETE TO authenticated
  USING (public.lichtkreis_entfernbar(id));

-- Nobody can read who lit along, only the own rows.
DROP POLICY IF EXISTS lichtkreis_mit_eigene ON public.lichtkreis_mit;
CREATE POLICY lichtkreis_mit_eigene ON public.lichtkreis_mit FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS lichtkreis_mit_neu ON public.lichtkreis_mit;
CREATE POLICY lichtkreis_mit_neu ON public.lichtkreis_mit FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS lichtkreis_mit_weg ON public.lichtkreis_mit;
CREATE POLICY lichtkreis_mit_weg ON public.lichtkreis_mit FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

-- ── 3. Rules for new lights ───────────────────────────────────────────────
-- An account here is a profile with a name of its own; the app signs guests
-- in without one ('user_...').
CREATE OR REPLACE FUNCTION public.lichtkreis_konto() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT left(btrim(p.username), 60) FROM public.profiles p
  WHERE p.id = public.my_profile_id()
    AND btrim(COALESCE(p.username, '')) <> '' AND p.username NOT LIKE 'user\_%'
$$;
REVOKE ALL ON FUNCTION public.lichtkreis_konto() FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.lichtkreis_stempel() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_name text; me uuid := auth.uid();
BEGIN
  IF me IS NULL THEN RETURN NEW; END IF; -- service role
  v_name := public.lichtkreis_konto();
  IF v_name IS NULL THEN
    RAISE EXCEPTION 'account needed' USING ERRCODE = '28000';
  END IF;
  IF public.member_blocked(me, false) THEN
    RAISE EXCEPTION 'member is restricted' USING ERRCODE = '42501';
  END IF;
  -- One after the other, so that two quick taps cannot pass the limit.
  PERFORM pg_advisory_xact_lock(hashtext('lichtkreis:' || public.my_profile_id()::text));
  IF TG_TABLE_NAME = 'lichtkreis_mit' THEN
    IF NOT EXISTS (SELECT 1 FROM public.lichtkreis_lichter l
        WHERE l.id = NEW.licht_id AND l.expires_at > now()) THEN
      RAISE EXCEPTION 'light is gone' USING ERRCODE = 'P0002';
    END IF;
    IF (SELECT count(*) FROM public.lichtkreis_mit m
        WHERE m.user_id = me AND m.created_at > now() - interval '1 day') >= 200 THEN
      RAISE EXCEPTION 'too many today' USING ERRCODE = '54000';
    END IF;
    RETURN NEW;
  END IF;
  IF (SELECT count(*) FROM public.lichtkreis_lichter l
      WHERE (l.user_id = me OR public.person_profile(l.user_id) = public.my_profile_id())
        AND l.created_at > now() - interval '1 day') >= 3 THEN
    RAISE EXCEPTION 'too many lights today' USING ERRCODE = '54000';
  END IF;
  NEW.fuer := btrim(regexp_replace(NEW.fuer, '\s+', ' ', 'g'));
  NEW.gruss := btrim(NEW.gruss);
  -- No links and no mail addresses, lights are no advertising board.
  IF (NEW.fuer || ' ' || NEW.gruss) ~* '(https?:|www\.|[[:alnum:]]@[[:alnum:]])' THEN
    RAISE EXCEPTION 'no links' USING ERRCODE = '22023';
  END IF;
  NEW.name := CASE WHEN NEW.mit_name THEN v_name ELSE '' END;
  NEW.created_at := now();
  NEW.expires_at := now() + interval '7 days';
  DELETE FROM public.lichtkreis_lichter l WHERE l.expires_at < now() - interval '1 day';
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.lichtkreis_stempel() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS lichtkreis_lichter_stempel ON public.lichtkreis_lichter;
CREATE TRIGGER lichtkreis_lichter_stempel BEFORE INSERT ON public.lichtkreis_lichter
  FOR EACH ROW EXECUTE FUNCTION public.lichtkreis_stempel();
DROP TRIGGER IF EXISTS lichtkreis_mit_stempel ON public.lichtkreis_mit;
CREATE TRIGGER lichtkreis_mit_stempel BEFORE INSERT ON public.lichtkreis_mit
  FOR EACH ROW EXECUTE FUNCTION public.lichtkreis_stempel();

-- ── 4. The list for the page ──────────────────────────────────────────────
-- What I have reported stays out of my sight while the team looks at it.
CREATE OR REPLACE FUNCTION public.lichtkreis_liste() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object(
    'konto', public.lichtkreis_konto() IS NOT NULL,
    'lichter', COALESCE((SELECT jsonb_agg(x ORDER BY x->>'created_at' DESC) FROM (
      SELECT jsonb_build_object(
          'id', l.id, 'fuer', l.fuer, 'gruss', l.gruss, 'ort', l.ort, 'name', l.name,
          'created_at', l.created_at, 'expires_at', l.expires_at,
          'mit', (SELECT count(*) FROM public.lichtkreis_mit m WHERE m.licht_id = l.id),
          'dabei', EXISTS (SELECT 1 FROM public.lichtkreis_mit m
                            WHERE m.licht_id = l.id AND m.user_id = auth.uid()),
          'mein', l.user_id = auth.uid() OR public.person_profile(l.user_id) = public.my_profile_id(),
          'entfernbar', public.lichtkreis_entfernbar(l.id)) AS x
        FROM public.lichtkreis_lichter l
       WHERE auth.uid() IS NOT NULL AND l.expires_at > now()
         AND NOT public.has_blocked(auth.uid(), l.user_id)
         AND NOT EXISTS (SELECT 1 FROM public.reported_messages r
           WHERE r.message_id = l.id::text AND r.room_id = 'Lichtkreis'
             AND r.reporter_id = auth.uid()::text AND r.status = 'open')
       ORDER BY l.created_at DESC LIMIT 300) t), '[]'::jsonb))
$$;
REVOKE ALL ON FUNCTION public.lichtkreis_liste() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lichtkreis_liste() TO authenticated;

-- ── 5. Report, lands in the same inbox as chat messages ───────────────────
CREATE OR REPLACE FUNCTION public.lichtkreis_melden(p_licht uuid, p_grund text, p_notiz text DEFAULT '') RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE l public.lichtkreis_lichter; me uuid := auth.uid();
BEGIN
  IF me IS NULL THEN RETURN false; END IF;
  SELECT * INTO l FROM public.lichtkreis_lichter x WHERE x.id = p_licht;
  IF l.id IS NULL OR l.user_id = me THEN RETURN false; END IF;
  IF EXISTS (SELECT 1 FROM public.reported_messages r WHERE r.message_id = p_licht::text
      AND r.reporter_id = me::text AND r.status = 'open') THEN
    RETURN true;
  END IF;
  IF (SELECT count(*) FROM public.reported_messages r WHERE r.reporter_id = me::text
      AND r.room_id = 'Lichtkreis' AND r.created_at > now() - interval '1 day') >= 20 THEN
    RAISE EXCEPTION 'too many reports today' USING ERRCODE = '54000';
  END IF;
  INSERT INTO public.reported_messages (message_id, room_id, reporter_id, reporter_name, target_user,
      author_id, reason, notes, world, content_snapshot, message_created_at)
    VALUES (p_licht::text, 'Lichtkreis', me::text, COALESCE(public.lichtkreis_konto(), 'Gast'),
      (SELECT p.username FROM public.profiles p WHERE p.id = public.person_profile(l.user_id)),
      l.user_id::text,
      CASE WHEN p_grund IN ('spam', 'hate', 'abuse', 'misinfo') THEN p_grund ELSE 'other' END,
      NULLIF(left(btrim(COALESCE(p_notiz, '')), 500), ''), 'energie',
      concat_ws(E'\n', 'Licht für: ' || l.fuer, NULLIF(l.gruss, '')), l.created_at);
  RETURN true;
END $$;
REVOKE ALL ON FUNCTION public.lichtkreis_melden(uuid, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lichtkreis_melden(uuid, text, text) TO authenticated;

-- ── 6. Closed areas and live updates ──────────────────────────────────────
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['lichtkreis_lichter', 'lichtkreis_mit'] LOOP
    IF to_regprocedure('public.keep_area_closed()') IS NOT NULL THEN
      EXECUTE format('DROP TRIGGER IF EXISTS aa_area_closed ON public.%I', t);
      EXECUTE format('CREATE TRIGGER aa_area_closed BEFORE INSERT ON public.%I
        FOR EACH ROW EXECUTE FUNCTION public.keep_area_closed(%L)', t, 'all');
    END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
    AND NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public' AND tablename = 'lichtkreis_lichter') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.lichtkreis_lichter;
  END IF;
END $$;
