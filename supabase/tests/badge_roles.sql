-- Role badges (v207): team roles by profile id or bound sign-in, nothing else.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, role text, auth_uid uuid);
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
-- Like production after v205: anon may not read auth_uid at all.
REVOKE ALL ON public.profiles FROM anon, authenticated;
GRANT SELECT (id, username, role) ON public.profiles TO anon, authenticated;
CREATE POLICY profiles_read ON public.profiles FOR SELECT USING (true);

-- Every step runs twice, as on each release.
\ir ../migrations/20261219_v207_badge_roles.sql
\ir ../migrations/20261219_v207_badge_roles.sql

INSERT INTO public.profiles VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Weltenbibliothek', 'root_admin', NULL),
  -- Older row with a random id, bound to the sign-in ...b2.
  ('00000000-0000-0000-0000-0000000000f1', 'Alt-Admin', ' Admin ', '00000000-0000-0000-0000-0000000000b2'),
  ('00000000-0000-0000-0000-0000000000c3', 'Mod', 'Moderator', NULL),
  ('00000000-0000-0000-0000-0000000000d4', 'Redaktion', 'content-editor', NULL),
  ('00000000-0000-0000-0000-0000000000e5', 'Lena', 'user', NULL),
  ('00000000-0000-0000-0000-0000000000e6', 'Odd', 'administrator', NULL),
  ('00000000-0000-0000-0000-0000000000e7', 'Leer', NULL, NULL);

SET ROLE anon;
DO $$
DECLARE got jsonb;
BEGIN
  SELECT jsonb_object_agg(id::text, role) INTO got FROM public.badge_roles(ARRAY[
    '00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000b2',
    '00000000-0000-0000-0000-0000000000c3', '00000000-0000-0000-0000-0000000000d4',
    '00000000-0000-0000-0000-0000000000e5', '00000000-0000-0000-0000-0000000000e6',
    '00000000-0000-0000-0000-0000000000e7', '00000000-0000-0000-0000-0000000000ff']::uuid[]);
  IF got <> jsonb_build_object(
      '00000000-0000-0000-0000-0000000000a1', 'root_admin',
      '00000000-0000-0000-0000-0000000000b2', 'admin',
      '00000000-0000-0000-0000-0000000000c3', 'moderator',
      '00000000-0000-0000-0000-0000000000d4', 'content_editor') THEN
    RAISE EXCEPTION 'badge_roles returned %', got;
  END IF;
  -- The random id of the bound row itself answers too, but never its auth_uid.
  IF (SELECT count(*) FROM public.badge_roles(ARRAY['00000000-0000-0000-0000-0000000000f1']::uuid[])) <> 1 THEN
    RAISE EXCEPTION 'profile id of a bound row not found';
  END IF;
  IF (SELECT count(*) FROM public.badge_roles(NULL)) <> 0 THEN
    RAISE EXCEPTION 'NULL list must answer nothing';
  END IF;
  -- At most 200 ids are looked at.
  IF (SELECT count(*) FROM public.badge_roles(
        array_fill('00000000-0000-0000-0000-0000000000ff'::uuid, ARRAY[250])
        || '00000000-0000-0000-0000-0000000000a1'::uuid)) <> 0 THEN
    RAISE EXCEPTION 'more than 200 ids were looked at';
  END IF;
  -- anon still cannot read auth_uid directly.
  BEGIN
    PERFORM auth_uid FROM public.profiles LIMIT 1;
    RAISE EXCEPTION 'anon could read auth_uid';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
RESET ROLE;
SELECT 'badge_roles ok';
