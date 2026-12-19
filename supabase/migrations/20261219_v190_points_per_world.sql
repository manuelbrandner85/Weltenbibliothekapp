-- v190: Punkte je Welt, Zahlen je Welt, Bestenliste je Welt, Erfolgs-Fortschritt.
-- Idempotent. Baut auf v148 (point_events, points_by_day, add_points) auf.

-- Which world an event belongs to (NULL = app-wide).
ALTER TABLE public.point_events ADD COLUMN IF NOT EXISTS world text;
-- The day the server counted the event. Periods use this, never the day the
-- phone sent along.
ALTER TABLE public.point_events ADD COLUMN IF NOT EXISTS counted_on date;
ALTER TABLE public.point_events ALTER COLUMN counted_on SET DEFAULT current_date;
UPDATE public.point_events SET counted_on = day WHERE counted_on IS NULL;
CREATE INDEX IF NOT EXISTS point_events_world_idx
  ON public.point_events (profile_id, world, counted_on);

-- Progress towards achievements, so it survives a new phone.
CREATE TABLE IF NOT EXISTS public.achievement_progress (
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  achievement text NOT NULL,
  progress integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (profile_id, achievement)
);
ALTER TABLE public.achievement_progress ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.achievement_progress FROM anon, authenticated;

-- One signature only, so PostgREST never has to choose between two.
DROP FUNCTION IF EXISTS public.add_points(text, text, integer, date);

CREATE OR REPLACE FUNCTION public.add_points(
  p_kind text, p_ref text, p_points integer, p_day date DEFAULT current_date,
  p_world text DEFAULT NULL
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := auth.uid();
  worth integer := GREATEST(COALESCE(p_points, 0), 0);
  event_key text := p_kind || ':' || left(COALESCE(p_ref, ''), 80);
  on_day date := LEAST(GREATEST(COALESCE(p_day, current_date), current_date - 30), current_date + 1);
  in_world text := CASE WHEN p_world IN ('materie', 'energie', 'vorhang', 'ursprung') THEN p_world END;
  sum_now integer;
BEGIN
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
      "hidden_facts_scholar":20,"lektionen_10":30,"lektionen_50":150,"lehre_ganz":50,
      "lehren_5":250,"buch_ganz":150,"buecher_5":500,"akten_10":50,"symbole_25":50,
      "mini_game_champion":30}'::jsonb ->> p_ref)::integer, 0);
    in_world := NULL;
  ELSIF p_kind = 'start' THEN
    worth := CASE WHEN p_ref IN ('app', 'materie', 'energie')
      THEN LEAST(worth, 2000) ELSE 0 END;
    in_world := CASE WHEN p_ref IN ('materie', 'energie') THEN p_ref END;
  ELSIF p_kind IN ('activity', 'once') THEN
    worth := LEAST(worth, CASE p_kind WHEN 'once' THEN 100 ELSE 20 END,
      300 - COALESCE((SELECT sum(points) FROM public.point_events
        -- The cap goes by the server day, whatever day the phone sends.
        WHERE profile_id = me AND COALESCE(counted_on, day) = current_date
          AND (key LIKE 'activity:%' OR key LIKE 'once:%')), 0));
    IF p_kind = 'activity' THEN event_key := event_key || ':' || on_day; END IF;
  ELSE
    worth := 0;
  END IF;
  IF worth > 0 THEN
    INSERT INTO public.point_events (profile_id, key, day, points, world, counted_on)
    VALUES (me, event_key, on_day, worth, in_world, current_date)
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

-- Total, unlocked achievements, achievement progress and points per world.
CREATE OR REPLACE FUNCTION public.my_points() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object(
    'total', COALESCE(p.xp, 0),
    'achievements', COALESCE((
      SELECT jsonb_agg(substr(e.key, 13)) FROM public.point_events e
      WHERE e.profile_id = p.id AND e.key LIKE 'achievement:%'), '[]'::jsonb),
    'progress', COALESCE((
      SELECT jsonb_object_agg(a.achievement, a.progress) FROM public.achievement_progress a
      WHERE a.profile_id = p.id), '{}'::jsonb),
    'worlds', COALESCE((
      SELECT jsonb_object_agg(w.world, w.points) FROM (
        SELECT e.world, sum(e.points)::integer AS points FROM public.point_events e
        WHERE e.profile_id = p.id AND e.world IS NOT NULL GROUP BY e.world) w), '{}'::jsonb))
  FROM public.profiles p WHERE p.id = auth.uid()
$$;

-- Keeps the higher value per achievement (progress never goes back).
CREATE OR REPLACE FUNCTION public.save_achievement_progress(p_progress jsonb)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := auth.uid();
  k text;
  v jsonb;
  n integer := 0;
BEGIN
  IF me IS NULL OR jsonb_typeof(p_progress) <> 'object' THEN RETURN; END IF;
  FOR k, v IN SELECT * FROM jsonb_each(p_progress) LOOP
    n := n + 1;
    EXIT WHEN n > 200;
    CONTINUE WHEN k !~ '^[a-z0-9_]{1,60}$' OR jsonb_typeof(v) <> 'number';
    INSERT INTO public.achievement_progress AS a (profile_id, achievement, progress)
    VALUES (me, k, LEAST(GREATEST((v #>> '{}')::numeric, 0), 100000)::integer)
    ON CONFLICT (profile_id, achievement) DO UPDATE
      SET progress = GREATEST(a.progress, EXCLUDED.progress), updated_at = now();
  END LOOP;
END $$;

-- Numbers of one world for the caller: points, days, what was done.
CREATE OR REPLACE FUNCTION public.my_world_stats(p_world text)
RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH mine AS (
    SELECT e.key, COALESCE(e.counted_on, e.day) AS day, e.points,
      e.key LIKE 'start:%' AS carried FROM public.point_events e
    WHERE e.profile_id = auth.uid() AND e.world = p_world
  ), days AS (
    SELECT DISTINCT day FROM mine WHERE NOT carried
  ), run AS (
    -- Days in a row up to today (or yesterday).
    SELECT count(*)::integer AS n FROM (
      SELECT day, day - (row_number() OVER (ORDER BY day))::integer AS grp FROM days
    ) g WHERE grp = (
      SELECT day - (row_number() OVER (ORDER BY day))::integer FROM days
      ORDER BY day DESC LIMIT 1)
      AND (SELECT max(day) FROM days) >= current_date - 1
  )
  SELECT jsonb_build_object(
    'points', COALESCE((SELECT sum(points) FROM mine), 0),
    'week', COALESCE((SELECT sum(points) FROM mine
      WHERE NOT carried AND day > current_date - 7), 0),
    'active_days', (SELECT count(*) FROM days),
    'streak', COALESCE((SELECT n FROM run), 0),
    'kinds', COALESCE((
      SELECT jsonb_object_agg(kind, c) FROM (
        SELECT split_part(split_part(key, ':', 2), '_', 1) AS kind, count(*) AS c
        FROM mine GROUP BY 1) k), '{}'::jsonb),
    'by_day', COALESCE((
      SELECT jsonb_object_agg(day::text, pts) FROM (
        SELECT day, sum(points)::integer AS pts FROM mine
        WHERE NOT carried AND day > current_date - 90 GROUP BY day) d), '{}'::jsonb))
  WHERE auth.uid() IS NOT NULL
    AND p_world IN ('materie', 'energie', 'vorhang', 'ursprung')
$$;

-- Board: p_days NULL = all time, p_world NULL = all worlds. The caller is
-- always in the list, also with 0 points.
DROP FUNCTION IF EXISTS public.points_board(integer, boolean);

CREATE OR REPLACE FUNCTION public.points_board(
  p_days integer DEFAULT NULL, p_followed boolean DEFAULT false, p_world text DEFAULT NULL
) RETURNS TABLE (id uuid, name text, avatar_url text, points integer, total integer,
  achievements integer, place integer, me boolean)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH counted AS (
    SELECT p.id, p.username, p.avatar_url, COALESCE(p.xp, 0) AS total,
      CASE
        WHEN p_world IS NOT NULL THEN COALESCE((
          SELECT sum(e.points) FROM public.point_events e
          WHERE e.profile_id = p.id AND e.world = p_world
            AND (p_days IS NULL OR (e.key NOT LIKE 'start:%'
              AND COALESCE(e.counted_on, e.day) > current_date - p_days))), 0)
        WHEN p_days IS NULL THEN COALESCE(p.xp, 0)
        ELSE COALESCE((
          SELECT sum(d.points) FROM public.points_by_day d
          WHERE d.profile_id = p.id AND d.day > current_date - p_days), 0)
      END::integer AS points
    FROM public.profiles p
    WHERE auth.uid() IS NOT NULL
      AND (p.id = auth.uid() OR NOT (COALESCE(p.is_banned, false) OR COALESCE(p.shadow_banned, false)))
      AND (NOT p_followed OR p.id = auth.uid() OR EXISTS (
        SELECT 1 FROM public.followers f
        WHERE f.follower_id = auth.uid() AND f.following_id = p.id))
  ), ranked AS (
    SELECT c.*,
      CASE WHEN c.points > 0 THEN rank() OVER (ORDER BY c.points DESC) END::integer AS place,
      row_number() OVER (ORDER BY c.points DESC, c.id) AS line
    FROM counted c WHERE c.points > 0 OR c.id = auth.uid()
  )
  SELECT r.id, CASE WHEN COALESCE(r.username, '') ~ '^(user_[0-9a-f]+.*)?$'
      THEN 'Mitglied ' || upper(substr(replace(r.id::text, '-', ''), 1, 4))
      ELSE r.username END,
    r.avatar_url, r.points, r.total,
    (SELECT count(*) FROM public.point_events e
      WHERE e.profile_id = r.id AND e.key LIKE 'achievement:%')::integer,
    r.place, r.id = auth.uid()
  FROM ranked r WHERE (r.line <= 50 AND r.points > 0) OR r.id = auth.uid() ORDER BY r.line
$$;

REVOKE ALL ON FUNCTION public.add_points(text, text, integer, date, text), public.my_points(),
  public.points_board(integer, boolean, text), public.my_world_stats(text),
  public.save_achievement_progress(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_points(text, text, integer, date, text), public.my_points(),
  public.points_board(integer, boolean, text), public.my_world_stats(text),
  public.save_achievement_progress(jsonb) TO authenticated;
