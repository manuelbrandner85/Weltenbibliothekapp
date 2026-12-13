-- v154: "Tiefer graben" in Recherche and Kaninchenbau.
--
-- 1. research_watches: a member follows a person or topic. The worker cron
--    (workers/src/cron/watch.js) checks each row every six hours and sends a
--    push for new votes, rulings, documents and articles. Members see and
--    delete only their own rows; only the service role writes seen/last_*.
-- 2. research_interests: topics for "Passende Gesprächspartner". Only used
--    when the member switched matching on (opted_in, default off). Switching
--    it off in the app deletes the row.
-- 3. research_partners(): other opted-in members with shared topics, only for
--    a caller who opted in as well. Returns name and shared topics, nothing else.

CREATE TABLE IF NOT EXISTS public.research_watches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  kind text NOT NULL DEFAULT 'thema' CHECK (kind IN ('thema', 'person')),
  topic text NOT NULL CHECK (char_length(topic) BETWEEN 3 AND 120),
  seen text[] NOT NULL DEFAULT '{}',
  last_checked_at timestamptz,
  last_hit_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS research_watches_once
  ON public.research_watches (user_id, kind, lower(topic));
CREATE INDEX IF NOT EXISTS research_watches_due
  ON public.research_watches (last_checked_at NULLS FIRST);

ALTER TABLE public.research_watches ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.research_watches FROM anon, authenticated;
GRANT SELECT (id, kind, topic, last_checked_at, last_hit_at, created_at),
  INSERT (kind, topic), DELETE
  ON public.research_watches TO authenticated;
GRANT ALL ON public.research_watches TO service_role;

DROP POLICY IF EXISTS research_watches_own_read ON public.research_watches;
CREATE POLICY research_watches_own_read ON public.research_watches FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_watches_own_add ON public.research_watches;
CREATE POLICY research_watches_own_add ON public.research_watches FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_watches_own_remove ON public.research_watches;
CREATE POLICY research_watches_own_remove ON public.research_watches FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

-- At most 20 watches per member, so the cron stays small.
CREATE OR REPLACE FUNCTION public.limit_research_watches() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NEW; -- service role
  END IF;
  IF (SELECT count(*) FROM public.research_watches w WHERE w.user_id = auth.uid()) >= 20 THEN
    RAISE EXCEPTION 'too many watches' USING ERRCODE = '54000';
  END IF;
  NEW.topic := btrim(NEW.topic);
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.limit_research_watches() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS research_watches_limit ON public.research_watches;
CREATE TRIGGER research_watches_limit BEFORE INSERT ON public.research_watches
  FOR EACH ROW EXECUTE FUNCTION public.limit_research_watches();

CREATE TABLE IF NOT EXISTS public.research_interests (
  user_id uuid PRIMARY KEY DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  topics text[] NOT NULL DEFAULT '{}' CHECK (cardinality(topics) <= 10),
  opted_in boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.research_interests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.research_interests FROM anon, authenticated;
-- user_id is sent by the app's upsert; the policies keep it the caller's own.
GRANT SELECT, INSERT (user_id, topics, opted_in, updated_at),
  UPDATE (user_id, topics, opted_in, updated_at), DELETE
  ON public.research_interests TO authenticated;
GRANT ALL ON public.research_interests TO service_role;

DROP POLICY IF EXISTS research_interests_own_read ON public.research_interests;
CREATE POLICY research_interests_own_read ON public.research_interests FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_interests_own_add ON public.research_interests;
CREATE POLICY research_interests_own_add ON public.research_interests FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_interests_own_change ON public.research_interests;
CREATE POLICY research_interests_own_change ON public.research_interests FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_interests_own_remove ON public.research_interests;
CREATE POLICY research_interests_own_remove ON public.research_interests FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

CREATE OR REPLACE FUNCTION public.research_partners()
RETURNS TABLE (username text, shared text[])
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH me AS (
    SELECT array(SELECT lower(btrim(t)) FROM unnest(i.topics) t) AS topics
    FROM public.research_interests i
    WHERE i.user_id = auth.uid() AND i.opted_in
  )
  SELECT left(p.username, 60) AS username,
         array(SELECT DISTINCT lower(btrim(t)) FROM unnest(o.topics) t
               WHERE lower(btrim(t)) = ANY (ARRAY(SELECT unnest(me.topics) FROM me))) AS shared
  FROM public.research_interests o
  JOIN public.profiles p ON p.id = o.user_id
  WHERE o.opted_in
    AND o.user_id <> auth.uid()
    AND EXISTS (SELECT 1 FROM me)
    AND COALESCE(p.is_banned, false) = false
    AND COALESCE(p.username, '') <> ''
    AND EXISTS (SELECT 1 FROM unnest(o.topics) t WHERE lower(btrim(t)) = ANY (ARRAY(SELECT unnest(me.topics) FROM me)))
  ORDER BY cardinality(array(SELECT DISTINCT lower(btrim(t)) FROM unnest(o.topics) t
               WHERE lower(btrim(t)) = ANY (ARRAY(SELECT unnest(me.topics) FROM me)))) DESC,
           o.updated_at DESC
  LIMIT 30;
$$;
REVOKE ALL ON FUNCTION public.research_partners() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.research_partners() TO authenticated;
