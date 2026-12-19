-- Research rooms (v200): consent, invitation limits, bans.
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
CREATE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'anon'::text $$;
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY, username text, role text,
  is_banned boolean DEFAULT false, muted boolean DEFAULT false, last_seen_at timestamptz);
GRANT SELECT ON public.profiles TO authenticated;
-- Stand-in for member_blocked of v144: muted members count as blocked.
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
LANGUAGE sql STABLE AS $$ SELECT COALESCE((SELECT p.muted FROM public.profiles p WHERE p.id = member), false) $$;
CREATE PUBLICATION supabase_realtime;

-- Every step runs twice, as on each release.
\ir ../migrations/20261212_v154_research_watch.sql
\ir ../migrations/20261219_v200_persoenliches_wissen.sql
\ir ../migrations/20261219_v200_persoenliches_wissen.sql

INSERT INTO auth.users SELECT ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid
  FROM generate_series(1, 12) n;
INSERT INTO public.profiles (id, username)
  SELECT ('00000000-0000-0000-0000-0000000000' || lpad(n::text, 2, '0'))::uuid, 'u' || n
  FROM generate_series(1, 12) n;
UPDATE public.profiles SET muted = true WHERE username = 'u4';

SET ROLE authenticated;
-- Owner creates a room and invites u2.
SET test.uid = '00000000-0000-0000-0000-000000000001';
INSERT INTO public.research_rooms (title, topic) VALUES ('Die Templer', 'Was ist belegt?');
DO $$
DECLARE r uuid := (SELECT id FROM public.research_rooms WHERE title = 'Die Templer');
BEGIN
  ASSERT public.research_room_invite(r, 'u2') ? 'ok', 'invite';
  ASSERT public.research_room_invite(r, 'u2') ->> 'error' LIKE '%schon eingeladen%', 'one open invitation';
  ASSERT public.research_room_invite(r, 'u4') ->> 'error' LIKE '%gibt es nicht%', 'muted people are not found';
END $$;

-- Invited: only the preview, nothing else.
SET test.uid = '00000000-0000-0000-0000-000000000002';
DO $$
DECLARE r uuid;
BEGIN
  ASSERT (SELECT count(*) FROM public.research_rooms) = 0, 'invited cannot read the room';
  SELECT id INTO r FROM public.my_research_rooms();
  ASSERT (SELECT title FROM public.my_research_rooms()) = 'Die Templer', 'title in the preview';
  ASSERT (SELECT owner_name FROM public.my_research_rooms()) = 'u1', 'inviter in the preview';
  ASSERT (SELECT topic FROM public.my_research_rooms()) = '', 'no topic before accepting';
  ASSERT (SELECT members FROM public.my_research_rooms()) = 0, 'no member count before accepting';
  ASSERT (SELECT count(*) FROM public.research_room_people(r)) = 0, 'no people before accepting';
  ASSERT (SELECT count(*) FROM public.research_room_entries(r)) = 0, 'no entries before accepting';
  BEGIN
    INSERT INTO public.research_room_items (room_id, kind, text) VALUES (r, 'notiz', 'x');
    ASSERT false, 'invited cannot write';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  ASSERT public.research_room_answer(r, false) ? 'ok', 'decline';
  ASSERT (SELECT count(*) FROM public.my_research_rooms()) = 0, 'declined is gone';
END $$;

-- After the decline: no new invitation for 30 days, not even to another room.
SET test.uid = '00000000-0000-0000-0000-000000000001';
INSERT INTO public.research_rooms (title) VALUES ('Die Katharer');
DO $$
DECLARE
  a uuid := (SELECT id FROM public.research_rooms WHERE title = 'Die Templer');
  b uuid := (SELECT id FROM public.research_rooms WHERE title = 'Die Katharer');
BEGIN
  ASSERT public.research_room_invite(a, 'u2') ->> 'error' LIKE '%30 Tagen%', 'same room after decline';
  ASSERT public.research_room_invite(b, 'u2') ->> 'error' LIKE '%30 Tagen%', 'same inviter after decline';
  ASSERT public.research_room_invite(a, 'u3') ? 'ok', 'invite u3';
  -- Owner takes back an open invitation and tries again: still paused.
  ASSERT public.research_room_invite(b, 'u9') ? 'ok', 'invite u9';
  DELETE FROM public.research_room_members WHERE room_id = b AND user_id = '00000000-0000-0000-0000-000000000009';
  ASSERT public.research_room_invite(b, 'u9') ->> 'error' LIKE '%30 Tagen%', 'no reset by removing';
  ASSERT public.research_room_invite(a, 'u9') ->> 'error' LIKE '%30 Tagen%', 'nor through another room';
END $$;

-- u9 blocks the inviter although the invitation is gone.
RESET ROLE;
SELECT set_config('test.katharer', id::text, false) FROM public.research_rooms WHERE title = 'Die Katharer';
DO $$ BEGIN
  ASSERT (SELECT bool_and(withdrawn) FROM public.research_room_invite_log
           WHERE target_id = '00000000-0000-0000-0000-000000000009'), 'removal counts as taken back';
END $$;
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000009';
DO $$
DECLARE b uuid := current_setting('test.katharer')::uuid;
BEGIN
  ASSERT (SELECT count(*) FROM public.my_research_rooms()) = 0, 'invitation is gone';
  ASSERT public.research_room_answer(b, false) ? 'ok', 'decline without the row';
  ASSERT public.research_room_block_inviter(b) ? 'ok', 'block without the row';
  ASSERT (SELECT blocked_id FROM public.research_room_blocks) = '00000000-0000-0000-0000-000000000001', 'own block';
END $$;
RESET ROLE;
SET test.uid = '';
UPDATE public.research_room_invite_log SET created_at = now() - interval '31 days'
 WHERE target_id = '00000000-0000-0000-0000-000000000009';
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000001';
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms WHERE title = 'Die Katharer'), 'u9')
    ->> 'error' LIKE '%keine Einladungen von dir%', 'block lasts beyond 30 days';
  ASSERT (SELECT count(*) FROM public.research_room_blocks) = 0, 'foreign blocks stay hidden';
END $$;

-- Opt-out.
SET test.uid = '00000000-0000-0000-0000-000000000005';
DO $$ BEGIN
  ASSERT public.research_room_set_invites(false) ? 'ok', 'turn off';
  ASSERT (SELECT invites_allowed FROM public.research_room_settings) = false, 'own setting';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000001';
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms WHERE title = 'Die Templer'), 'u5')
    ->> 'error' LIKE '%keine Einladungen%', 'opt-out holds';
  ASSERT (SELECT count(*) FROM public.research_room_settings) = 0, 'foreign settings stay hidden';
END $$;

-- Accepted member reads and writes.
SET test.uid = '00000000-0000-0000-0000-000000000003';
DO $$
DECLARE r uuid := (SELECT id FROM public.my_research_rooms());
BEGIN
  ASSERT public.research_room_answer(r, true) ? 'ok', 'accept';
  ASSERT (SELECT topic FROM public.research_rooms) = 'Was ist belegt?', 'member reads the room';
  INSERT INTO public.research_room_items (room_id, kind, text) VALUES (r, 'notiz', 'Prozessakten prüfen');
  ASSERT (SELECT count(*) FROM public.research_room_entries(r)) = 1, 'member reads entries';
  ASSERT (SELECT count(*) FROM public.research_room_people(r)) = 2, 'member sees the people';
END $$;
DO $$ BEGIN
  PERFORM count(*) FROM public.research_room_invite_log;
  ASSERT false, 'log is for functions only';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;

-- Editing trims; muted members edit nothing.
SET test.uid = '00000000-0000-0000-0000-000000000001';
UPDATE public.research_rooms SET topic = '  Belege und Gegenbelege  ' WHERE title = 'Die Katharer';
DO $$ BEGIN
  ASSERT (SELECT topic FROM public.research_rooms WHERE title = 'Die Katharer') = 'Belege und Gegenbelege', 'trimmed';
END $$;
RESET ROLE;
SET test.uid = '';
INSERT INTO public.research_rooms (owner_id, title) VALUES ('00000000-0000-0000-0000-000000000004', 'Alt');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000004';
DO $$ BEGIN
  UPDATE public.research_rooms SET title = 'Werbung' WHERE title = 'Alt';
  ASSERT false, 'muted cannot edit';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;

-- Muted members create nothing.
SET test.uid = '00000000-0000-0000-0000-000000000004';
DO $$ BEGIN
  INSERT INTO public.research_rooms (title) VALUES ('Spam');
  ASSERT false, 'muted cannot create rooms';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;

-- A ban stops writing and inviting.
RESET ROLE;
SET test.uid = '';
UPDATE public.profiles SET is_banned = true WHERE username = 'u3';
INSERT INTO public.research_rooms (owner_id, title)
  VALUES ('00000000-0000-0000-0000-000000000003', 'Vorher angelegt');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000003';
DO $$
DECLARE
  r uuid := (SELECT id FROM public.research_rooms WHERE title = 'Die Templer');
  own uuid := (SELECT id FROM public.research_rooms WHERE title = 'Vorher angelegt');
BEGIN
  BEGIN
    INSERT INTO public.research_room_items (room_id, kind, text) VALUES (r, 'notiz', 'x');
    ASSERT false, 'banned cannot write';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  ASSERT public.research_room_invite(own, 'u6') ->> 'error' LIKE '%darf gerade%', 'banned cannot invite';
END $$;

-- Limits per inviter (20 a day) and per invited person (5 a day).
RESET ROLE;
SET test.uid = '';
INSERT INTO public.research_room_invite_log (inviter_id, target_id)
  SELECT '00000000-0000-0000-0000-000000000006', '00000000-0000-0000-0000-000000000007'
  FROM generate_series(1, 20);
INSERT INTO public.research_room_invite_log (inviter_id, target_id)
  SELECT '00000000-0000-0000-0000-000000000009', '00000000-0000-0000-0000-000000000008'
  FROM generate_series(1, 5);
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000006';
INSERT INTO public.research_rooms (title) VALUES ('Raum sechs');
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms), 'u10')
    ->> 'error' LIKE '%20 Einladungen%', 'inviter limit';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000001';
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms WHERE title = 'Die Templer'), 'u8')
    ->> 'error' LIKE '%viele Einladungen%', 'target limit';
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms WHERE title = 'Die Templer'), 'u11') ? 'ok',
    'normal invitations still work';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000006';
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms), 'u12') ->> 'error' IS NOT NULL, 'still limited';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000001';
INSERT INTO public.research_rooms (title) VALUES ('Kurz');
DO $$ BEGIN
  ASSERT public.research_room_invite((SELECT id FROM public.research_rooms WHERE title = 'Kurz'), 'u12') ? 'ok', 'invite u12';
  DELETE FROM public.research_rooms WHERE title = 'Kurz';
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT withdrawn FROM public.research_room_invite_log
           WHERE target_id = '00000000-0000-0000-0000-000000000012'), 'deleted room takes invitations back';
END $$;
SELECT 'rooms ok';
