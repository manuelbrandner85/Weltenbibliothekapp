-- v228: The main account and the device it is used on are one person.
--
--  1. Every "who am I" picks the main account as soon as it is connected.
--  2. connect_main_account(): one step that connects a sign-in with the main
--     account and takes over what the device collected before.
--  3. A connected account is seen when its device is seen.
--  4. "Nicht stören" of a connected account is found by its sign-in.
-- Runs again on every push, so every step can be repeated.

-- ── 1. Who am I ───────────────────────────────────────────────────────────
-- Same order as profileForUid() in workers/src/lib/actor.js.
CREATE OR REPLACE FUNCTION public.my_profile() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT to_jsonb(p) FROM public.profiles p
  WHERE auth.uid() IS NOT NULL AND (p.id = auth.uid() OR p.auth_uid = auth.uid())
  ORDER BY (p.auth_uid = auth.uid() AND p.role = 'root_admin') IS TRUE DESC,
           (p.id = auth.uid()
            AND COALESCE(p.username, '') <> ''
            AND p.username !~* '^user_[0-9a-f_]{8,}$') DESC,
           (p.auth_uid = auth.uid()) DESC NULLS LAST
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.my_profile() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_profile() TO authenticated;

CREATE OR REPLACE FUNCTION public.my_profile_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE((
    SELECT p.id FROM public.profiles p
    WHERE p.id = auth.uid() OR p.auth_uid = auth.uid()
    ORDER BY (p.auth_uid = auth.uid() AND p.role = 'root_admin') IS TRUE DESC,
      (p.id = auth.uid() AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
      (p.auth_uid = auth.uid()) IS TRUE DESC
    LIMIT 1), auth.uid())
$$;
REVOKE ALL ON FUNCTION public.my_profile_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_profile_id() TO authenticated, service_role;

-- ── 2. Connect a sign-in with the main account ────────────────────────────
-- Only the server calls this, after it has checked the password.
CREATE OR REPLACE FUNCTION public.connect_main_account(p_uid uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  main uuid;
  own_xp integer;
  twice integer := 0;
BEGIN
  IF session_user = 'authenticator' AND NOT public.caller_is_service() THEN
    RAISE EXCEPTION 'not allowed' USING ERRCODE = '42501';
  END IF;
  IF p_uid IS NULL THEN RETURN 'no_user'; END IF;
  SELECT p.id INTO main FROM public.profiles p
    WHERE p.role = 'root_admin' AND lower(trim(p.username)) = 'weltenbibliothek'
    ORDER BY p.id LIMIT 1 FOR UPDATE;
  IF main IS NULL THEN RETURN 'no_main'; END IF;
  IF main = p_uid THEN RETURN 'linked'; END IF;

  -- A sign-in belongs to one profile: an older connection gives way.
  UPDATE public.profiles SET auth_uid = NULL WHERE auth_uid = p_uid AND id <> main;
  UPDATE public.profiles SET auth_uid = p_uid WHERE id = main AND auth_uid IS DISTINCT FROM p_uid;

  SELECT COALESCE(p.xp, 0) INTO own_xp FROM public.profiles p WHERE p.id = p_uid FOR UPDATE;
  IF own_xp IS NULL THEN RETURN 'linked'; END IF;

  -- The nameless row of the device is not a second person.
  UPDATE public.profiles SET display_name = username
    WHERE id = p_uid AND username ~* '^user_[0-9a-f_]{8,}$'
      AND display_name IS DISTINCT FROM username;

  -- Points and achievements: what both have counts once.
  SELECT COALESCE(sum(d.points), 0) INTO twice FROM public.point_events d
    WHERE d.profile_id = p_uid
      AND EXISTS (SELECT 1 FROM public.point_events m WHERE m.profile_id = main AND m.key = d.key);
  INSERT INTO public.point_events (profile_id, key, day, points, world, counted_on)
    SELECT main, d.key, d.day, d.points, d.world, d.counted_on
    FROM public.point_events d WHERE d.profile_id = p_uid
    ON CONFLICT DO NOTHING;
  DELETE FROM public.point_events WHERE profile_id = p_uid;
  INSERT INTO public.points_by_day AS b (profile_id, day, points)
    SELECT main, d.day, d.points FROM public.points_by_day d WHERE d.profile_id = p_uid
    ON CONFLICT (profile_id, day) DO UPDATE SET points = b.points + EXCLUDED.points;
  DELETE FROM public.points_by_day WHERE profile_id = p_uid;
  INSERT INTO public.achievement_progress AS a (profile_id, achievement, progress, updated_at)
    SELECT main, d.achievement, d.progress, d.updated_at
    FROM public.achievement_progress d WHERE d.profile_id = p_uid
    ON CONFLICT (profile_id, achievement) DO UPDATE SET progress = GREATEST(a.progress, EXCLUDED.progress);
  DELETE FROM public.achievement_progress WHERE profile_id = p_uid;
  IF own_xp > 0 THEN
    -- Already counted per day above.
    PERFORM set_config('wb.carried_over', 'on', true);
    UPDATE public.profiles SET xp = COALESCE(xp, 0) + GREATEST(own_xp - twice, 0) WHERE id = main;
    UPDATE public.profiles SET xp = 0 WHERE id = p_uid;
    PERFORM set_config('wb.carried_over', 'off', true);
  END IF;

  -- The call log.
  IF to_regclass('public.call_members') IS NOT NULL THEN
    EXECUTE 'UPDATE public.call_members c SET profile_id = $1 WHERE c.profile_id = $2
      AND NOT EXISTS (SELECT 1 FROM public.call_members m WHERE m.call_id = c.call_id AND m.profile_id = $1)'
      USING main, p_uid;
  END IF;
  RETURN 'linked';
END $$;
REVOKE ALL ON FUNCTION public.connect_main_account(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.connect_main_account(uuid) TO service_role;

-- ── 3. Seen on the device = the account was seen ──────────────────────────
CREATE OR REPLACE FUNCTION public.seen_with_device() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  UPDATE public.profiles SET last_seen_at = NEW.last_seen_at
    WHERE auth_uid = NEW.id AND id <> NEW.id
      AND (last_seen_at IS NULL OR last_seen_at < NEW.last_seen_at);
  RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.seen_with_device() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS seen_with_device ON public.profiles;
CREATE TRIGGER seen_with_device AFTER UPDATE OF last_seen_at ON public.profiles
  FOR EACH ROW WHEN (NEW.last_seen_at IS DISTINCT FROM OLD.last_seen_at)
  EXECUTE FUNCTION public.seen_with_device();

-- ── 4. "Nicht stören" by profile or by sign-in ────────────────────────────
CREATE OR REPLACE FUNCTION public.call_target_quiet(p_target uuid, p_now timestamptz DEFAULT now())
RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  h int := extract(hour FROM p_now AT TIME ZONE 'Europe/Berlin')::int;
  ids uuid[];
  q record;
BEGIN
  IF p_target IS NULL THEN RETURN false; END IF;
  SELECT array_agg(i) INTO ids FROM (
    SELECT p_target AS i
    UNION SELECT p.auth_uid FROM public.profiles p WHERE p.id = p_target AND p.auth_uid IS NOT NULL) s;
  IF to_regclass('public.user_push_preferences') IS NOT NULL AND EXISTS (
       SELECT 1 FROM public.user_push_preferences p
        WHERE p.user_id = ANY (ids) AND p.dnd_until > p_now) THEN
    RETURN true;
  END IF;
  IF to_regclass('public.user_notification_prefs') IS NULL THEN RETURN false; END IF;
  FOR q IN SELECT n.quiet_hours_enabled AS on_, n.quiet_start_hour AS s, n.quiet_end_hour AS e
    FROM public.user_notification_prefs n WHERE n.user_id = ANY (ids::text[]) LOOP
    CONTINUE WHEN q.on_ IS NOT TRUE OR q.s = q.e;
    IF q.s < q.e THEN
      IF h >= q.s AND h < q.e THEN RETURN true; END IF;
    ELSIF h >= q.s OR h < q.e THEN
      RETURN true;
    END IF;
  END LOOP;
  RETURN false;
END $$;
REVOKE ALL ON FUNCTION public.call_target_quiet(uuid, timestamptz) FROM PUBLIC, anon, authenticated, service_role;

-- ── 5. A device that is connected already is brought in line; otherwise the
--      step is tried once and taken back, so that a fault shows here and not
--      when somebody enters the password ───────────────────────────────────
DO $$
DECLARE d uuid;
BEGIN
  SELECT p.auth_uid INTO d FROM public.profiles p
    WHERE p.role = 'root_admin' AND lower(trim(p.username)) = 'weltenbibliothek' AND p.auth_uid IS NOT NULL
    ORDER BY p.id LIMIT 1;
  IF d IS NOT NULL THEN
    PERFORM public.connect_main_account(d);
    RETURN;
  END IF;
  SELECT p.id INTO d FROM public.profiles p WHERE p.username ~* '^user_[0-9a-f_]{8,}$' LIMIT 1;
  IF d IS NULL THEN RETURN; END IF;
  BEGIN
    PERFORM public.connect_main_account(d);
    RAISE EXCEPTION 'only a trial' USING ERRCODE = 'WB228';
  EXCEPTION WHEN SQLSTATE 'WB228' THEN NULL;
  END;
END $$;
