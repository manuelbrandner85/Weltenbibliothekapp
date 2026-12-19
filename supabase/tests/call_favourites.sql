-- Call favourites and the "Nicht stoeren" check (v209).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
-- Stand-ins for the tables of v87 / v106.
CREATE TABLE public.user_push_preferences (
  user_id uuid UNIQUE, legacy_user_id text UNIQUE, disabled_types text[] NOT NULL DEFAULT '{}',
  dnd_until timestamptz, updated_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE public.user_notification_prefs (
  user_id text PRIMARY KEY, quiet_hours_enabled boolean NOT NULL DEFAULT false,
  quiet_start_hour smallint NOT NULL DEFAULT 22, quiet_end_hour smallint NOT NULL DEFAULT 7,
  updated_at timestamptz NOT NULL DEFAULT now());

-- Every step runs twice, as on each release.
\ir ../migrations/20261220_v209_call_favourites_reach.sql
\ir ../migrations/20261220_v209_call_favourites_reach.sql

INSERT INTO auth.users VALUES
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003');

SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000001';
INSERT INTO public.call_favourites (person_id, name) VALUES
  ('00000000-0000-0000-0000-000000000002', 'Mira'),
  ('00000000-0000-0000-0000-000000000003', 'Jonas');
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.call_favourites) = 2, 'own favourites';
  ASSERT (SELECT owner_id FROM public.call_favourites LIMIT 1) = auth.uid(), 'owner is set by the server';
  BEGIN
    INSERT INTO public.call_favourites (owner_id, person_id, name)
      VALUES ('00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000003', 'x');
    ASSERT false, 'nobody writes favourites for someone else';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.call_favourites (person_id, name) VALUES (auth.uid(), 'me');
    ASSERT false, 'not oneself';
  EXCEPTION WHEN check_violation THEN NULL; END;
END $$;

-- Another member sees and changes none of them.
SET test.uid = '00000000-0000-0000-0000-000000000002';
DO $$
DECLARE n int;
BEGIN
  ASSERT (SELECT count(*) FROM public.call_favourites) = 0, 'foreign favourites stay hidden';
  DELETE FROM public.call_favourites;
  UPDATE public.call_favourites SET name = 'y';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000001';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.call_favourites) = 2, 'untouched by others';
  ASSERT (SELECT name FROM public.call_favourites WHERE person_id = '00000000-0000-0000-0000-000000000002') = 'Mira', 'name kept';
END $$;
DELETE FROM public.call_favourites WHERE person_id = '00000000-0000-0000-0000-000000000003';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.call_favourites) = 1, 'own delete works';
END $$;

-- Without a sign-in: nothing.
RESET ROLE;
SET ROLE anon;
DO $$ BEGIN
  PERFORM 1 FROM public.call_favourites;
  ASSERT false, 'anon cannot read';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;

-- At most 60.
RESET ROLE;
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000003';
INSERT INTO public.call_favourites (person_id, name) SELECT gen_random_uuid(), 'p' || n FROM generate_series(1, 60) n;
DO $$ BEGIN
  INSERT INTO public.call_favourites (person_id, name) VALUES (gen_random_uuid(), 'zu viel');
  ASSERT false, 'limit of 60';
EXCEPTION WHEN check_violation THEN NULL; END $$;

-- The quiet check is for the server key only.
DO $$ BEGIN
  PERFORM public.call_target_quiet('00000000-0000-0000-0000-000000000002');
  ASSERT false, 'members cannot ask directly';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
SET test.uid = '';

INSERT INTO public.user_push_preferences (user_id, dnd_until)
  VALUES ('00000000-0000-0000-0000-000000000002', now() + interval '1 hour');
INSERT INTO public.user_notification_prefs (user_id, quiet_hours_enabled, quiet_start_hour, quiet_end_hour)
  VALUES ('00000000-0000-0000-0000-000000000003', true, 22, 7);

SET ROLE service_role;
DO $$ BEGIN
  ASSERT public.call_target_quiet('00000000-0000-0000-0000-000000000002'), 'Nicht stoeren on';
  ASSERT NOT public.call_target_quiet('00000000-0000-0000-0000-000000000002', now() + interval '2 hours'), 'Nicht stoeren over';
  ASSERT NOT public.call_target_quiet('00000000-0000-0000-0000-000000000001'), 'nothing set';
  ASSERT NOT public.call_target_quiet(NULL), 'no person';
  -- Quiet hours 22 to 7, German time (winter: UTC+1).
  ASSERT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 22:30:00+00'), 'night';
  ASSERT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 05:30:00+00'), 'early morning';
  ASSERT NOT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 06:30:00+00'), 'after 7 German time';
  ASSERT NOT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 12:00:00+00'), 'noon';
END $$;
RESET ROLE;
UPDATE public.user_notification_prefs SET quiet_start_hour = 13, quiet_end_hour = 15;
SET ROLE service_role;
DO $$ BEGIN
  ASSERT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 12:30:00+00'), 'midday nap';
  ASSERT NOT public.call_target_quiet('00000000-0000-0000-0000-000000000003', '2026-12-20 14:30:00+00'), 'after the nap';
END $$;
RESET ROLE;
\echo 'call_favourites ok'
