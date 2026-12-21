-- Shown names (v202): automatic account names never reach the screen.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, display_name text,
  avatar_url text, is_banned boolean DEFAULT false);
CREATE TABLE public.calls (id uuid PRIMARY KEY, room_name text, video boolean, status text,
  created_by uuid, created_at timestamptz DEFAULT now(), answered_at timestamptz, ended_at timestamptz);
CREATE TABLE public.call_members (call_id uuid, profile_id uuid, state text, invited_by uuid,
  invited_at timestamptz DEFAULT now(), joined_at timestamptz, left_at timestamptz, hidden_at timestamptz);
\i supabase/migrations/20261219_v202_person_label.sql

DO $$
BEGIN
  ASSERT person_label('user_1734567890123_456789', NULL) = 'Mitglied', 'long number hidden';
  ASSERT person_label('user_3f2a9c1e', '') = 'Mitglied', 'hex code hidden';
  ASSERT person_label('user_1734567890123_456789', 'Anna') = 'Anna', 'chosen name first';
  ASSERT person_label('Manuel', NULL) = 'Manuel', 'real account name';
  ASSERT person_label('Manuel', 'Manu') = 'Manu', 'display name wins';
  ASSERT person_label('user_anna', NULL) = 'user_anna', 'a chosen name with user_ stays';
  ASSERT person_label(NULL, '  ') = 'Mitglied', 'empty';
END $$;

INSERT INTO profiles VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'user_1734567890123_456789', 'Anna', NULL),
  ('00000000-0000-0000-0000-0000000000a2', 'user_1734567890999_111111', NULL, NULL);
INSERT INTO calls (id, status, created_by) VALUES
  ('00000000-0000-0000-0000-0000000000c1', 'ended', '00000000-0000-0000-0000-0000000000a1');
INSERT INTO call_members (call_id, profile_id, state) VALUES
  ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000a1', 'left'),
  ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000a2', 'missed');

DO $$
DECLARE h jsonb;
BEGIN
  h := call_history('00000000-0000-0000-0000-0000000000a1', 10);
  ASSERT h->0->'others'->0->>'name' = 'Mitglied', 'no long number in the call log';
  ASSERT call_person('00000000-0000-0000-0000-0000000000a1')->>'name' = 'Anna', 'caller name';
  RAISE NOTICE 'names ok';
END $$;
