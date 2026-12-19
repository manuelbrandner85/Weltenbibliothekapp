-- v194: Map suggestions, the video an admin chose for a place, and the
-- achievement "Weltreisender" (visited places on all four maps). Idempotent.
--
-- Users write their own suggestions (status 'offen' only); everybody reads
-- approved places. Changing a status or a video is left to the worker
-- (service role, /api/admin/karten): there is no write policy for that.

CREATE TABLE IF NOT EXISTS public.karten_vorschlaege (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  welt text NOT NULL CHECK (welt IN ('materie', 'energie', 'vorhang', 'ursprung')),
  name text NOT NULL CHECK (char_length(btrim(name)) BETWEEN 3 AND 120),
  beschreibung text NOT NULL CHECK (char_length(btrim(beschreibung)) BETWEEN 40 AND 3000),
  quelle text NOT NULL CHECK (quelle ~ '^https://[^\s]+$' AND char_length(quelle) <= 500),
  kategorie text CHECK (kategorie IS NULL OR char_length(kategorie) <= 40),
  lat double precision NOT NULL CHECK (lat BETWEEN -90 AND 90),
  lng double precision NOT NULL CHECK (lng BETWEEN -180 AND 180),
  status text NOT NULL DEFAULT 'offen' CHECK (status IN ('offen', 'freigegeben', 'abgelehnt')),
  von uuid NOT NULL DEFAULT auth.uid() REFERENCES public.profiles(id) ON DELETE CASCADE,
  grund text,
  geprueft_von_name text,
  geprueft_am timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS karten_vorschlaege_status_idx ON public.karten_vorschlaege (status, welt, created_at DESC);
CREATE INDEX IF NOT EXISTS karten_vorschlaege_von_idx ON public.karten_vorschlaege (von, created_at DESC);

ALTER TABLE public.karten_vorschlaege ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.karten_vorschlaege FROM anon, authenticated;
-- Who suggested a place is not shown to others.
GRANT SELECT (id, welt, name, beschreibung, quelle, kategorie, lat, lng, status, grund, created_at)
  ON public.karten_vorschlaege TO anon, authenticated;
GRANT INSERT (welt, name, beschreibung, quelle, kategorie, lat, lng)
  ON public.karten_vorschlaege TO authenticated;

DROP POLICY IF EXISTS karten_vorschlaege_lesen ON public.karten_vorschlaege;
CREATE POLICY karten_vorschlaege_lesen ON public.karten_vorschlaege
  FOR SELECT TO anon, authenticated
  USING (status = 'freigegeben' OR von = auth.uid());

DROP POLICY IF EXISTS karten_vorschlaege_schreiben ON public.karten_vorschlaege;
CREATE POLICY karten_vorschlaege_schreiben ON public.karten_vorschlaege
  FOR INSERT TO authenticated
  WITH CHECK (von = auth.uid() AND status = 'offen');

-- At most five suggestions per person and day, so the list stays readable.
CREATE OR REPLACE FUNCTION public.karten_vorschlag_grenze() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF (SELECT count(*) FROM public.karten_vorschlaege
       WHERE von = NEW.von AND created_at > now() - interval '1 day') >= 5 THEN
    RAISE EXCEPTION 'Heute sind schon fünf Vorschläge eingegangen. Morgen geht es weiter.'
      USING ERRCODE = 'check_violation';
  END IF;
  NEW.status := 'offen';
  NEW.grund := NULL;
  NEW.geprueft_von_name := NULL;
  NEW.geprueft_am := NULL;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS karten_vorschlag_grenze ON public.karten_vorschlaege;
CREATE TRIGGER karten_vorschlag_grenze BEFORE INSERT ON public.karten_vorschlaege
  FOR EACH ROW EXECUTE FUNCTION public.karten_vorschlag_grenze();

-- The video an admin chose for a place instead of the built-in one.
CREATE TABLE IF NOT EXISTS public.karten_video_wahl (
  welt text NOT NULL CHECK (welt IN ('materie', 'energie', 'vorhang', 'ursprung')),
  ort text NOT NULL CHECK (char_length(ort) BETWEEN 2 AND 160),
  video_id text NOT NULL CHECK (video_id ~ '^[A-Za-z0-9_-]{11}$'),
  titel text NOT NULL DEFAULT '',
  kanal text NOT NULL DEFAULT '',
  gesetzt_von_name text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (welt, ort)
);
ALTER TABLE public.karten_video_wahl ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.karten_video_wahl FROM anon, authenticated;
GRANT SELECT (welt, ort, video_id, titel, kanal, updated_at) ON public.karten_video_wahl TO anon, authenticated;
DROP POLICY IF EXISTS karten_video_wahl_lesen ON public.karten_video_wahl;
CREATE POLICY karten_video_wahl_lesen ON public.karten_video_wahl
  FOR SELECT TO anon, authenticated USING (true);

-- add_points as in v190, with the new achievement "weltreisender".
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
      "mini_game_champion":30,"weltreisender":100}'::jsonb ->> p_ref)::integer, 0);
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

REVOKE ALL ON FUNCTION public.add_points(text, text, integer, date, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_points(text, text, integer, date, text) TO authenticated;
