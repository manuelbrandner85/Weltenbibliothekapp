-- Friends and direct chats (v251): who may write, read, see and do what.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, display_name text, avatar_url text, role text,
  auth_uid uuid UNIQUE, is_banned boolean DEFAULT false, muted boolean DEFAULT false,
  last_seen_at timestamptz, created_at timestamptz NOT NULL DEFAULT now());
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
LANGUAGE sql STABLE AS $$ SELECT COALESCE((SELECT p.muted FROM public.profiles p WHERE p.id = member), false) $$;
CREATE TABLE public.notification_queue (id bigserial PRIMARY KEY, user_id uuid, title text, data jsonb);
CREATE TABLE public.private_rooms (id uuid, name text, world text);
CREATE TABLE public.private_room_members (room_id uuid, profile_id uuid, status text, added_by uuid,
  joined_at timestamptz DEFAULT now());
-- as after v103 and v192
CREATE TABLE public.reported_messages (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), message_id text NOT NULL,
  room_id text, reporter_id text NOT NULL, reporter_name text, target_user text,
  reason text NOT NULL DEFAULT 'other', notes text, status text NOT NULL DEFAULT 'open',
  created_at timestamptz NOT NULL DEFAULT now(), world text, content_snapshot text, author_id text,
  message_created_at timestamptz);
CREATE PUBLICATION supabase_realtime;
CREATE FUNCTION pg_temp.u(n int) RETURNS uuid LANGUAGE sql AS
  $$ SELECT ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;

\ir ../migrations/20261219_v191_private_calls.sql
\ir ../migrations/20261219_v202_person_label.sql
\ir ../migrations/20261220_v225_blocks_and_comment_reports.sql
\ir ../migrations/20261221_v251_friends_and_direct_chats.sql
\ir ../migrations/20261221_v251_friends_and_direct_chats.sql

-- 1 anna, 2 ben (bound to the sign-in 12), 3 clara, 4 david,
-- 8 main admin, 9 banned.
INSERT INTO profiles (id, username, role, auth_uid, is_banned) VALUES
  (pg_temp.u(1), 'anna', 'user', NULL, false), (pg_temp.u(2), 'ben', 'user', pg_temp.u(12), false),
  (pg_temp.u(3), 'clara', 'user', NULL, false), (pg_temp.u(4), 'david', 'user', NULL, false),
  (pg_temp.u(8), 'leitung', 'root_admin', NULL, false), (pg_temp.u(9), 'weg', 'user', NULL, true),
  (pg_temp.u(12), 'user_00000000012', 'user', NULL, false);

DO $$
DECLARE r jsonb;
BEGIN
  -- finding
  ASSERT friend_find(pg_temp.u(1), 'be') #>> '{0,name}' = 'ben', 'found by the start';
  ASSERT jsonb_array_length(friend_find(pg_temp.u(1), 'b')) = 0, 'one letter is not enough';
  ASSERT jsonb_array_length(friend_find(pg_temp.u(1), '%')) = 0, 'no wildcard';
  ASSERT jsonb_array_length(friend_find(pg_temp.u(1), 'weg')) = 0, 'banned people are not listed';
  ASSERT jsonb_array_length(friend_find(pg_temp.u(1), 'user_')) = 0, 'device rows are not listed';

  -- asking, by the sign-in id a message carries
  r := friend_ask(pg_temp.u(1), pg_temp.u(12));
  ASSERT r->>'tell' = 'friend_ask' AND r->>'to' = pg_temp.u(2)::text, r::text;
  ASSERT friend_ask(pg_temp.u(1), pg_temp.u(2)) ->> 'tell' IS NULL, 'asking twice tells nobody';
  ASSERT friend_ask(pg_temp.u(1), pg_temp.u(1)) ? 'error', 'not myself';
  ASSERT friend_ask(pg_temp.u(1), pg_temp.u(9)) ? 'error', 'not a banned person';
  ASSERT friend_list(pg_temp.u(2)) #>> '{incoming,0,name}' = 'anna', 'ben sees the request';
  ASSERT friend_answer(pg_temp.u(1), pg_temp.u(2), true) ? 'error', 'nobody accepts the own request';
  ASSERT friend_answer(pg_temp.u(2), pg_temp.u(1), true) ->> 'tell' = 'friend_yes', 'accepted';
  ASSERT are_friends(pg_temp.u(1), pg_temp.u(2)), 'friends';
  ASSERT friend_list(pg_temp.u(1)) #>> '{friends,0,name}' = 'ben', 'in the list';

  -- a declined request looks open and cannot be repeated at once
  PERFORM friend_ask(pg_temp.u(4), pg_temp.u(1));
  ASSERT friend_answer(pg_temp.u(1), pg_temp.u(4), false) ->> 'tell' IS NULL, 'no notice of a decline';
  ASSERT friend_state(pg_temp.u(4), pg_temp.u(1)) = 'asked', 'david sees it as open';
  ASSERT friend_state(pg_temp.u(1), pg_temp.u(4)) = 'none', 'anna sees nothing';
  ASSERT friend_ask(pg_temp.u(4), pg_temp.u(1)) ->> 'tell' IS NULL, 'not again within a week';
  PERFORM friend_remove(pg_temp.u(4), pg_temp.u(1));
  ASSERT friend_ask(pg_temp.u(4), pg_temp.u(1)) ->> 'tell' IS NULL, 'taking it back does not help';
  UPDATE friendships SET answered_at = now() - interval '8 days' WHERE status = 'declined';
  ASSERT friend_ask(pg_temp.u(4), pg_temp.u(1)) ->> 'tell' = 'friend_ask', 'after a week again';
  ASSERT friend_ask(pg_temp.u(1), pg_temp.u(4)) ->> 'tell' = 'friend_yes', 'both asked: friends';
  PERFORM friend_remove(pg_temp.u(1), pg_temp.u(4));
  ASSERT friend_state(pg_temp.u(1), pg_temp.u(4)) = 'none', 'ended';
END $$;

DO $$
DECLARE r jsonb; c uuid; m uuid; m2 uuid; v uuid;
BEGIN
  c := (dm_open(pg_temp.u(1), pg_temp.u(12)) #>> '{chat,id}')::uuid;
  ASSERT c = (dm_open(pg_temp.u(2), pg_temp.u(1)) #>> '{chat,id}')::uuid, 'one chat for both';
  ASSERT jsonb_array_length(dm_list(pg_temp.u(2))->'chats') = 0, 'an empty chat is not listed';
  r := dm_send(pg_temp.u(1), c, 'text', ' Hallo Ben ', NULL, NULL, NULL, NULL);
  ASSERT r #>> '{message,message}' = 'Hallo Ben' AND r->'push' = to_jsonb(ARRAY[pg_temp.u(2)]), r::text;
  m := (r #>> '{message,id}')::uuid;
  ASSERT dm_send(pg_temp.u(1), c, 'text', '  ', NULL, NULL, NULL, NULL) ? 'error', 'empty';
  ASSERT dm_send(pg_temp.u(4), c, 'text', 'x', NULL, NULL, NULL, NULL) ? 'error', 'outsider cannot write';
  ASSERT dm_messages_of(pg_temp.u(4), c, NULL, 50) ? 'error', 'outsider cannot read';
  ASSERT dm_messages_of(pg_temp.u(8), c, NULL, 50) ? 'error', 'the main admin cannot read either';
  ASSERT dm_react(pg_temp.u(8), m, 'x') ? 'error', 'nor react';
  ASSERT dm_report(pg_temp.u(8), m, 'other', '') ? 'error', 'nor report';

  -- ticks: delivered when loaded, read when opened
  ASSERT dm_view(pg_temp.u(1), c)->'receipts' = '[]'::jsonb, 'sent only';
  ASSERT dm_badge(pg_temp.u(2))->>'unread' = '1', 'one new';
  ASSERT dm_list(pg_temp.u(2)) #>> '{chats,0,unread}' = '1', 'one new in the list';
  ASSERT dm_view(pg_temp.u(1), c) #>> '{receipts,0,got_at}' IS NOT NULL, 'delivered';
  ASSERT dm_view(pg_temp.u(1), c) #>> '{receipts,0,read_at}' IS NULL, 'not read';
  ASSERT dm_read(pg_temp.u(2), c)->>'unread' = '0', 'nothing new';
  ASSERT dm_view(pg_temp.u(1), c) #>> '{receipts,0,read_at}' IS NOT NULL, 'read';
  PERFORM reach_settings_set(pg_temp.u(1), '{"read_ticks":false}');
  ASSERT dm_view(pg_temp.u(1), c) #>> '{receipts,0,read_at}' IS NULL, 'whoever hides ticks sees none';
  PERFORM reach_settings_set(pg_temp.u(1), '{"read_ticks":true}');
  PERFORM reach_settings_set(pg_temp.u(2), '{"read_ticks":false}');
  ASSERT (SELECT read_at FROM dm_receipts WHERE profile_id = pg_temp.u(2)) IS NULL, 'hidden at the source';

  -- answer, reaction, edit
  r := dm_send(pg_temp.u(2), c, 'text', 'Hallo Anna', NULL, NULL, NULL, m);
  ASSERT r #>> '{message,reply_to_content}' = 'Hallo Ben', r::text;
  m2 := (r #>> '{message,id}')::uuid;
  ASSERT dm_react(pg_temp.u(1), m2, 'H') #>> '{message,reactions,H,0}' = 'anna', 'reaction';
  ASSERT dm_react(pg_temp.u(1), m2, 'Z') #>> '{message,reactions}' = '{"Z": ["anna"]}', 'one per person';
  ASSERT dm_react(pg_temp.u(1), m2, 'Z') #>> '{message,reactions}' = '{}', 'and back';
  ASSERT dm_edit(pg_temp.u(1), m2, 'x') ? 'error', 'only own text';
  ASSERT dm_edit(pg_temp.u(2), m2, 'Hallo Anna!') #>> '{message,edited_at}' IS NOT NULL, 'edited';

  -- voice: text once per message, a limit per day
  r := dm_send(pg_temp.u(2), c, 'voice', '', 'https://x.example/api/media/file/voice/a/b.m4a', 12, '0a9f', NULL);
  v := (r #>> '{message,id}')::uuid;
  ASSERT r #>> '{message,wave}' = '0a9f' AND r #>> '{message,seconds}' = '12', r::text;
  ASSERT dm_transcript_take(pg_temp.u(1), v, 1)->>'url' IS NOT NULL, 'taken';
  ASSERT dm_transcript_take(pg_temp.u(1), v, 1) ? 'error', 'limit of the day';
  PERFORM dm_transcript_save(pg_temp.u(1), v, NULL);
  ASSERT dm_transcript_take(pg_temp.u(1), v, 1)->>'url' IS NOT NULL, 'given back after a fault';
  PERFORM dm_transcript_save(pg_temp.u(1), v, 'Guten Morgen');
  ASSERT dm_transcript_take(pg_temp.u(2), v, 0)->>'transcript' = 'Guten Morgen', 'kept for both';
  ASSERT dm_transcript_take(pg_temp.u(8), v, 5) ? 'error', 'nobody else';

  -- report: only this one message is copied
  ASSERT dm_report(pg_temp.u(1), m2, 'insult', 'Bitte ansehen') ->> 'ok' = 'true', 'reported';
  ASSERT dm_report(pg_temp.u(1), m2, 'insult', '') ->> 'already' = 'true', 'once';
  ASSERT (SELECT count(*) = 1 AND min(content_snapshot) = 'Hallo Anna!' FROM reported_messages), 'one copy';
  ASSERT dm_report(pg_temp.u(2), m2, 'insult', '') ? 'error', 'not the own message';

  -- delete for both
  ASSERT dm_delete(pg_temp.u(1), v) ? 'error', 'only own';
  ASSERT dm_delete(pg_temp.u(2), v)->>'file' IS NOT NULL, 'file may go';
  ASSERT (SELECT content = '' AND media_url IS NULL AND transcript IS NULL FROM dm_messages WHERE id = v), 'nothing left';

  -- a missed call stands between the messages
  PERFORM call_start(pg_temp.u(2), ARRAY[pg_temp.u(1)], false);
  UPDATE call_members SET invited_at = now() - interval '2 minutes';
  PERFORM call_tidy(id) FROM calls;
  r := dm_messages_of(pg_temp.u(1), c, NULL, 50);
  ASSERT r #>> '{calls,0,state}' = 'missed' AND r #>> '{calls,0,outgoing}' = 'false', r->>'calls';
  ASSERT jsonb_array_length(r->'messages') = 3, 'all messages';
  ASSERT (dm_messages_of(pg_temp.u(1), c, NULL, 1)->>'more')::boolean, 'older ones';

  -- vanishing
  PERFORM dm_chat_set(pg_temp.u(1), c, '{"vanish":true}');
  r := dm_send(pg_temp.u(1), c, 'image', '', 'https://x.example/api/media/file/media/a/b.jpg', NULL, NULL, NULL);
  ASSERT r #>> '{message,expires_at}' IS NOT NULL, 'has an end';
  UPDATE dm_messages SET expires_at = now() - interval '1 second' WHERE id = (r #>> '{message,id}')::uuid;
  ASSERT dm_message(pg_temp.u(2), (r #>> '{message,id}')::uuid) IS NULL, 'gone from sight';
  ASSERT jsonb_array_length(dm_tidy()) = 1, 'the file goes too';
  ASSERT NOT EXISTS (SELECT 1 FROM dm_messages WHERE id = (r #>> '{message,id}')::uuid), 'gone for good';
  PERFORM dm_chat_set(pg_temp.u(1), c, '{"vanish":false,"muted":true}');
  ASSERT dm_send(pg_temp.u(2), c, 'text', 'leise', NULL, NULL, NULL, NULL)->'push' = '[]'::jsonb, 'muted: no notice';
  ASSERT dm_badge(pg_temp.u(1))->>'unread' = '0', 'muted: no badge';

  -- emptied for me only
  PERFORM dm_clear(pg_temp.u(1), c);
  ASSERT jsonb_array_length(dm_messages_of(pg_temp.u(1), c, NULL, 50)->'messages') = 0, 'empty for anna';
  ASSERT jsonb_array_length(dm_messages_of(pg_temp.u(2), c, NULL, 50)->'messages') > 3, 'ben keeps his';
END $$;

DO $$
DECLARE r jsonb; c uuid;
BEGIN
  -- who may reach me
  PERFORM reach_settings_set(pg_temp.u(3), '{"messages_from":"friends","calls_from":"none"}');
  ASSERT dm_open(pg_temp.u(1), pg_temp.u(3))->>'error' LIKE '%nur Nachrichten von Freunden%', 'only friends';
  ASSERT reach_allowed(pg_temp.u(1), ARRAY[pg_temp.u(2), pg_temp.u(3)], 'call') = to_jsonb(ARRAY[pg_temp.u(2)]), 'calls';
  PERFORM friend_ask(pg_temp.u(1), pg_temp.u(3));
  PERFORM friend_answer(pg_temp.u(3), pg_temp.u(1), true);
  c := (dm_open(pg_temp.u(1), pg_temp.u(3)) #>> '{chat,id}')::uuid;
  ASSERT c IS NOT NULL, 'friends may';
  ASSERT reach_allowed(pg_temp.u(1), ARRAY[pg_temp.u(3)], 'call') = '[]'::jsonb, 'calls: nobody';
  PERFORM reach_settings_set(pg_temp.u(3), '{"messages_from":"none","bogus":1}');
  ASSERT dm_send(pg_temp.u(1), c, 'text', 'x', NULL, NULL, NULL, NULL) ? 'error', 'nobody';
  PERFORM reach_settings_set(pg_temp.u(3), '{"messages_from":"all"}');

  -- online display
  UPDATE profiles SET last_seen_at = now() WHERE id = pg_temp.u(3);
  ASSERT (friend_person(pg_temp.u(1), pg_temp.u(3))->>'online')::boolean, 'online';
  PERFORM reach_settings_set(pg_temp.u(3), '{"show_online":false}');
  UPDATE profiles SET last_seen_at = now() WHERE id = pg_temp.u(3);
  ASSERT friend_person(pg_temp.u(1), pg_temp.u(3))->>'seen_at' IS NULL, 'hidden';
  ASSERT (SELECT last_seen_at < now() - interval '59 minutes' FROM profiles WHERE id = pg_temp.u(3)), 'also in the profile';

  -- blocking: the sender notices nothing, the other one sees nothing
  PERFORM user_block_set(pg_temp.u(3), pg_temp.u(1), NULL, true);
  ASSERT NOT are_friends(pg_temp.u(1), pg_temp.u(3)), 'no longer friends';
  r := dm_send(pg_temp.u(1), c, 'text', 'bist du da', NULL, NULL, NULL, NULL);
  ASSERT r ? 'message' AND r->'push' = '[]'::jsonb, r::text;
  ASSERT jsonb_array_length(dm_messages_of(pg_temp.u(1), c, NULL, 50)->'messages') = 1, 'the sender sees it';
  ASSERT jsonb_array_length(dm_messages_of(pg_temp.u(3), c, NULL, 50)->'messages') = 0, 'the other one does not';
  ASSERT dm_badge(pg_temp.u(3))->>'unread' = '0', 'no badge';
  ASSERT dm_open(pg_temp.u(3), pg_temp.u(1)) #>> '{chat,refusal}' LIKE '%blockiert%', 'the blocker is told';
  PERFORM user_block_set(pg_temp.u(3), pg_temp.u(1), NULL, false);
END $$;

DO $$
DECLARE r jsonb; g uuid;
BEGIN
  -- groups: only friends
  ASSERT dm_group_create(pg_temp.u(1), 'Runde', ARRAY[pg_temp.u(4)]) ? 'error', 'not a friend';
  r := dm_group_create(pg_temp.u(1), 'Runde', ARRAY[pg_temp.u(2), pg_temp.u(4)]);
  g := (r #>> '{chat,id}')::uuid;
  ASSERT jsonb_array_length(r #> '{chat,members}') = 2, r::text;
  ASSERT dm_group_change(pg_temp.u(2), g, 'Neu', NULL, NULL) ? 'error', 'only the owner';
  PERFORM friend_ask(pg_temp.u(1), pg_temp.u(4)); PERFORM friend_answer(pg_temp.u(4), pg_temp.u(1), true);
  PERFORM dm_send(pg_temp.u(1), g, 'text', 'vor David', NULL, NULL, NULL, NULL);
  ASSERT dm_group_change(pg_temp.u(1), g, 'Neue Runde', ARRAY[pg_temp.u(4)], NULL) #>> '{chat,name}' = 'Neue Runde', 'renamed';
  ASSERT NOT EXISTS (SELECT 1 FROM dm_visible(pg_temp.u(4), g) WHERE content = 'vor David'), 'new people see nothing older';
  ASSERT jsonb_array_length(dm_send(pg_temp.u(2), g, 'text', 'Hallo', NULL, NULL, NULL, NULL)->'push') = 2, 'both are told';
  PERFORM dm_group_change(pg_temp.u(1), g, NULL, NULL, pg_temp.u(4));
  ASSERT dm_messages_of(pg_temp.u(4), g, NULL, 50) ? 'error', 'removed';
  PERFORM dm_group_leave(pg_temp.u(1), g);
  ASSERT (SELECT role FROM dm_members WHERE chat_id = g AND profile_id = pg_temp.u(2)) = 'owner', 'somebody leads on';
  PERFORM dm_group_leave(pg_temp.u(2), g);
  ASSERT NOT EXISTS (SELECT 1 FROM dm_chats WHERE id = g), 'empty group goes';
END $$;

-- Row level security: what an app with a sign-in reads directly.
SELECT dm_send(pg_temp.u(1), (SELECT id FROM dm_chats WHERE pair LIKE '%000000000002'), 'text', 'direkt', NULL, NULL, NULL, NULL);
GRANT USAGE ON SCHEMA public TO authenticated, anon;
SELECT set_config('test.ben', (SELECT count(*) FROM dm_members m, LATERAL dm_visible(m.profile_id, m.chat_id) x
  WHERE m.profile_id = pg_temp.u(2))::text, false);
SET ROLE authenticated;
SELECT set_config('test.uid', '00000000-0000-0000-0000-000000000012', false);
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM dm_messages) > 0, 'ben gets the live events through his sign-in';
  ASSERT (SELECT count(*) FROM dm_messages) = current_setting('test.ben')::int, 'not the chats of others';
  BEGIN
    PERFORM content FROM public.dm_messages;
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM held FROM public.dm_messages;
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM read_at FROM public.dm_receipts;
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
SELECT set_config('test.uid', '00000000-0000-0000-0000-000000000008', false);
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM dm_messages) = 0, 'the main admin reads nothing';
  ASSERT (SELECT count(*) FROM dm_receipts) = 0, 'nor receipts';
END $$;
SELECT set_config('test.uid', '00000000-0000-0000-0000-000000000003', false);
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM dm_messages) = 0, 'a held message stays hidden';
  BEGIN
    PERFORM public.dm_list('00000000-0000-0000-0000-000000000001');
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM 1 FROM public.dm_members;
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.dm_messages (chat_id, content) SELECT gen_random_uuid(), 'x';
    RAISE EXCEPTION 'open';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SELECT 'friends ok';

-- Blocks and open requests, with people of their own.
INSERT INTO profiles (id, username, role, auth_uid, is_banned) VALUES
  (pg_temp.u(21), 'emma', 'user', NULL, false), (pg_temp.u(22), 'finn', 'user', NULL, false);
DO $$
DECLARE r jsonb;
BEGIN
  PERFORM friend_ask(pg_temp.u(21), pg_temp.u(22));
  INSERT INTO user_blocks (blocker, blocked) VALUES (pg_temp.u(21), pg_temp.u(22));
  ASSERT NOT EXISTS (SELECT 1 FROM friendships WHERE a = pg_temp.u(21)), 'a block ends the open request';
  ASSERT friend_answer(pg_temp.u(22), pg_temp.u(21), true) ? 'error', 'nothing left to accept';
  -- a request that is still there for whatever reason
  INSERT INTO friendships (a, b, asked_by) VALUES (pg_temp.u(21), pg_temp.u(22), pg_temp.u(21));
  ASSERT friend_answer(pg_temp.u(22), pg_temp.u(21), true) ? 'error', 'the blocked person cannot accept';
  r := friend_ask(pg_temp.u(22), pg_temp.u(21));
  ASSERT r->>'tell' IS NULL AND NOT r ? 'error', r::text;
  ASSERT NOT are_friends(pg_temp.u(21), pg_temp.u(22)), 'asking back does not get around a block';
END $$;

-- 23 gina, 24 hugo, 25 ida: gina blocks hugo while they share a chat and a group.
INSERT INTO profiles (id, username, role, auth_uid, is_banned, last_seen_at) VALUES
  (pg_temp.u(23), 'gina', 'user', NULL, false, now()), (pg_temp.u(24), 'hugo', 'user', NULL, false, now()),
  (pg_temp.u(25), 'ida', 'user', NULL, false, now());
DO $$
DECLARE c uuid; g uuid; m uuid; n uuid; r jsonb;
BEGIN
  PERFORM friend_ask(pg_temp.u(25), pg_temp.u(23)); PERFORM friend_answer(pg_temp.u(23), pg_temp.u(25), true);
  PERFORM friend_ask(pg_temp.u(25), pg_temp.u(24)); PERFORM friend_answer(pg_temp.u(24), pg_temp.u(25), true);
  g := (dm_group_create(pg_temp.u(25), 'Runde', ARRAY[pg_temp.u(23), pg_temp.u(24)]) #>> '{chat,id}')::uuid;
  c := (dm_open(pg_temp.u(24), pg_temp.u(23)) #>> '{chat,id}')::uuid;
  m := (dm_send(pg_temp.u(24), c, 'text', 'vorher', NULL, NULL, NULL, NULL) #>> '{message,id}')::uuid;
  n := (dm_send(pg_temp.u(23), c, 'text', 'von gina', NULL, NULL, NULL, NULL) #>> '{message,id}')::uuid;
  ASSERT friend_person(pg_temp.u(24), pg_temp.u(23)) ->> 'online' = 'true', 'seen before the block';
  INSERT INTO user_blocks (blocker, blocked) VALUES (pg_temp.u(23), pg_temp.u(24));

  ASSERT friend_person(pg_temp.u(24), pg_temp.u(23)) ->> 'seen_at' IS NULL, 'not seen after the block';
  ASSERT friend_person(pg_temp.u(25), pg_temp.u(23)) ->> 'online' = 'true', 'others still see her';
  ASSERT NOT person_shown(pg_temp.u(24), pg_temp.u(23)) AND person_shown(pg_temp.u(25), pg_temp.u(23)), 'shown';
  ASSERT dm_edit(pg_temp.u(24), m, 'nachher') #>> '{message,message}' = 'nachher', 'he notices nothing';
  ASSERT dm_message(pg_temp.u(23), m) ->> 'message' = 'vorher', 'the text stays';
  r := dm_react(pg_temp.u(24), n, 'H');
  ASSERT r #>> '{message,reactions,H,0}' = 'hugo', 'he sees his own reaction';
  ASSERT dm_message(pg_temp.u(23), n) ->> 'reactions' = '{}', 'she does not';
  PERFORM dm_chat_set(pg_temp.u(24), c, '{"vanish":true}');
  ASSERT (dm_view(pg_temp.u(24), c) ->> 'vanish')::boolean, 'he sees it switched on';
  ASSERT NOT (dm_view(pg_temp.u(23), c) ->> 'vanish')::boolean, 'for her nothing changes';
  ASSERT EXISTS (SELECT 1 FROM dm_visible(pg_temp.u(24), c) x WHERE x.kind = 'info'), 'he sees his line';
  ASSERT NOT EXISTS (SELECT 1 FROM dm_visible(pg_temp.u(23), c) x WHERE x.kind = 'info'), 'she does not';
  ASSERT dm_react(pg_temp.u(23), m, 'H') ? 'error', 'no reaction to somebody I blocked';
  r := dm_send(pg_temp.u(24), c, 'text', 'antwort', NULL, NULL, NULL, m);
  ASSERT r #>> '{message,reply_to_content}' = 'nachher', 'his quote shows his text';
  ASSERT dm_message(pg_temp.u(24), m) ->> 'edited_at' IS NOT NULL, 'edited for him';
  ASSERT dm_message(pg_temp.u(23), m) ->> 'edited_at' IS NULL, 'not for her';
  -- both blocked each other: ending the own block changes nothing for him
  INSERT INTO user_blocks (blocker, blocked) VALUES (pg_temp.u(24), pg_temp.u(23));
  DELETE FROM user_blocks WHERE blocker = pg_temp.u(24);
  ASSERT (dm_view(pg_temp.u(24), c) ->> 'vanish')::boolean, 'his own setting stays';
  -- after the block is gone both go on as before
  DELETE FROM user_blocks WHERE blocker = pg_temp.u(23);
  ASSERT NOT (dm_view(pg_temp.u(24), c) ->> 'vanish')::boolean, 'one setting after the block';
  PERFORM dm_chat_set(pg_temp.u(23), c, '{"vanish":true}');
  PERFORM dm_chat_set(pg_temp.u(24), c, '{"vanish":false}');
  ASSERT NOT (dm_view(pg_temp.u(23), c) ->> 'vanish')::boolean AND NOT (dm_view(pg_temp.u(24), c) ->> 'vanish')::boolean, 'one setting again';
  PERFORM dm_edit(pg_temp.u(24), m, 'neu');
  ASSERT dm_message(pg_temp.u(23), m) ->> 'message' = 'neu', 'edits arrive again';
  -- a banned account changes nothing
  UPDATE profiles SET is_banned = true WHERE id = pg_temp.u(24);
  ASSERT dm_edit(pg_temp.u(24), m, 'x') ? 'error' AND dm_react(pg_temp.u(24), n, 'H') ? 'error'
     AND dm_chat_set(pg_temp.u(24), c, '{"vanish":true}') ? 'error', 'banned';
  UPDATE profiles SET is_banned = false WHERE id = pg_temp.u(24);
  INSERT INTO user_blocks (blocker, blocked) VALUES (pg_temp.u(23), pg_temp.u(24));

  m := (dm_send(pg_temp.u(24), g, 'text', 'in der runde', NULL, NULL, NULL, NULL) #>> '{message,id}')::uuid;
  ASSERT dm_message(pg_temp.u(23), m) IS NULL, 'nothing of him in the group for her';
  ASSERT dm_message(pg_temp.u(25), m) ->> 'message' = 'in der runde', 'the others read it';
  ASSERT EXISTS (SELECT 1 FROM dm_visible(pg_temp.u(23), g) x WHERE x.kind = 'info'), 'the group itself stays';
END $$;
