-- Update state per device (v213): one row per account, times kept while
-- nothing changes, no access for the app or guests.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
\ir ../migrations/20260420_v38_update_history.sql
\ir ../migrations/20261220_v213_update_status.sql
\ir ../migrations/20261220_v213_update_status.sql
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

INSERT INTO auth.users VALUES ('00000000-0000-0000-0000-000000000001');

SET ROLE service_role;
SELECT save_update_status('00000000-0000-0000-0000-000000000001', '5.81.0', 100, 7, NULL);
RESET ROLE;
UPDATE update_status SET active_since = now() - interval '2 hours', seen_at = now() - interval '2 hours';

SET ROLE service_role;
SELECT save_update_status('00000000-0000-0000-0000-000000000001', '5.81.0', 100, 7, 8);
RESET ROLE;
DO $$ DECLARE r update_status; BEGIN
  SELECT * INTO r FROM update_status;
  ASSERT (SELECT count(*) FROM update_status) = 1, 'one row per account';
  ASSERT r.active_since < now() - interval '1 hour', 'same build keeps its time';
  ASSERT r.pending_patch = 8 AND r.pending_at IS NOT NULL, 'waiting patch with time';
  ASSERT r.seen_at > now() - interval '1 minute', 'seen now';
END $$;
UPDATE update_status SET pending_at = now() - interval '1 hour';

SET ROLE service_role;
SELECT save_update_status('00000000-0000-0000-0000-000000000001', '5.81.0', 100, 7, 8);
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT pending_at < now() - interval '30 minutes' FROM update_status), 'arrival time stays';
END $$;

SET ROLE service_role;
SELECT save_update_status('00000000-0000-0000-0000-000000000001', '5.81.0', 200, 8, NULL);
RESET ROLE;
DO $$ DECLARE r update_status; BEGIN
  SELECT * INTO r FROM update_status;
  ASSERT r.build_stamp = 200 AND r.pending_patch IS NULL AND r.pending_at IS NULL, 'now active';
  ASSERT r.active_since > now() - interval '1 minute', 'new build, new time';
  ASSERT NOT has_table_privilege('anon', 'update_status', 'SELECT'), 'no guest access';
  ASSERT NOT has_table_privilege('authenticated', 'update_status', 'INSERT'), 'no direct write';
  ASSERT NOT has_function_privilege('authenticated',
    'save_update_status(uuid,text,bigint,int,int)', 'EXECUTE'), 'worker only';
END $$;

DELETE FROM auth.users;
DO $$ BEGIN ASSERT (SELECT count(*) FROM update_status) = 0, 'gone with the account'; END $$;
SELECT 'update status ok' AS result;
