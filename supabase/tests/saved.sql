-- What a person saved moves along with the account (v227).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY);

\ir ../migrations/20261220_v227_saved_with_account.sql
\ir ../migrations/20261220_v227_saved_with_account.sql

INSERT INTO public.profiles VALUES ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002');

DO $$
DECLARE
  me uuid := '00000000-0000-0000-0000-000000000001';
  other uuid := '00000000-0000-0000-0000-000000000002';
  t0 bigint := floor(extract(epoch FROM now()) * 1000) - 100000;
  r jsonb;
  c bigint;
BEGIN
  -- nothing is kept before the person said yes
  r := public.saved_sync(me, 0, 0, jsonb_build_array(jsonb_build_object('k', 'merken', 'i', 'a', 'd', '{"n":1}'::jsonb, 't', t0)));
  ASSERT r ->> 'on' IS NULL, r::text;
  ASSERT (SELECT count(*) FROM public.user_saved_entries) = 0, 'empty before the yes';
  -- yes: the phone starts at the beginning once, then sends
  r := public.saved_sync(me, 0, 0, '[]', true);
  ASSERT (r ->> 'reset')::boolean AND (r ->> 'epoch')::int = 1, r::text;
  r := public.saved_sync(me, 1, 0, jsonb_build_array(
    jsonb_build_object('k', 'merken', 'i', 'a', 'd', '{"n":1}'::jsonb, 't', t0),
    jsonb_build_object('k', 'karte', 'i', 'b', 'd', '{"n":2}'::jsonb, 't', t0)));
  ASSERT jsonb_array_length(r -> 'entries') = 2, r::text;
  c := (r ->> 'cursor')::bigint;
  -- the newest change wins, an older one gets the newer back
  r := public.saved_sync(me, 1, c, jsonb_build_array(
    jsonb_build_object('k', 'merken', 'i', 'a', 'd', '{"n":9}'::jsonb, 't', t0 + 1000)));
  ASSERT r #>> '{entries,0,d,n}' = '9', r::text;
  r := public.saved_sync(me, 1, (r ->> 'cursor')::bigint, jsonb_build_array(
    jsonb_build_object('k', 'merken', 'i', 'a', 'd', '{"n":5}'::jsonb, 't', t0)));
  ASSERT r #>> '{entries,0,d,n}' = '9', r::text;
  -- deleting stays deleted
  r := public.saved_sync(me, 1, (r ->> 'cursor')::bigint, jsonb_build_array(
    jsonb_build_object('k', 'merken', 'i', 'a', 'x', true, 't', t0 + 2000)));
  ASSERT (r #>> '{entries,0,x}')::boolean, r::text;
  r := public.saved_sync(me, 1, (r ->> 'cursor')::bigint, jsonb_build_array(
    jsonb_build_object('k', 'merken', 'i', 'a', 'd', '{"n":1}'::jsonb, 't', t0)));
  ASSERT (r #>> '{entries,0,x}')::boolean, 'an old phone does not bring it back';
  -- a clock that runs ahead counts as now
  PERFORM public.saved_sync(me, 1, 0, jsonb_build_array(
    jsonb_build_object('k', 'tresor', 'i', 'z', 'd', '{}'::jsonb, 't', t0 + 90000000000)));
  ASSERT (SELECT changed_at <= now() FROM public.user_saved_entries WHERE entry_id = 'z'), 'clock';
  -- pages
  r := public.saved_sync(me, 1, 0, '[]', false, 1);
  ASSERT (r ->> 'more')::boolean AND jsonb_array_length(r -> 'entries') = 1, r::text;
  -- another account sees nothing of it
  r := public.saved_sync(other, 0, 0, '[]', true);
  r := public.saved_sync(other, 1, 0, '[]');
  ASSERT r -> 'entries' = '[]'::jsonb, r::text;
  -- off empties the store, and other phones notice
  ASSERT public.saved_clear(me) = 3, 'three rows gone';
  ASSERT public.saved_sync(me, 1, 0, '[]') ->> 'on' = 'false', 'off';
  r := public.saved_sync(me, 1, 0, '[]', true);
  ASSERT (r ->> 'reset')::boolean AND (r ->> 'epoch')::int = 2, r::text;
  -- the account takes everything with it
  DELETE FROM public.profiles WHERE id = me;
  ASSERT NOT EXISTS (SELECT 1 FROM public.user_saved_state WHERE profile_id = me), 'cascade';
  ASSERT NOT has_table_privilege('authenticated', 'public.user_saved_entries', 'SELECT'), 'closed';
  ASSERT NOT has_function_privilege('authenticated', 'public.saved_clear(uuid)', 'EXECUTE'), 'closed 2';
END $$;
SELECT 'saved ok';
