-- Automatic rollout pause (v203): only aged, real, not banned accounts count,
-- once per version; pause only, never touches the minimum version.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY, is_anonymous boolean NOT NULL DEFAULT false);
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text,
  is_banned boolean DEFAULT false, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE public.app_config (platform text PRIMARY KEY, latest_version text,
  min_version text, rollout_percent smallint NOT NULL DEFAULT 100,
  rollout_paused boolean NOT NULL DEFAULT false, rollout_paused_reason text);
CREATE TABLE public.admin_audit_log (id bigint GENERATED ALWAYS AS IDENTITY,
  admin_username text NOT NULL, action text NOT NULL, target_identity text,
  details jsonb DEFAULT '{}'::jsonb, created_at timestamptz NOT NULL DEFAULT now());

-- Every step runs twice, as on each release.
\i supabase/migrations/20261219_v203_update_auto_pause.sql
\i supabase/migrations/20261219_v203_update_auto_pause.sql

CREATE FUNCTION public.t_uid(n int) RETURNS uuid LANGUAGE sql IMMUTABLE AS
  $$ SELECT ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;

-- 1..40: real accounts, 30 days old. 90: fresh. 91: banned. 92: anonymous.
-- 93: account without profile.
INSERT INTO auth.users (id) SELECT t_uid(n) FROM generate_series(1, 40) n;
INSERT INTO auth.users (id) VALUES (t_uid(90)), (t_uid(91)), (t_uid(93));
INSERT INTO auth.users (id, is_anonymous) VALUES (t_uid(92), true);
INSERT INTO public.profiles (id, username, created_at)
  SELECT t_uid(n), 'u' || n, now() - interval '30 days' FROM generate_series(1, 40) n;
INSERT INTO public.profiles (id, username, created_at) VALUES
  (t_uid(90), 'neu', now() - interval '2 days'),
  (t_uid(92), 'anonym', now() - interval '30 days');
INSERT INTO public.profiles (id, username, is_banned, created_at) VALUES
  (t_uid(91), 'gesperrt', true, now() - interval '30 days');
INSERT INTO public.app_config (platform, latest_version, min_version, rollout_percent)
  VALUES ('android', '5.81.1', '5.70.0', 50);

DO $$
DECLARE r jsonb;
BEGIN
  -- Not counted: fresh, banned, anonymous, no profile, unknown account.
  ASSERT update_report_verified(t_uid(90), '5.81.1', 'install_failed') = '{"counted": false}', 'fresh account';
  ASSERT update_report_verified(t_uid(91), '5.81.1', 'install_failed') = '{"counted": false}', 'banned account';
  ASSERT update_report_verified(t_uid(92), '5.81.1', 'install_failed') = '{"counted": false}', 'anonymous sign-in';
  ASSERT update_report_verified(t_uid(93), '5.81.1', 'install_failed') = '{"counted": false}', 'no profile';
  ASSERT update_report_verified(t_uid(99), '5.81.1', 'install_failed') = '{"counted": false}', 'unknown account';
  -- Not counted: other version, outcomes that are not results, bad input.
  ASSERT update_report_verified(t_uid(1), '5.81.0', 'install_failed') = '{"counted": false}', 'old version';
  ASSERT update_report_verified(t_uid(1), '5.81.1', 'permission_missing') = '{"counted": false}', 'not a result';
  ASSERT update_report_verified(t_uid(1), '5.81', 'installed') ? 'error', 'bad version';
  ASSERT (SELECT count(*) FROM update_verified_reports) = 0, 'nothing stored';

  -- 21 installs, then 4 failures: below 5 failures.
  FOR i IN 1..21 LOOP
    ASSERT update_report_verified(t_uid(i), '5.81.1', 'installed') ->> 'counted' = 'true', 'install counted';
  END LOOP;
  FOR i IN 22..25 LOOP
    r := update_report_verified(t_uid(i), '5.81.1', 'download_failed');
    ASSERT r ->> 'paused' = 'false', 'below 5 failures';
  END LOOP;
  -- One report per account and version: a second one is ignored.
  ASSERT update_report_verified(t_uid(22), '5.81.1', 'install_failed') = '{"counted": false}', 'once per account';
  ASSERT update_report_verified(t_uid(1), '5.81.1', 'verify_failed') = '{"counted": false}', 'install then fail';
  -- 5 failures of 26 = 19 %: below 20 %, no pause.
  ASSERT update_report_verified(t_uid(26), '5.81.1', 'verify_failed') ->> 'paused' = 'false', 'below 20 percent';
  ASSERT NOT (SELECT rollout_paused FROM app_config), 'still running';
  -- 6 failures of 27 = 22 %: pause.
  ASSERT update_report_verified(t_uid(27), '5.81.1', 'install_failed') ->> 'paused' = 'true', 'paused';
END $$;

DO $$
DECLARE c record;
BEGIN
  SELECT * INTO c FROM app_config WHERE platform = 'android';
  ASSERT c.rollout_paused, 'rollout paused';
  ASSERT c.rollout_paused_reason = 'Automatisch angehalten: 6 Geräte melden Probleme mit 5.81.1', c.rollout_paused_reason;
  ASSERT c.rollout_paused_by = 'auto', 'who';
  ASSERT c.rollout_paused_at IS NOT NULL, 'when';
  ASSERT c.min_version = '5.70.0', 'minimum version untouched';
  ASSERT c.latest_version = '5.81.1', 'no rollback';
  ASSERT c.rollout_percent = 50, 'cap untouched';
  ASSERT (SELECT count(*) FROM admin_audit_log WHERE action = 'update_rollout_auto_pause'
          AND details ->> 'failed' = '6' AND admin_username = 'Automatik') = 1, 'audit row';
  -- While paused: counted, but no second pause or audit row.
  ASSERT update_report_verified(t_uid(28), '5.81.1', 'install_failed') = '{"counted": true, "paused": false}', 'already paused';
  ASSERT (SELECT count(*) FROM admin_audit_log) = 1, 'one audit row';
END $$;

-- The admin resumes: only reports after that count.
UPDATE app_config SET rollout_paused = false, rollout_paused_reason = NULL,
  rollout_paused_by = NULL, rollout_resumed_at = now() WHERE platform = 'android';

DO $$
BEGIN
  FOR i IN 29..32 LOOP
    ASSERT update_report_verified(t_uid(i), '5.81.1', 'install_failed') ->> 'paused' = 'false', 'old failures not counted again';
  END LOOP;
  ASSERT NOT (SELECT rollout_paused FROM app_config), 'runs after resume';
  ASSERT update_report_verified(t_uid(33), '5.81.1', 'install_failed') ->> 'paused' = 'true', '5 new failures pause again';
  ASSERT (SELECT count(*) FROM admin_audit_log) = 2, 'second audit row';
END $$;

-- Closed for the app: no direct access to the table or the function.
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM count(*) FROM public.update_verified_reports;
    ASSERT false, 'authenticated cannot read';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.update_verified_reports (user_id, to_version, outcome)
      VALUES ('00000000-0000-0000-0000-000000000001', '9.9.9', 'failed');
    ASSERT false, 'authenticated cannot write';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM public.update_report_verified('00000000-0000-0000-0000-000000000034', '5.81.1', 'install_failed');
    ASSERT false, 'authenticated cannot call';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET ROLE anon;
DO $$
BEGIN
  BEGIN
    PERFORM public.update_report_verified('00000000-0000-0000-0000-000000000034', '5.81.1', 'install_failed');
    ASSERT false, 'anon cannot call';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;

DO $$
BEGIN
  ASSERT (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.update_verified_reports'::regclass), 'RLS on';
  ASSERT (SELECT prosecdef FROM pg_proc WHERE proname = 'update_report_verified'), 'security definer';
  ASSERT (SELECT array_to_string(proconfig, ',') FROM pg_proc WHERE proname = 'update_report_verified')
         LIKE '%search_path=public, pg_temp%', 'search_path set';
  ASSERT has_function_privilege('service_role', 'public.update_report_verified(uuid, text, text)', 'EXECUTE'), 'service_role may call';
END $$;

SELECT 'update_pause ok' AS result;
