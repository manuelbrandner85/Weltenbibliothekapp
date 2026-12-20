-- Chat alerts (v230): mentioning or answering someone whose profile id is not
-- a sign-in must not refuse the message. Empty test database in CI.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, auth_uid uuid);
CREATE TABLE public.notifications (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id), type text, title text, body text, data jsonb);
CREATE TABLE public.notification_queue (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id), title text NOT NULL, body text NOT NULL, data jsonb);
CREATE TABLE public.chat_messages (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id text, user_id uuid, username text, content text, message text,
  reply_to_id uuid REFERENCES public.chat_messages(id) ON DELETE SET NULL,
  reply_to_sender_name text);
CREATE OR REPLACE FUNCTION fn_notify_mention() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_mention     TEXT;
  v_target_id   UUID;
  v_msg         TEXT;
BEGIN
  v_msg := COALESCE(NEW.content, NEW.message, '');
  -- Alle @username Patterns extrahieren
  FOR v_mention IN
    SELECT DISTINCT (regexp_matches(v_msg, '@([A-Za-z0-9_äöüÄÖÜß]+)', 'g'))[1]
  LOOP
    SELECT id INTO v_target_id
      FROM profiles WHERE username = v_mention LIMIT 1;

    IF v_target_id IS NOT NULL
       AND v_target_id::TEXT != COALESCE(NEW.user_id::TEXT, '')
    THEN
      PERFORM fn_insert_notification_both(
        v_target_id, 'message',
        '📣 ' || COALESCE(NEW.username, 'Jemand') || ' hat dich erwähnt',
        LEFT(v_msg, 120),
        jsonb_build_object('type','mention','room_id',NEW.room_id,'message_id',NEW.id,'sender',NEW.username)
      );
    END IF;
  END LOOP;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS on_chat_mention ON public.chat_messages;
CREATE TRIGGER on_chat_mention
  AFTER INSERT ON public.chat_messages
  FOR EACH ROW EXECUTE FUNCTION fn_notify_mention();

-- ─── 7. Chat Reply → Push an Original-Autor ───────────────────────────────
CREATE OR REPLACE FUNCTION fn_notify_reply() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE v_author_id UUID;
BEGIN
  IF NEW.reply_to_id IS NULL THEN RETURN NEW; END IF;

  -- Suche Original-Autor via reply_to_sender_name (Snapshot) in profiles
  IF NEW.reply_to_sender_name IS NOT NULL THEN
    SELECT id INTO v_author_id
      FROM profiles WHERE username = NEW.reply_to_sender_name LIMIT 1;
  END IF;

  -- Fallback: direkt aus der Original-Nachricht + profiles
  IF v_author_id IS NULL THEN
    SELECT p.id INTO v_author_id
      FROM chat_messages cm
      JOIN profiles p ON p.username = cm.username
     WHERE cm.id = NEW.reply_to_id LIMIT 1;
  END IF;

  IF v_author_id IS NOT NULL
     AND v_author_id::TEXT != COALESCE(NEW.user_id::TEXT, '')
  THEN
    PERFORM fn_insert_notification_both(
      v_author_id, 'message',
      '↩️ ' || COALESCE(NEW.username, 'Jemand') || ' hat geantwortet',
      LEFT(COALESCE(NEW.content, NEW.message, ''), 120),
      jsonb_build_object('type','reply','room_id',NEW.room_id,'message_id',NEW.id,'reply_to_id',NEW.reply_to_id)
    );
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS on_chat_reply ON public.chat_messages;
CREATE TRIGGER on_chat_reply
  AFTER INSERT ON public.chat_messages
  FOR EACH ROW EXECUTE FUNCTION fn_notify_reply();
\i supabase/migrations/20261220_v230_chat_alerts_never_block.sql
\i supabase/migrations/20261220_v230_chat_alerts_never_block.sql

INSERT INTO auth.users VALUES
  ('00000000-0000-0000-0000-0000000000a1'), ('00000000-0000-0000-0000-0000000000a2');
INSERT INTO profiles VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', NULL),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', '00000000-0000-0000-0000-0000000000a2'),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', NULL);

INSERT INTO chat_messages (room_id, user_id, username, content) VALUES
  ('r', '00000000-0000-0000-0000-0000000000a1', 'Anna', '@Ben und @Clara, seid ihr da?');
INSERT INTO chat_messages (room_id, user_id, username, content, reply_to_id, reply_to_sender_name)
  SELECT 'r', '00000000-0000-0000-0000-0000000000a1', 'Anna', 'Antwort', id, 'Ben' FROM chat_messages;
INSERT INTO chat_messages (room_id, user_id, username, content) VALUES
  ('r', '00000000-0000-0000-0000-0000000000a2', 'Ben', 'Hallo @Anna');

DO $$
BEGIN
  ASSERT (SELECT count(*) FROM chat_messages) = 3, 'every message is stored';
  ASSERT (SELECT count(*) FROM notification_queue
    WHERE user_id = '00000000-0000-0000-0000-0000000000a2') = 2, 'alert goes to the sign-in';
  ASSERT (SELECT count(*) FROM notification_queue) = 3, 'nobody without a sign-in is queued';
END $$;
SELECT 'chat_alerts ok';
