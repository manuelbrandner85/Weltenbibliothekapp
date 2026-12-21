-- Blocked people and reported comments (v225).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, avatar_url text, auth_uid uuid UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE public.notification_queue (id bigserial PRIMARY KEY, user_id uuid, title text, data jsonb);
CREATE TABLE public.private_rooms (id uuid, name text, world text);
CREATE TABLE public.private_room_members (room_id uuid, profile_id uuid, status text, added_by uuid,
  joined_at timestamptz DEFAULT now());
CREATE TABLE public.calls (id uuid, video boolean, status text, created_by uuid, created_at timestamptz DEFAULT now(),
  answered_at timestamptz, ended_at timestamptz);
CREATE TABLE public.call_members (call_id uuid, profile_id uuid, invited_by uuid, state text,
  invited_at timestamptz DEFAULT now(), joined_at timestamptz, left_at timestamptz, hidden_at timestamptz);
ALTER TABLE public.profiles ADD COLUMN display_name text;
CREATE FUNCTION public.person_label(a text, b text) RETURNS text LANGUAGE sql AS $$ SELECT COALESCE(a, b) $$;

\ir ../migrations/20261220_v225_blocks_and_comment_reports.sql
\ir ../migrations/20261220_v225_blocks_and_comment_reports.sql

CREATE FUNCTION pg_temp.u(n integer) RETURNS uuid LANGUAGE sql IMMUTABLE AS
  $$ SELECT ('00000000-0000-0000-0000-00000000000' || n)::uuid $$;
-- 1 anna; 2 ben bound to the sign-in 3, whose own row has no real name.
INSERT INTO public.profiles (id, username, auth_uid) VALUES
  (pg_temp.u(1), 'Anna', NULL), (pg_temp.u(2), 'Ben', pg_temp.u(3)), (pg_temp.u(3), 'user_00000000', NULL);
INSERT INTO public.private_rooms VALUES (pg_temp.u(7), 'Raum', 'materie');
INSERT INTO public.private_room_members VALUES (pg_temp.u(7), pg_temp.u(1), 'invited', pg_temp.u(2));
-- ben rang twice: once unanswered, once anna took it.
INSERT INTO public.calls (id, video, status, created_by) VALUES
  (pg_temp.u(5), false, 'ended', pg_temp.u(2)), (pg_temp.u(6), false, 'ended', pg_temp.u(2));
INSERT INTO public.call_members (call_id, profile_id, invited_by, state) VALUES
  (pg_temp.u(5), pg_temp.u(2), NULL, 'left'), (pg_temp.u(5), pg_temp.u(1), pg_temp.u(2), 'missed'),
  (pg_temp.u(6), pg_temp.u(2), NULL, 'left'), (pg_temp.u(6), pg_temp.u(1), pg_temp.u(2), 'left');

DO $$
DECLARE r jsonb;
BEGIN
  ASSERT public.person_profile(pg_temp.u(3)) = pg_temp.u(2), 'the named row wins over the device row';
  ASSERT jsonb_array_length(public.private_room_invitations(pg_temp.u(1))) = 1, 'invitation before';
  ASSERT jsonb_array_length(public.call_history(pg_temp.u(1))) = 2, 'calls before';
  -- by the sign-in id a message carries
  r := public.user_block_set(pg_temp.u(1), pg_temp.u(3), NULL, true);
  ASSERT r #>> '{blocks,0,name}' = 'Ben', r::text;
  ASSERT public.private_room_invitations(pg_temp.u(1)) = '[]'::jsonb, 'invitation is hidden';
  ASSERT (SELECT count(*) FROM public.private_room_members) = 1, 'ben still sees it as open';
  ASSERT jsonb_array_length(public.call_history(pg_temp.u(1))) = 1, 'unanswered call is hidden';
  ASSERT jsonb_array_length(public.call_history(pg_temp.u(2))) = 2, 'ben sees both';
  ASSERT public.has_blocked(pg_temp.u(1), pg_temp.u(3)), 'both ids of ben';
  ASSERT public.has_blocked(pg_temp.u(1), pg_temp.u(2)), 'both ids of ben 2';
  ASSERT NOT public.has_blocked(pg_temp.u(2), pg_temp.u(1)), 'only one way';
  ASSERT public.not_blocked_by(pg_temp.u(2), ARRAY[pg_temp.u(1)]) = '[]'::jsonb, 'ben cannot call anna';
  ASSERT public.not_blocked_by(pg_temp.u(1), ARRAY[pg_temp.u(2)]) = jsonb_build_array(pg_temp.u(2)), 'anna can call ben';
  -- notices
  INSERT INTO public.notification_queue (user_id, title, data)
    VALUES (pg_temp.u(1), 'x', jsonb_build_object('from_user_id', pg_temp.u(3)));
  ASSERT (SELECT count(*) FROM public.notification_queue) = 0, 'no notice of a blocked person';
  INSERT INTO public.notification_queue (user_id, title, data) VALUES (pg_temp.u(1), 'x', '{}'),
    (pg_temp.u(2), 'x', jsonb_build_object('from_user_id', pg_temp.u(1))), (NULL, 'x', NULL);
  ASSERT (SELECT count(*) FROM public.notification_queue) = 3, 'other notices arrive';
  -- refusals
  ASSERT public.user_block_set(pg_temp.u(1), NULL, 'anna', true) ? 'error', 'not yourself';
  ASSERT public.user_block_set(pg_temp.u(1), NULL, 'Niemand', true) ? 'error', 'unknown';
  ASSERT public.user_block_set(pg_temp.u(1), NULL, 'ben', false) = '{"blocks": []}'::jsonb, 'unblock by name';
  -- one open report per person and comment
  INSERT INTO public.reported_comments (comment_id, reporter_id) VALUES (pg_temp.u(8), 'a');
  BEGIN
    INSERT INTO public.reported_comments (comment_id, reporter_id) VALUES (pg_temp.u(8), 'a');
    ASSERT false, 'twice';
  EXCEPTION WHEN unique_violation THEN NULL; END;
  ASSERT NOT has_table_privilege('authenticated', 'public.user_blocks', 'SELECT'), 'closed';
  ASSERT NOT has_table_privilege('anon', 'public.reported_comments', 'SELECT'), 'closed 2';
  ASSERT NOT has_function_privilege('authenticated', 'public.user_block_list(uuid)', 'EXECUTE'), 'closed 3';
END $$;
SELECT 'blocks ok';
