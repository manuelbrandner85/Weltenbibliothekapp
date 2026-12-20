-- Areas closed by the admin (v216) hold for direct writes.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO authenticated;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE profiles (id uuid PRIMARY KEY, username text, auth_uid uuid, is_banned boolean);
CREATE TABLE user_restrictions (user_id text NOT NULL, username text, scope text NOT NULL,
  is_permanent boolean NOT NULL DEFAULT false, expires_at timestamptz);
CREATE TABLE chat_messages (id serial, username text, message text);
CREATE TABLE community_posts (id serial, username text);
CREATE TABLE community_post_comments (id serial, content text);
CREATE TABLE user_research_pins (id serial, username text);
CREATE TABLE point_events (id serial, points int);
CREATE TABLE community_post_likes (id serial);
\ir ../migrations/20261220_v216_area_blocks.sql
\ir ../migrations/20261220_v216_area_blocks.sql
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT INSERT, SELECT ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO authenticated;

INSERT INTO profiles VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', '00000000-0000-0000-0000-0000000000f1', false),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', NULL, false),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', NULL, true);

-- true when the write was refused
CREATE FUNCTION refused(q text) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN EXECUTE q; RETURN false;
EXCEPTION WHEN insufficient_privilege THEN RETURN SQLERRM LIKE '%gesperrt%'; END $$;
GRANT EXECUTE ON FUNCTION refused(text) TO authenticated;

INSERT INTO user_restrictions VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', 'comment', true, NULL),
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', 'earn_xp', false, now() + interval '1 hour'),
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', 'create_pins', false, now() - interval '1 hour'),
  ('legacy', 'Dora', 'chat', true, NULL);

SET ROLE authenticated;
-- Anna signs in with the account bound to her older profile.
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT refused('INSERT INTO community_post_comments (content) VALUES (''x'')'), 'comment closed';
  ASSERT NOT refused('INSERT INTO community_posts (username) VALUES (''Anna'')'), 'posts stay open';
  ASSERT NOT refused('INSERT INTO user_research_pins (username) VALUES (''Anna'')'), 'expired block is over';
  INSERT INTO point_events (points) VALUES (5);
  ASSERT (SELECT count(*) FROM point_events) = 0, 'no points, no error';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT NOT refused('INSERT INTO community_post_comments (content) VALUES (''x'')'), 'others are free';
  INSERT INTO point_events (points) VALUES (5);
  ASSERT (SELECT count(*) FROM point_events) = 1, 'others collect points';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT refused('INSERT INTO chat_messages (username) VALUES (''Clara'')'), 'full block: chat';
  ASSERT refused('INSERT INTO community_posts (username) VALUES (''Clara'')'), 'full block: posts';
  ASSERT refused('INSERT INTO community_post_likes DEFAULT VALUES'), 'full block: likes';
END $$;
-- An older account without binding is found by its name.
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT refused('INSERT INTO chat_messages (username) VALUES (''Dora'')'), 'found by name';
  ASSERT NOT refused('INSERT INTO chat_messages (username) VALUES (''Emil'')'), 'other name';
END $$;
SET test.uid = '';
RESET ROLE;
INSERT INTO chat_messages (username) VALUES ('Clara');
DO $$ BEGIN
  ASSERT NOT has_function_privilege('authenticated', 'area_blocked(text[],text[],text)', 'EXECUTE'), 'no lookup for users';
END $$;
SELECT 'area blocks ok' AS result;
