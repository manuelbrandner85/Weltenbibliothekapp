-- Laeuft in GitHub Actions gegen eine leere Test-Datenbank.
\set ON_ERROR_STOP on
-- Roles belong to the whole server, an earlier test may have made them.
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO authenticated;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, avatar_url text,
  xp integer NOT NULL DEFAULT 0, is_banned boolean, shadow_banned boolean);
CREATE TABLE public.followers (follower_id uuid, following_id uuid);
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
\ir ../migrations/20261208_v148_points.sql
\ir ../migrations/20261208_v148_points.sql
INSERT INTO profiles (id, username) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna'),
  ('00000000-0000-0000-0000-0000000000b2', 'user_0123456789abcdef0123456789abcdef'),
  ('00000000-0000-0000-0000-0000000000c3', 'Cem');
INSERT INTO followers VALUES
  ('00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000c3');

SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DO $$ DECLARE i integer; BEGIN
  ASSERT add_points('activity', 'daily_login', 10) = '{"added":10,"total":10}', 'erster Besuch';
  ASSERT add_points('activity', 'daily_login', 10) = '{"added":0,"total":10}', 'nur einmal am Tag';
  ASSERT add_points('achievement', 'streak_7', 9999) ->> 'added' = '100', 'Wert kommt vom Server';
  ASSERT add_points('achievement', 'streak_7', 1) ->> 'added' = '0', 'Erfolg nur einmal';
  ASSERT add_points('achievement', 'erfunden', 500) ->> 'added' = '0', 'unbekannter Erfolg';
  ASSERT add_points('start', 'app', 90000) ->> 'added' = '2000', 'Uebernahme begrenzt';
  FOR i IN 1..40 LOOP PERFORM add_points('activity', 'x' || i, 20); END LOOP;
  ASSERT my_points() ->> 'total' = '2400', 'hoechstens 300 am Tag';
  ASSERT my_points() -> 'achievements' = '["streak_7"]', 'Erfolge kommen zurueck';
  UPDATE profiles SET xp = 999999;
  ASSERT (SELECT max(xp) FROM profiles) = 2400, 'niemand schreibt sich selbst Punkte';
  ASSERT (SELECT points FROM points_board(7)) = 400, 'Uebernahme zaehlt nicht zur Woche';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
SELECT add_points('activity', 'daily_login', 10);
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
SELECT add_points('activity', 'daily_login', 10);
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DO $$ BEGIN
  ASSERT (SELECT string_agg(name || place, ',' ORDER BY place, name) FROM points_board())
    = 'Anna1,Cem2,Neues Mitglied2', 'Reihenfolge';
  ASSERT (SELECT count(*) FROM points_board(NULL, true)) = 2, 'nur gefolgte Personen';
END $$;
RESET ROLE;
UPDATE profiles SET is_banned = true WHERE username = 'Cem';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM points_board()) = 2, 'gesperrte Personen fehlen';
  BEGIN
    PERFORM 1 FROM point_events;
    RAISE EXCEPTION 'Tabelle offen lesbar';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
