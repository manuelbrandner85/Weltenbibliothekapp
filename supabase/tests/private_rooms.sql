-- Private rooms (v197, v214): who may delete, moderate and enter.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY, username text, avatar_url text, role text, auth_uid uuid,
  is_banned boolean DEFAULT false, muted boolean DEFAULT false);
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
LANGUAGE sql STABLE AS $$ SELECT COALESCE((SELECT p.muted FROM public.profiles p WHERE p.id = member), false) $$;
CREATE TABLE public.admin_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), admin_username text NOT NULL, action text NOT NULL,
  target_identity text, target_username text, room_name text, world text,
  details jsonb DEFAULT '{}'::jsonb, created_at timestamptz NOT NULL DEFAULT now());
CREATE PUBLICATION supabase_realtime;

\ir ../migrations/20261219_v197_private_chat_rooms.sql
\ir ../migrations/20261220_v214_private_room_rights.sql
\ir ../migrations/20261220_v214_private_room_rights.sql

-- 1 owner, 2 and 3 members, 4 outsider, 5 a moderator of the whole app,
-- 8 main admin bound to sign-in 9, 9 the nameless row of that sign-in.
INSERT INTO public.profiles (id, username, role, auth_uid) VALUES
  ('00000000-0000-0000-0000-000000000001', 'anna', 'user', NULL),
  ('00000000-0000-0000-0000-000000000002', 'ben', 'user', NULL),
  ('00000000-0000-0000-0000-000000000003', 'clara', 'user', NULL),
  ('00000000-0000-0000-0000-000000000004', 'david', 'user', NULL),
  ('00000000-0000-0000-0000-000000000005', 'eva', 'moderator', NULL),
  ('00000000-0000-0000-0000-000000000008', 'leitung', 'root_admin', '00000000-0000-0000-0000-000000000009'),
  ('00000000-0000-0000-0000-000000000009', NULL, 'user', NULL);

CREATE FUNCTION pg_temp.u(n integer) RETURNS uuid LANGUAGE sql IMMUTABLE AS
  $$ SELECT ('00000000-0000-0000-0000-00000000000' || n)::uuid $$;
CREATE FUNCTION pg_temp.new_room() RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE r uuid;
BEGIN
  r := (public.private_room_create(pg_temp.u(1), 'Lesekreis', 'materie', ARRAY[pg_temp.u(2), pg_temp.u(3)]) #>> '{room,id}')::uuid;
  PERFORM public.private_room_respond(pg_temp.u(2), r, true);
  PERFORM public.private_room_respond(pg_temp.u(3), r, true);
  UPDATE public.private_room_members SET joined_at = now() + interval '1 minute'
   WHERE room_id = r AND profile_id = pg_temp.u(3);
  RETURN r;
END $$;

DO $$
DECLARE
  r uuid := pg_temp.new_room();
  m1 uuid; m2 uuid; m3 uuid; m4 uuid; v jsonb;
BEGIN
  -- levels
  ASSERT public.private_room_level(pg_temp.u(1), r) = 'owner', 'owner';
  ASSERT public.private_room_level(pg_temp.u(2), r) = 'member', 'member';
  ASSERT public.private_room_level(pg_temp.u(4), r) IS NULL, 'outsider';
  ASSERT public.private_room_level(pg_temp.u(5), r) IS NULL, 'app moderators have no rights in private rooms';
  ASSERT public.private_room_level(pg_temp.u(8), r) = 'root', 'main admin';
  ASSERT public.private_room_level(pg_temp.u(8), gen_random_uuid()) IS NULL, 'no such room';

  -- messages
  m1 := (public.private_room_send(pg_temp.u(1), r, 'von anna', 'text', NULL, NULL) #>> '{message,id}')::uuid;
  m2 := (public.private_room_send(pg_temp.u(2), r, 'von ben', 'text', NULL, NULL) #>> '{message,id}')::uuid;
  m3 := (public.private_room_send(pg_temp.u(3), r, 'von clara', 'text', NULL, NULL) #>> '{message,id}')::uuid;
  ASSERT public.private_room_send(pg_temp.u(4), r, 'x', 'text', NULL, NULL) ? 'error', 'outsider cannot write';
  ASSERT public.private_room_delete_message(pg_temp.u(2), m3) ? 'error', 'member cannot delete others';

  -- moderators
  ASSERT public.private_room_set_moderator(pg_temp.u(2), r, pg_temp.u(2), true) ? 'error', 'members do not name moderators';
  ASSERT public.private_room_set_moderator(pg_temp.u(1), r, pg_temp.u(4), true) ? 'error', 'outsider cannot be moderator';
  ASSERT public.private_room_set_moderator(pg_temp.u(1), r, pg_temp.u(2), true) ->> 'level' = 'moderator', 'named';
  ASSERT public.private_room_set_moderator(pg_temp.u(2), r, pg_temp.u(3), true) ? 'error', 'moderators do not name moderators';
  ASSERT public.private_room_delete_message(pg_temp.u(2), m3) ? 'ok', 'moderator deletes a member message';
  ASSERT public.private_room_delete_message(pg_temp.u(2), m1) ? 'error', 'not one of the owner';
  ASSERT public.private_room_remove(pg_temp.u(2), r, pg_temp.u(1)) ? 'error', 'moderator cannot remove the owner';
  ASSERT public.private_room_delete(pg_temp.u(2), r) ? 'error', 'moderator cannot delete the room';
  ASSERT public.private_room_invite(pg_temp.u(2), r, ARRAY[pg_temp.u(4)]) ? 'error', 'moderator cannot invite';

  -- the room goes quiet: the task ends and does not come back
  UPDATE public.private_rooms SET last_active_at = now() - interval '7 hours' WHERE id = r;
  ASSERT public.private_room_level(pg_temp.u(2), r) = 'member', 'quiet room has no moderators';
  ASSERT public.private_room_set_moderator(pg_temp.u(1), r, pg_temp.u(2), true) ->> 'error' LIKE '%ruht%', 'not in a quiet room';
  PERFORM public.private_room_send(pg_temp.u(1), r, 'wieder da', 'text', NULL, NULL);
  ASSERT public.private_room_level(pg_temp.u(2), r) = 'member', 'the old task does not come back';

  -- main admin: in every room, above the owner
  ASSERT jsonb_array_length(public.private_room_all(pg_temp.u(8))) = 1, 'sees all rooms';
  ASSERT NOT ((public.private_room_all(pg_temp.u(8)) -> 0) ? 'last'), 'no message text in the list';
  ASSERT jsonb_array_length(public.private_room_all(pg_temp.u(5))) = 0, 'nobody else does';
  v := public.private_room_messages_of(pg_temp.u(8), r, 50);
  ASSERT jsonb_array_length(v -> 'messages') = 3, 'reads the messages';
  PERFORM public.private_room_messages_of(pg_temp.u(8), r, 50);
  ASSERT (SELECT count(*) FROM public.admin_audit_log WHERE action = 'private_room_open') = 1, 'logged once';
  m4 := (public.private_room_send(pg_temp.u(8), r, 'leitung', 'text', NULL, NULL) #>> '{message,id}')::uuid;
  ASSERT public.private_room_delete_message(pg_temp.u(1), m4) ? 'error', 'owner cannot delete what the main admin wrote';
  ASSERT public.private_room_delete_message(pg_temp.u(8), m1) ? 'ok', 'main admin deletes the owner message';
  ASSERT public.private_room_remove(pg_temp.u(1), r, pg_temp.u(8)) ? 'error', 'owner cannot remove the main admin';

  -- live
  ASSERT public.private_room_live_enter(pg_temp.u(4), r) ? 'error', 'outsider not in the live';
  v := public.private_room_live_enter(pg_temp.u(2), r);
  ASSERT (v ->> 'started')::boolean AND jsonb_array_length(v -> 'others') = 2, 'first one starts it';
  ASSERT NOT (public.private_room_live_enter(pg_temp.u(1), r) ->> 'started')::boolean, 'already running';
  ASSERT public.private_room_live_enter(pg_temp.u(8), r) ->> 'level' = 'root', 'main admin joins the live';
  UPDATE public.profiles SET muted = true WHERE username = 'ben';
  ASSERT public.private_room_live_enter(pg_temp.u(2), r) ? 'error', 'blocked people stay out';
  UPDATE public.profiles SET muted = false WHERE username = 'ben';

  -- main admin removes the owner: the longest member takes over
  ASSERT public.private_room_remove(pg_temp.u(8), r, pg_temp.u(1)) ? 'room', 'owner removed';
  ASSERT public.private_room_level(pg_temp.u(2), r) = 'owner', 'next owner';
  ASSERT public.private_room_level(pg_temp.u(1), r) IS NULL, 'former owner is out';

  -- delete the room
  ASSERT public.private_room_delete(pg_temp.u(3), r) ? 'error', 'member cannot delete';
  ASSERT public.private_room_delete(pg_temp.u(2), r) ? 'ok', 'owner deletes';
  ASSERT (SELECT count(*) FROM public.private_rooms) = 0
     AND (SELECT count(*) FROM public.private_room_messages) = 0
     AND (SELECT count(*) FROM public.private_room_members) = 0, 'nothing is left';
  r := pg_temp.new_room();
  ASSERT public.private_room_delete(pg_temp.u(8), r) ? 'ok', 'main admin deletes any room';

  -- rooms kept under the sign-in id move to the bound profile
  INSERT INTO public.private_rooms (name, created_by) VALUES ('Alt', pg_temp.u(9)) RETURNING id INTO r;
  INSERT INTO public.private_room_members (room_id, profile_id, role, status)
    VALUES (r, pg_temp.u(9), 'owner', 'accepted');
  PERFORM public.private_room_adopt(pg_temp.u(9), pg_temp.u(1));
  ASSERT (SELECT profile_id FROM public.private_room_members WHERE room_id = r) = pg_temp.u(9), 'only to the bound profile';
  PERFORM public.private_room_adopt(pg_temp.u(9), pg_temp.u(8));
  ASSERT (SELECT profile_id FROM public.private_room_members WHERE room_id = r AND role = 'owner') = pg_temp.u(8), 'moved';
END $$;

-- Live updates: read only as member or main admin (also bound).
SELECT pg_temp.new_room() AS room \gset
SELECT public.private_room_send('00000000-0000-0000-0000-000000000001', :'room', 'hallo', 'text', NULL, NULL) ? 'message' AS sent;
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000002';
DO $$ BEGIN ASSERT (SELECT count(*) FROM public.private_room_messages) = 1, 'member reads'; END $$;
SET test.uid = '00000000-0000-0000-0000-000000000004';
DO $$ BEGIN ASSERT (SELECT count(*) FROM public.private_room_messages) = 0, 'outsider reads nothing'; END $$;
SET test.uid = '00000000-0000-0000-0000-000000000009';
DO $$ BEGIN ASSERT (SELECT count(*) FROM public.private_room_messages) = 1, 'bound main admin reads'; END $$;
DO $$ BEGIN
  PERFORM public.private_room_delete('00000000-0000-0000-0000-000000000008', gen_random_uuid());
  RAISE EXCEPTION 'callable by members';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
SELECT 'private rooms ok' AS result;
