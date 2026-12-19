-- v209: Favourites for calls and the "Nicht stoeren" check before ringing.
--
-- 1. call_favourites: the people a member marked with a star in the call
--    list or the people picker. Owner only (RLS), so favourites follow the
--    member to every phone and nobody else sees them. At most 60 each.
-- 2. call_reach_state(me, target): before ringing one person. 'no' when
--    the caller could not ring the target right now (same checks as
--    call_start), 'dnd' while the target has "Nicht stoeren" on
--    (user_push_preferences.dnd_until) or is inside their quiet hours
--    (user_notification_prefs, German time), else 'ok'. Server key only;
--    the worker turns 'no' into the neutral 'free' and passes on just the
--    state, never times or details.

CREATE TABLE IF NOT EXISTS public.call_favourites (
  owner_id   uuid        NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  person_id  uuid        NOT NULL,
  name       text        NOT NULL DEFAULT '' CHECK (char_length(name) <= 80),
  avatar     text        CHECK (avatar IS NULL OR char_length(avatar) <= 500),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (owner_id, person_id),
  CHECK (owner_id <> person_id)
);

ALTER TABLE public.call_favourites ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS call_favourites_select ON public.call_favourites;
CREATE POLICY call_favourites_select ON public.call_favourites
  FOR SELECT TO authenticated USING (owner_id = auth.uid());
DROP POLICY IF EXISTS call_favourites_insert ON public.call_favourites;
CREATE POLICY call_favourites_insert ON public.call_favourites
  FOR INSERT TO authenticated WITH CHECK (owner_id = auth.uid());
DROP POLICY IF EXISTS call_favourites_update ON public.call_favourites;
CREATE POLICY call_favourites_update ON public.call_favourites
  FOR UPDATE TO authenticated USING (owner_id = auth.uid()) WITH CHECK (owner_id = auth.uid());
DROP POLICY IF EXISTS call_favourites_delete ON public.call_favourites;
CREATE POLICY call_favourites_delete ON public.call_favourites
  FOR DELETE TO authenticated USING (owner_id = auth.uid());

REVOKE ALL ON public.call_favourites FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.call_favourites TO authenticated;
GRANT ALL ON public.call_favourites TO service_role;

-- A short list keeps the speed dial a speed dial.
CREATE OR REPLACE FUNCTION public.call_favourites_limit() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF (SELECT count(*) FROM public.call_favourites f WHERE f.owner_id = NEW.owner_id) >= 60 THEN
    RAISE EXCEPTION 'Du hast schon 60 Favoriten.' USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;
REVOKE EXECUTE ON FUNCTION public.call_favourites_limit() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS call_favourites_limit ON public.call_favourites;
CREATE TRIGGER call_favourites_limit BEFORE INSERT ON public.call_favourites
  FOR EACH ROW EXECUTE FUNCTION public.call_favourites_limit();

-- Hours are counted in German time: the app speaks German and quiet hours
-- are stored without a zone. Internal helper, no grants.
CREATE OR REPLACE FUNCTION public.call_target_quiet(p_target uuid, p_now timestamptz DEFAULT now())
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  h int := extract(hour FROM p_now AT TIME ZONE 'Europe/Berlin')::int;
  q record;
BEGIN
  IF p_target IS NULL THEN RETURN false; END IF;
  IF to_regclass('public.user_push_preferences') IS NOT NULL AND EXISTS (
       SELECT 1 FROM public.user_push_preferences p
        WHERE p.user_id = p_target AND p.dnd_until > p_now) THEN
    RETURN true;
  END IF;
  IF to_regclass('public.user_notification_prefs') IS NULL THEN RETURN false; END IF;
  SELECT n.quiet_hours_enabled AS on_, n.quiet_start_hour AS s, n.quiet_end_hour AS e INTO q
    FROM public.user_notification_prefs n WHERE n.user_id = p_target::text;
  IF NOT FOUND OR q.on_ IS NOT TRUE OR q.s = q.e THEN RETURN false; END IF;
  IF q.s < q.e THEN RETURN h >= q.s AND h < q.e; END IF;
  RETURN h >= q.s OR h < q.e;
END $$;
REVOKE ALL ON FUNCTION public.call_target_quiet(uuid, timestamptz) FROM PUBLIC, anon, authenticated, service_role;

-- Only somebody who could ring the target right now learns anything.
CREATE OR REPLACE FUNCTION public.call_reach_state(p_me uuid, p_target uuid, p_now timestamptz DEFAULT now())
RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF p_me IS NULL OR p_target IS NULL OR p_me = p_target THEN RETURN 'no'; END IF;
  -- The same checks as call_start (v191).
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, true) THEN RETURN 'no'; END IF;
  IF call_person(p_target) IS NULL THEN RETURN 'no'; END IF;
  IF public.call_target_quiet(p_target, p_now) THEN RETURN 'dnd'; END IF;
  RETURN 'ok';
END $$;
REVOKE ALL ON FUNCTION public.call_reach_state(uuid, uuid, timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.call_reach_state(uuid, uuid, timestamptz) TO service_role;
