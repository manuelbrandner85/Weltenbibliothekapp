-- What a person saved (bookmarks, own passages and notes, learning cards)
-- can move along with the account to a new phone. Only the Worker reads and
-- writes here, with the service role, for the verified caller. Deleting the
-- profile deletes everything. Runs again on every push.

DO $$
BEGIN
  IF to_regclass('public.profiles') IS NULL THEN
    RAISE NOTICE 'v227: profiles is missing, nothing to do';
    RETURN;
  END IF;

  CREATE SEQUENCE IF NOT EXISTS public.user_saved_rev;

  -- One row per account that answered the question. off = the person said no.
  CREATE TABLE IF NOT EXISTS public.user_saved_state (
    profile_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
    enabled    boolean NOT NULL DEFAULT false,
    epoch      integer NOT NULL DEFAULT 1,
    updated_at timestamptz NOT NULL DEFAULT now()
  );

  -- deleted rows stay as a mark without content, so that a phone that was
  -- offline does not bring the entry back.
  CREATE TABLE IF NOT EXISTS public.user_saved_entries (
    profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    kind       text NOT NULL CHECK (kind ~ '^[a-z]{2,20}$'),
    entry_id   text NOT NULL CHECK (char_length(entry_id) BETWEEN 1 AND 300),
    data       jsonb,
    deleted    boolean NOT NULL DEFAULT false,
    changed_at timestamptz NOT NULL,
    rev        bigint NOT NULL DEFAULT nextval('public.user_saved_rev'),
    PRIMARY KEY (profile_id, kind, entry_id)
  );
  CREATE INDEX IF NOT EXISTS user_saved_entries_rev
    ON public.user_saved_entries (profile_id, rev);

  ALTER TABLE public.user_saved_state ENABLE ROW LEVEL SECURITY;
  ALTER TABLE public.user_saved_entries ENABLE ROW LEVEL SECURITY;
  REVOKE ALL ON public.user_saved_state, public.user_saved_entries FROM PUBLIC, anon, authenticated;
  REVOKE ALL ON SEQUENCE public.user_saved_rev FROM PUBLIC, anon, authenticated;
  GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_saved_state, public.user_saved_entries TO service_role;
  GRANT USAGE, SELECT ON SEQUENCE public.user_saved_rev TO service_role;
END $$;

-- Takes the changes of one phone and hands back what it does not know yet.
-- The newest change of an entry wins. One call per account at a time.
--   p_entries: [{"k":kind,"i":id,"d":data,"x":deleted,"t":changed_at in ms}]
--   answer:    {on, epoch, reset, cursor, more, refused:[{k,i,why}], entries}
CREATE OR REPLACE FUNCTION public.saved_sync(
  p_profile uuid, p_epoch integer, p_since bigint, p_entries jsonb,
  p_turn_on boolean DEFAULT false, p_page integer DEFAULT 200
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  st      record;
  e       jsonb;
  cur     record;
  t_at    timestamptz;
  gone    boolean;
  n       integer;
  refused jsonb := '[]'::jsonb;
  older   jsonb := '[]'::jsonb;
  page    jsonb;
  last    bigint;
  got     integer;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtextextended('saved:' || p_profile::text, 0));
  IF p_turn_on THEN
    INSERT INTO public.user_saved_state (profile_id, enabled) VALUES (p_profile, true)
      ON CONFLICT (profile_id) DO UPDATE SET enabled = true, updated_at = now();
  END IF;
  SELECT s.enabled, s.epoch INTO st FROM public.user_saved_state s WHERE s.profile_id = p_profile;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('on', NULL, 'epoch', 0);
  END IF;
  IF NOT st.enabled THEN
    RETURN jsonb_build_object('on', false, 'epoch', st.epoch);
  END IF;
  -- The store was emptied since this phone was here: it starts over.
  IF p_epoch IS DISTINCT FROM st.epoch THEN
    RETURN jsonb_build_object('on', true, 'epoch', st.epoch, 'reset', true);
  END IF;

  -- Marks of deleted entries are not needed for ever.
  DELETE FROM public.user_saved_entries d
    WHERE d.profile_id = p_profile AND d.deleted AND d.changed_at < now() - interval '400 days';
  SELECT count(*) INTO n FROM public.user_saved_entries c WHERE c.profile_id = p_profile;

  FOR e IN SELECT value FROM jsonb_array_elements(COALESCE(p_entries, '[]'::jsonb)) LOOP
    gone := COALESCE((e->>'x')::boolean, false);
    -- A phone clock that runs ahead must not win for ever.
    t_at := LEAST(to_timestamp((e->>'t')::double precision / 1000.0), now());
    SELECT x.changed_at, x.data, x.deleted INTO cur FROM public.user_saved_entries x
      WHERE x.profile_id = p_profile AND x.kind = e->>'k' AND x.entry_id = e->>'i';
    IF NOT FOUND THEN
      IF gone THEN CONTINUE; END IF;
      IF n >= 10000 THEN
        refused := refused || jsonb_build_object('k', e->>'k', 'i', e->>'i', 'why', 'full');
        CONTINUE;
      END IF;
      INSERT INTO public.user_saved_entries (profile_id, kind, entry_id, data, deleted, changed_at)
        VALUES (p_profile, e->>'k', e->>'i', e->'d', false, t_at);
      n := n + 1;
    ELSIF t_at > cur.changed_at THEN
      UPDATE public.user_saved_entries u
        SET data = CASE WHEN gone THEN NULL ELSE e->'d' END, deleted = gone,
            changed_at = t_at, rev = nextval('public.user_saved_rev')
        WHERE u.profile_id = p_profile AND u.kind = e->>'k' AND u.entry_id = e->>'i';
    ELSE
      -- The account knows a newer one: hand it back.
      older := older || jsonb_build_object('k', e->>'k', 'i', e->>'i', 'd', cur.data,
        'x', cur.deleted, 't', floor(extract(epoch FROM cur.changed_at) * 1000));
    END IF;
  END LOOP;

  SELECT COALESCE(jsonb_agg(jsonb_build_object('k', r.kind, 'i', r.entry_id, 'd', r.data, 'x', r.deleted,
           't', floor(extract(epoch FROM r.changed_at) * 1000)) ORDER BY r.rev), '[]'::jsonb),
         max(r.rev), count(*)
    INTO page, last, got
    FROM (SELECT * FROM public.user_saved_entries q
          WHERE q.profile_id = p_profile AND q.rev > COALESCE(p_since, 0)
          ORDER BY q.rev LIMIT GREATEST(1, LEAST(p_page, 500))) r;

  RETURN jsonb_build_object('on', true, 'epoch', st.epoch,
    'cursor', COALESCE(last, p_since, 0),
    'more', got >= GREATEST(1, LEAST(p_page, 500)),
    'refused', refused, 'entries', older || page);
END $$;

-- Off means: nothing is kept with the account any more.
CREATE OR REPLACE FUNCTION public.saved_clear(p_profile uuid) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtextextended('saved:' || p_profile::text, 0));
  DELETE FROM public.user_saved_entries d WHERE d.profile_id = p_profile;
  GET DIAGNOSTICS n = ROW_COUNT;
  INSERT INTO public.user_saved_state (profile_id, enabled, epoch) VALUES (p_profile, false, 1)
    ON CONFLICT (profile_id) DO UPDATE
      SET enabled = false, epoch = public.user_saved_state.epoch + 1, updated_at = now();
  RETURN n;
END $$;

REVOKE ALL ON FUNCTION public.saved_sync(uuid, integer, bigint, jsonb, boolean, integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.saved_clear(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.saved_sync(uuid, integer, bigint, jsonb, boolean, integer) TO service_role;
GRANT EXECUTE ON FUNCTION public.saved_clear(uuid) TO service_role;
