-- Private calls (v191 to v250): a call that never ended properly can be
-- removed, frees its people and does not touch a call that is going on.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE profiles (id uuid PRIMARY KEY, username text, display_name text, avatar_url text, is_banned boolean);
CREATE FUNCTION public.member_blocked(uuid, boolean) RETURNS boolean LANGUAGE sql AS $$ SELECT false $$;
CREATE FUNCTION pg_temp.u(n int) RETURNS uuid LANGUAGE sql AS
  $$ SELECT ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;
INSERT INTO profiles (id, username) SELECT pg_temp.u(n), 'P' || n FROM generate_series(1, 4) n;

\ir ../migrations/20261219_v191_private_calls.sql
\ir ../migrations/20261219_v201_call_forget_all.sql
\ir ../migrations/20261221_v250_calls_that_never_ended.sql
\ir ../migrations/20261221_v250_calls_that_never_ended.sql

DO $$
DECLARE c uuid;
BEGIN
  -- 1 rings 2, then the app of 1 dies. A day later both can remove the call.
  c := (call_start(pg_temp.u(1), ARRAY[pg_temp.u(2)], false) ->> 'id')::uuid;
  ASSERT NOT call_forget(pg_temp.u(2), c), 'a phone that rings now keeps the call';
  ASSERT NOT call_forget(pg_temp.u(1), c), 'the caller is in it right now';
  UPDATE call_members SET invited_at = now() - interval '1 day', joined_at = joined_at - interval '1 day' WHERE call_id = c;
  ASSERT (SELECT status FROM calls WHERE id = c) = 'ringing', 'stuck as before';
  ASSERT call_forget(pg_temp.u(2), c), 'the missed call can be removed';
  ASSERT (SELECT status FROM calls WHERE id = c) = 'ended', 'and is closed';
  ASSERT jsonb_array_length(call_history(pg_temp.u(2))) = 0, 'gone from this list';
  ASSERT jsonb_array_length(call_history(pg_temp.u(1))) = 1, 'the caller keeps the line';
  ASSERT call_forget_all(pg_temp.u(1)) = 1, 'the caller can empty the list';
  ASSERT NOT EXISTS (SELECT 1 FROM calls WHERE id = c), 'nobody lists it: gone';

  -- 1 and 2 talked, both apps died: 3 must not hear "busy".
  c := (call_start(pg_temp.u(1), ARRAY[pg_temp.u(2)], false) ->> 'id')::uuid;
  PERFORM call_answer(pg_temp.u(2), c, 'accept');
  PERFORM call_start(pg_temp.u(3), ARRAY[pg_temp.u(2)], false);
  ASSERT (SELECT count(*) FROM call_members WHERE state = 'busy' AND profile_id = pg_temp.u(2)) = 1, 'busy while they talk';
  UPDATE call_members SET invited_at = now() - interval '2 hours', joined_at = now() - interval '2 hours',
    seen_at = now() - interval '40 minutes' WHERE call_id = c;
  ASSERT call_tidy_people(ARRAY[pg_temp.u(2)]) = 1, 'one open call looked at';
  ASSERT (SELECT status FROM calls WHERE id = c) = 'ended', 'the dead call is closed';
  ASSERT (SELECT ended_at FROM calls WHERE id = c) < now() - interval '30 minutes', 'ended when last seen';
  DELETE FROM calls;
  ASSERT EXISTS (SELECT 1 FROM jsonb_array_elements(
      call_start(pg_temp.u(3), ARRAY[pg_temp.u(2)], false) -> 'members') m
    WHERE m ->> 'state' = 'ringing'), 'the phone rings again';
  DELETE FROM calls;

  -- A long talk goes on: the apps report in.
  c := (call_start(pg_temp.u(1), ARRAY[pg_temp.u(2)], false) ->> 'id')::uuid;
  PERFORM call_answer(pg_temp.u(2), c, 'accept');
  UPDATE call_members SET joined_at = now() - interval '3 hours', invited_at = now() - interval '3 hours' WHERE call_id = c;
  -- Both ask in the same moment; the first must not end it for the second.
  UPDATE call_members SET seen_at = now() - interval '2 seconds' WHERE call_id = c;
  ASSERT call_state(pg_temp.u(1), c) ->> 'status' = 'active', 'still going';
  ASSERT NOT call_forget(pg_temp.u(1), c), 'a running call stays in the list';
  ASSERT (SELECT count(*) FROM call_members WHERE call_id = c AND state IN ('calling', 'accepted')) = 2, 'both still in';
  DELETE FROM calls;

  -- Three people: whoever hung up removes the call while the others talk on.
  -- It still counts as a call of three, and calling again brings it back.
  c := (call_start(pg_temp.u(1), ARRAY[pg_temp.u(2), pg_temp.u(3)], false) ->> 'id')::uuid;
  PERFORM call_answer(pg_temp.u(2), c, 'accept');
  PERFORM call_answer(pg_temp.u(3), c, 'accept');
  ASSERT NOT call_forget(pg_temp.u(3), c), 'just picked up: still in it';
  UPDATE call_members SET state = 'left', left_at = now() WHERE call_id = c AND profile_id = pg_temp.u(3);
  ASSERT call_forget(pg_temp.u(3), c), 'hung up: may remove it';
  ASSERT NOT call_forget(pg_temp.u(3), c), 'only once';
  ASSERT jsonb_array_length(call_view(pg_temp.u(1), c) -> 'members') = 3, 'still a call of three';
  ASSERT (SELECT status FROM calls WHERE id = c) = 'active', 'the others talk on';
  UPDATE call_members SET seen_at = now() - interval '2 hours' WHERE call_id = c AND profile_id = pg_temp.u(3);
  PERFORM call_invite(pg_temp.u(1), c, ARRAY[pg_temp.u(3)]);
  ASSERT jsonb_array_length(call_history(pg_temp.u(3))) = 1, 'called again: back in the list';
  PERFORM call_answer(pg_temp.u(3), c, 'accept');
  ASSERT (SELECT state FROM call_members WHERE call_id = c AND profile_id = pg_temp.u(3)) = 'accepted',
    'an old sign of life does not throw anybody out';
  DELETE FROM calls;
END $$;

DO $$ BEGIN
  ASSERT NOT has_function_privilege('authenticated', 'public.call_tidy_people(uuid[])', 'EXECUTE'), 'only the server';
  ASSERT NOT has_function_privilege('anon', 'public.call_forget(uuid, uuid)', 'EXECUTE'), 'only the server';
END $$;
SELECT 'calls ok';
