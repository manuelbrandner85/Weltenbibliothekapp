-- v148: Ein Punktezaehler fuer Fortschritt, Erfolge und Bestenliste.
-- profiles.xp ist der Gesamtstand. Nur der Server veraendert ihn.

-- What was already counted, so that nothing counts twice.
CREATE TABLE IF NOT EXISTS public.point_events (
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  key        text NOT NULL,
  day        date NOT NULL,
  points     integer NOT NULL,
  PRIMARY KEY (profile_id, key)
);
-- Points per day for the weekly and monthly lists, whatever gave them.
CREATE TABLE IF NOT EXISTS public.points_by_day (
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  day        date NOT NULL,
  points     integer NOT NULL,
  PRIMARY KEY (profile_id, day)
);
ALTER TABLE public.point_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.points_by_day ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.point_events, public.points_by_day FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.record_points() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  -- Points carried over from the phone are not points of this week.
  IF current_setting('wb.carried_over', true) = 'on' THEN RETURN NULL; END IF;
  INSERT INTO public.points_by_day AS d
  VALUES (NEW.id, current_date, COALESCE(NEW.xp, 0) - COALESCE(OLD.xp, 0))
  ON CONFLICT (profile_id, day) DO UPDATE SET points = d.points + EXCLUDED.points;
  RETURN NULL;
END $$;
DROP TRIGGER IF EXISTS record_points ON public.profiles;
CREATE TRIGGER record_points AFTER UPDATE ON public.profiles
  FOR EACH ROW WHEN (NEW.xp IS DISTINCT FROM OLD.xp)
  EXECUTE FUNCTION public.record_points();

CREATE OR REPLACE FUNCTION public.keep_points() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user IN ('anon', 'authenticated') THEN
    NEW.xp := CASE WHEN TG_OP = 'INSERT' THEN 0 ELSE OLD.xp END;
  END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS zz_keep_points ON public.profiles;
CREATE TRIGGER zz_keep_points BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.keep_points();

-- kind: activity (once a day per ref), once, achievement, start (carried over).
CREATE OR REPLACE FUNCTION public.add_points(
  p_kind text, p_ref text, p_points integer, p_day date DEFAULT current_date
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := auth.uid();
  worth integer := GREATEST(COALESCE(p_points, 0), 0);
  event_key text := p_kind || ':' || left(COALESCE(p_ref, ''), 80);
  on_day date := LEAST(GREATEST(COALESCE(p_day, current_date), current_date - 30), current_date + 1);
  sum_now integer;
BEGIN
  -- Also keeps two calls of the same person from passing the limit together.
  PERFORM 1 FROM public.profiles WHERE id = me FOR UPDATE;
  IF NOT FOUND THEN RETURN NULL; END IF;
  IF p_kind = 'achievement' THEN
    worth := COALESCE(('{"first_search":10,"researcher_10":25,"researcher_50":100,"researcher_100":250,
      "first_read":10,"reader_25":50,"reader_100":150,"first_bookmark":10,"curator":75,
      "knowledge_seeker":200,"first_post":20,"social_butterfly":50,"commenter":75,"streak_7":100,
      "streak_30":300,"world_explorer":30,"tool_master":100,"perfectionist":1000,"spirit_first":15,
      "spirit_10":50,"spirit_50":150,"spirit_100":400,"spirit_seven_tools":250,"spirit_streak_7":100,
      "spirit_master_diviner":500,"numerology_pdf_first":10,"numerology_pdf_share_5":50,
      "numerology_quiz_lehrling":30,"numerology_quiz_geselle":60,"numerology_quiz_meister":120,
      "numerology_quiz_guru":250,"profile_complete":20,"early_bird":20,"night_owl":20,
      "portal_entdecker":10,"farb_meister":25,"welten_reisender":15,"golden_portal":50,
      "hidden_facts_scholar":20}'::jsonb ->> p_ref)::integer, 0);
  ELSIF p_kind = 'start' THEN
    worth := CASE WHEN p_ref IN ('app', 'materie', 'energie') THEN LEAST(worth, 2000) ELSE 0 END;
  ELSIF p_kind IN ('activity', 'once') THEN
    worth := LEAST(worth, CASE p_kind WHEN 'once' THEN 100 ELSE 20 END,
      300 - COALESCE((SELECT sum(points) FROM public.point_events
        WHERE profile_id = me AND day = on_day
          AND (key LIKE 'activity:%' OR key LIKE 'once:%')), 0));
    IF p_kind = 'activity' THEN event_key := event_key || ':' || on_day; END IF;
  ELSE
    worth := 0;
  END IF;
  IF worth > 0 THEN
    INSERT INTO public.point_events VALUES (me, event_key, on_day, worth)
    ON CONFLICT DO NOTHING;
    IF NOT FOUND THEN worth := 0; END IF;
  END IF;
  IF worth > 0 THEN
    PERFORM set_config('wb.carried_over', CASE p_kind WHEN 'start' THEN 'on' ELSE 'off' END, true);
    UPDATE public.profiles SET xp = COALESCE(xp, 0) + worth WHERE id = me;
  END IF;
  SELECT xp INTO sum_now FROM public.profiles WHERE id = me;
  RETURN jsonb_build_object('added', GREATEST(worth, 0), 'total', COALESCE(sum_now, 0));
END $$;

CREATE OR REPLACE FUNCTION public.my_points() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object('total', COALESCE(p.xp, 0), 'achievements', COALESCE((
    SELECT jsonb_agg(substr(e.key, 13)) FROM public.point_events e
    WHERE e.profile_id = p.id AND e.key LIKE 'achievement:%'), '[]'::jsonb))
  FROM public.profiles p WHERE p.id = auth.uid()
$$;

-- The first fifty and the caller. p_days NULL = all time.
CREATE OR REPLACE FUNCTION public.points_board(
  p_days integer DEFAULT NULL, p_followed boolean DEFAULT false
) RETURNS TABLE (id uuid, name text, avatar_url text, points integer, total integer,
  achievements integer, place integer, me boolean)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH counted AS (
    SELECT p.id, p.username, p.avatar_url, COALESCE(p.xp, 0) AS total,
      CASE WHEN p_days IS NULL THEN COALESCE(p.xp, 0) ELSE COALESCE((
        SELECT sum(d.points) FROM public.points_by_day d
        WHERE d.profile_id = p.id AND d.day > current_date - p_days), 0) END::integer AS points
    FROM public.profiles p
    WHERE auth.uid() IS NOT NULL
      AND (p.id = auth.uid() OR NOT (COALESCE(p.is_banned, false) OR COALESCE(p.shadow_banned, false)))
      AND (NOT p_followed OR p.id = auth.uid() OR EXISTS (
        SELECT 1 FROM public.followers f
        WHERE f.follower_id = auth.uid() AND f.following_id = p.id))
  ), ranked AS (
    SELECT c.*, rank() OVER (ORDER BY c.points DESC)::integer AS place,
      row_number() OVER (ORDER BY c.points DESC, c.id) AS line
    FROM counted c WHERE c.points > 0
  )
  SELECT r.id, CASE WHEN COALESCE(r.username, '') ~ '^(user_[0-9a-f]+.*)?$'
      THEN 'Neues Mitglied' ELSE r.username END,
    r.avatar_url, r.points, r.total,
    (SELECT count(*) FROM public.point_events e
      WHERE e.profile_id = r.id AND e.key LIKE 'achievement:%')::integer,
    r.place, r.id = auth.uid()
  FROM ranked r WHERE r.line <= 50 OR r.id = auth.uid() ORDER BY r.line
$$;

REVOKE ALL ON FUNCTION public.add_points(text, text, integer, date), public.my_points(),
  public.points_board(integer, boolean), public.record_points() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_points(text, text, integer, date), public.my_points(),
  public.points_board(integer, boolean) TO authenticated;
