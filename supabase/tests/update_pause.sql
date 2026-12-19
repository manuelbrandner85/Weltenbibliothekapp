-- Automatic rollout pause (v203): only real, confirmed, aged, not banned
-- accounts that the server offered the version count, once per version;
-- the threshold grows with the cohort; pause only, minimum version untouched.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY, is_anonymous boolean NOT NULL DEFAULT false,
  email_confirmed_at timestamptz DEFAULT now() - interval '30 days',
  created_at timestamptz NOT NULL DEFAULT now() - interval '30 days', banned_until timestamptz);
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, role text DEFAULT 'user',
  is_banned boolean DEFAULT false, shadow_banned boolean DEFAULT false, muted_until timestamptz,
  legacy_user_id text, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE public.app_config (platform text PRIMARY KEY, latest_version text,
  min_version text, rollout_percent smallint NOT NULL DEFAULT 100,
  rollout_paused boolean NOT NULL DEFAULT false, rollout_paused_reason text, update_manifest text);
CREATE TABLE public.admin_audit_log (id bigint GENERATED ALWAYS AS IDENTITY,
  admin_username text NOT NULL, action text NOT NULL, target_identity text,
  details jsonb DEFAULT '{}'::jsonb, created_at timestamptz NOT NULL DEFAULT now());

-- Every step runs twice, as on each release.
\i supabase/migrations/20261219_v203_update_auto_pause.sql
\i supabase/migrations/20261219_v203_update_auto_pause.sql
-- Trigger of v145, now with the function of v203.
CREATE TRIGGER zz_keep_managed_columns BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.keep_managed_profile_columns();

CREATE FUNCTION public.t_uid(n int) RETURNS uuid LANGUAGE sql IMMUTABLE AS
  $$ SELECT ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;

-- 1..300: real accounts, 30 days old. 900: fresh (auth.users). 901: banned.
-- 902: anonymous. 903: not confirmed. 904: no profile. 905: banned_until.
-- 906: fresh account whose profile claims to be old.
INSERT INTO auth.users (id) SELECT t_uid(n) FROM generate_series(1, 300) n;
INSERT INTO auth.users (id) VALUES (t_uid(901)), (t_uid(904));
INSERT INTO auth.users (id, created_at) VALUES (t_uid(900), now() - interval '2 days'),
  (t_uid(906), now() - interval '1 day');
INSERT INTO auth.users (id, is_anonymous, email_confirmed_at) VALUES (t_uid(902), true, NULL);
INSERT INTO auth.users (id, email_confirmed_at) VALUES (t_uid(903), NULL);
INSERT INTO auth.users (id, banned_until) VALUES (t_uid(905), now() + interval '10 days');
INSERT INTO public.profiles (id, username, created_at)
  SELECT t_uid(n), 'u' || n, now() - interval '30 days'
  FROM (SELECT generate_series(1, 300) AS n UNION ALL SELECT unnest(ARRAY[900, 902, 903, 905, 906])) s;
INSERT INTO public.profiles (id, username, is_banned) VALUES (t_uid(901), 'gesperrt', true);
INSERT INTO public.app_config (platform, latest_version, min_version, rollout_percent)
  VALUES ('android', '5.81.1', '5.70.0', 100);

-- Who may be offered at all.
DO $$
DECLARE i int;
BEGIN
  FOREACH i IN ARRAY ARRAY[900, 901, 902, 903, 904, 905, 906, 999] LOOP
    ASSERT update_offer_verified(t_uid(i), '5.80.0', '5.81.1') = '{"offered": false}', 'not qualified: ' || i;
  END LOOP;
  ASSERT update_offer_verified(t_uid(1), '5.80.0', '5.81.0') = '{"offered": false}', 'not the current version';
  ASSERT update_offer_verified(t_uid(1), '5.81.1', '5.81.1') = '{"offered": false}', 'already on it';
  ASSERT update_offer_verified(t_uid(1), 'x', '5.81.1') ? 'error', 'bad version';
  -- No offer yet: a report does not count.
  ASSERT update_report_verified(t_uid(1), '5.81.1', 'installed') = '{"counted": false}', 'not offered';
  -- Offer accounts 1..40 (rollout at 100 %).
  FOR i IN 1..40 LOOP
    ASSERT update_offer_verified(t_uid(i), '5.80.0', '5.81.1') = '{"offered": true}', 'offered ' || i;
  END LOOP;
  ASSERT update_offer_verified(t_uid(1), '5.80.0', '5.81.1') = '{"offered": true}', 'offered twice is fine';
  ASSERT (SELECT count(*) FROM update_offers) = 40, 'one offer per account';
  -- An offer and a report in the same moment do not count.
  ASSERT update_report_verified(t_uid(40), '5.81.1', 'installed') = '{"counted": false}', 'offer must come first';
END $$;

DO $$
DECLARE r jsonb;
BEGIN
  ASSERT update_report_verified(t_uid(900), '5.81.1', 'install_failed') = '{"counted": false}', 'fresh account';
  ASSERT update_report_verified(t_uid(906), '5.81.1', 'install_failed') = '{"counted": false}', 'profile age is not used';
  ASSERT update_report_verified(t_uid(1), '5.81.0', 'install_failed') = '{"counted": false}', 'old version';
  ASSERT update_report_verified(t_uid(1), '5.81.1', 'permission_missing') = '{"counted": false}', 'not a result';
  ASSERT update_report_verified(t_uid(1), '5.81', 'installed') ? 'error', 'bad version';
  ASSERT (SELECT count(*) FROM update_verified_reports) = 0, 'nothing stored';

  -- Cohort of 40: 5 failures needed. 21 installs, then 4 failures.
  FOR i IN 1..21 LOOP
    ASSERT update_report_verified(t_uid(i), '5.81.1', 'installed') ->> 'counted' = 'true', 'install counted';
  END LOOP;
  FOR i IN 22..25 LOOP
    r := update_report_verified(t_uid(i), '5.81.1', 'download_failed');
    ASSERT r ->> 'paused' = 'false', 'below 5 failures';
  END LOOP;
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
  ASSERT c.rollout_percent = 100, 'cap untouched';
  ASSERT (SELECT count(*) FROM admin_audit_log WHERE action = 'update_rollout_auto_pause'
          AND details ->> 'failed' = '6' AND details ->> 'offered' = '40'
          AND admin_username = 'Automatik') = 1, 'audit row';
  ASSERT update_report_verified(t_uid(28), '5.81.1', 'install_failed') = '{"counted": true, "paused": false}', 'already paused';
  ASSERT (SELECT count(*) FROM admin_audit_log) = 1, 'one audit row';
  -- While paused nothing new is offered.
  ASSERT update_offer_verified(t_uid(41), '5.80.0', '5.81.1') = '{"offered": false}', 'paused: no offer';
  -- A forced update (below the minimum version) is still offered, marked forced.
  ASSERT update_offer_verified(t_uid(299), '5.60.0', '5.81.1') = '{"offered": true}', 'forced';
  ASSERT (SELECT forced FROM update_offers WHERE user_id = t_uid(299)), 'marked forced';
END $$;

-- A forced offer (the device claims an old version) never counts.
DO $$
BEGIN
  ASSERT update_report_verified(t_uid(299), '5.81.1', 'install_failed') = '{"counted": false}', 'forced offer not counted';
END $$;

-- The admin resumes: only reports after that count.
UPDATE app_config SET rollout_paused = false, rollout_paused_reason = NULL,
  rollout_paused_by = NULL, rollout_resumed_at = now() WHERE platform = 'android';
-- The cohort grows to 300 accounts: 2 % = 6 failures needed.
DO $$
BEGIN
  FOR i IN 41..300 LOOP
    PERFORM update_offer_verified(t_uid(i), '5.80.0', '5.81.1');
  END LOOP;
  ASSERT (SELECT count(*) FROM update_offers WHERE to_version = '5.81.1') = 300, 'cohort';
  ASSERT NOT (SELECT forced FROM update_offers WHERE user_id = t_uid(299) AND to_version = '5.81.1'),
    'a staged offer replaces the forced one';
END $$;

DO $$
BEGIN
  FOR i IN 41..45 LOOP
    ASSERT update_report_verified(t_uid(i), '5.81.1', 'install_failed') ->> 'paused' = 'false', '5 of 6 needed';
  END LOOP;
  ASSERT NOT (SELECT rollout_paused FROM app_config), 'runs after resume';
  ASSERT update_report_verified(t_uid(46), '5.81.1', 'install_failed') ->> 'paused' = 'true', '6 new failures pause again';
  ASSERT (SELECT count(*) FROM admin_audit_log) = 2, 'second audit row';
  ASSERT (SELECT details ->> 'needed' FROM admin_audit_log ORDER BY id DESC LIMIT 1) = '6', 'needed grows';
END $$;

-- Stages: the bucket comes from the account id. 5 % in the first 6 hours.
UPDATE app_config SET latest_version = '5.82.0', rollout_paused = false,
  update_manifest = json_build_object('releasedAt', now())::text WHERE platform = 'android';
DO $$
DECLARE n_in int := 0;
BEGIN
  FOR i IN 1..300 LOOP
    ASSERT update_account_bucket(t_uid(i)) BETWEEN 0 AND 99, 'bucket range';
    ASSERT (update_offer_verified(t_uid(i), '5.81.1', '5.82.0') ->> 'offered')::boolean
           = (update_account_bucket(t_uid(i)) < 5), 'stage 5 % for ' || i;
    IF update_account_bucket(t_uid(i)) < 5 THEN n_in := n_in + 1; END IF;
  END LOOP;
  ASSERT n_in BETWEEN 1 AND 60, 'some, not all, in the first stage: ' || n_in;
END $$;
-- Cap 0 %: nobody, unless forced. Account k was not in the first stage.
UPDATE app_config SET rollout_percent = 0, update_manifest = NULL WHERE platform = 'android';
CREATE TABLE t_pick AS SELECT min(n) AS n FROM generate_series(1, 300) n
  WHERE update_account_bucket(t_uid(n)) >= 5;
DO $$
DECLARE k uuid := t_uid((SELECT n FROM t_pick));
BEGIN
  ASSERT update_offer_verified(k, '5.81.1', '5.82.0') = '{"offered": false}', 'cap 0';
  ASSERT update_offer_verified(k, '5.60.0', '5.82.0') = '{"offered": true}', 'forced despite cap';
  ASSERT (SELECT forced FROM update_offers WHERE user_id = k AND to_version = '5.82.0'), 'forced row';
END $$;
-- Forced accounts are neither counted nor part of the cohort.
DO $$
DECLARE k uuid := t_uid((SELECT n FROM t_pick));
BEGIN
  ASSERT update_report_verified(k, '5.82.0', 'install_failed') = '{"counted": false}', 'forced: no report';
END $$;

-- profiles.created_at cannot be changed by the app.
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
SET ROLE authenticated;
UPDATE public.profiles SET created_at = '2000-01-01' WHERE id = '00000000-0000-0000-0000-000000000906';
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT created_at FROM profiles WHERE id = t_uid(906)) > now() - interval '31 days', 'created_at kept';
END $$;

-- Closed for the app: no direct access to the tables or the functions.
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM count(*) FROM public.update_verified_reports;
    ASSERT false, 'authenticated cannot read reports';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM count(*) FROM public.update_offers;
    ASSERT false, 'authenticated cannot read offers';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.update_offers (user_id, to_version)
      VALUES ('00000000-0000-0000-0000-000000000001', '9.9.9');
    ASSERT false, 'authenticated cannot write offers';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM public.update_report_verified('00000000-0000-0000-0000-000000000050', '5.82.0', 'install_failed');
    ASSERT false, 'authenticated cannot call report';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM public.update_offer_verified('00000000-0000-0000-0000-000000000050', '5.81.1', '5.82.0');
    ASSERT false, 'authenticated cannot call offer';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET ROLE anon;
DO $$
BEGIN
  BEGIN
    PERFORM public.update_report_verified('00000000-0000-0000-0000-000000000050', '5.82.0', 'install_failed');
    ASSERT false, 'anon cannot call';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;

DO $$
BEGIN
  ASSERT (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.update_verified_reports'::regclass), 'RLS reports';
  ASSERT (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.update_offers'::regclass), 'RLS offers';
  ASSERT (SELECT bool_and(prosecdef) FROM pg_proc WHERE proname IN
          ('update_report_verified', 'update_offer_verified', 'update_account_qualifies')), 'security definer';
  ASSERT (SELECT bool_and(array_to_string(proconfig, ',') LIKE '%search_path=public, pg_temp%') FROM pg_proc
          WHERE proname IN ('update_report_verified', 'update_offer_verified', 'update_account_qualifies')), 'search_path set';
  ASSERT has_function_privilege('service_role', 'public.update_report_verified(uuid, text, text)', 'EXECUTE'), 'service_role report';
  ASSERT has_function_privilege('service_role', 'public.update_offer_verified(uuid, text, text)', 'EXECUTE'), 'service_role offer';
END $$;

SELECT 'update_pause ok' AS result;
