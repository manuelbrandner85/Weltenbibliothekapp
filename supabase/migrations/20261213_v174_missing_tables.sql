-- v174: tables the app and the worker use and that no automatic run had
-- created. Members see only their own rows, staff the moderation tables, and
-- the service tables are for the worker alone. Repeatable.

-- 1. Pin board of the rabbit hole
CREATE TABLE IF NOT EXISTS public.investigation_boards (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  legacy_user_id  text,
  title           text NOT NULL,
  description     text,
  items           jsonb NOT NULL DEFAULT '[]'::jsonb,
  connections     jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS investigation_boards_user
  ON public.investigation_boards (user_id, updated_at DESC);
ALTER TABLE public.investigation_boards ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.investigation_boards FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.investigation_boards TO authenticated;
GRANT ALL ON public.investigation_boards TO service_role;
DROP POLICY IF EXISTS investigation_boards_own ON public.investigation_boards;
CREATE POLICY investigation_boards_own ON public.investigation_boards FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));

-- 2. Document archive
CREATE TABLE IF NOT EXISTS public.research_documents (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id          uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  legacy_user_id   text,
  title            text NOT NULL,
  source_name      text NOT NULL,
  original_url     text NOT NULL,
  language         text NOT NULL DEFAULT 'en',
  extracted_text   text,
  translated_text  text,
  tags             jsonb NOT NULL DEFAULT '[]'::jsonb,
  user_notes       text,
  downloaded_at    timestamptz NOT NULL DEFAULT now(),
  file_size_kb     integer
);
CREATE INDEX IF NOT EXISTS research_documents_user
  ON public.research_documents (user_id, downloaded_at DESC);
ALTER TABLE public.research_documents ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.research_documents FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.research_documents TO authenticated;
GRANT ALL ON public.research_documents TO service_role;
DROP POLICY IF EXISTS research_documents_own ON public.research_documents;
CREATE POLICY research_documents_own ON public.research_documents FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));

-- 3. Suggestions for the timeline. The events themselves are in the app, so
--    nothing is seeded here; a suggestion appears once staff verified it.
CREATE TABLE IF NOT EXISTS public.research_timeline (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title         text NOT NULL CHECK (char_length(title) <= 300),
  date_display  text NOT NULL,
  date_sort     date NOT NULL,
  description   text NOT NULL CHECK (char_length(description) <= 5000),
  category      text NOT NULL CHECK (category IN (
                  'whistleblower', 'leak', 'conspiracy', 'government',
                  'technology', 'society')),
  sources       jsonb NOT NULL DEFAULT '[]'::jsonb,
  color_hex     text,
  icon_name     text,
  image_url     text,
  verified      boolean NOT NULL DEFAULT false,
  suggested_by  text,
  created_at    timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS research_timeline_date ON public.research_timeline (date_sort DESC);
ALTER TABLE public.research_timeline ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.research_timeline FROM anon, authenticated;
GRANT SELECT ON public.research_timeline TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.research_timeline TO authenticated;
GRANT ALL ON public.research_timeline TO service_role;
DROP POLICY IF EXISTS research_timeline_read ON public.research_timeline;
CREATE POLICY research_timeline_read ON public.research_timeline FOR SELECT
  USING (verified OR suggested_by = (SELECT auth.uid())::text);
DROP POLICY IF EXISTS research_timeline_suggest ON public.research_timeline;
CREATE POLICY research_timeline_suggest ON public.research_timeline FOR INSERT TO authenticated
  WITH CHECK (NOT verified AND suggested_by = (SELECT auth.uid())::text);
DROP POLICY IF EXISTS research_timeline_staff ON public.research_timeline;
CREATE POLICY research_timeline_staff ON public.research_timeline FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')))
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')));

-- 4. What became of predictions
CREATE TABLE IF NOT EXISTS public.prediction_outcomes (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  prediction_id  text NOT NULL UNIQUE,
  outcome        text NOT NULL CHECK (outcome IN (
                   'eingetreten', 'nicht_eingetreten', 'teilweise', 'offen')),
  evidence_text  text,
  evidence_url   text,
  verified_at    timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.prediction_outcomes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.prediction_outcomes FROM anon, authenticated;
GRANT SELECT ON public.prediction_outcomes TO anon, authenticated;
GRANT ALL ON public.prediction_outcomes TO service_role;
DROP POLICY IF EXISTS prediction_outcomes_read ON public.prediction_outcomes;
CREATE POLICY prediction_outcomes_read ON public.prediction_outcomes FOR SELECT USING (true);

-- 5. Reported posts: members report, staff decides
CREATE TABLE IF NOT EXISTS public.reported_posts (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id          text NOT NULL,
  reporter_id      text NOT NULL,
  reporter_name    text,
  author_username  text,
  reason           text NOT NULL DEFAULT 'other',
  notes            text,
  status           text NOT NULL DEFAULT 'open'
                     CHECK (status IN ('open', 'reviewed', 'dismissed', 'actioned')),
  reviewed_by      text,
  reviewed_at      timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS reported_posts_status
  ON public.reported_posts (status, created_at DESC);
ALTER TABLE public.reported_posts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.reported_posts FROM anon, authenticated;
GRANT SELECT, UPDATE, DELETE,
  INSERT (post_id, reporter_id, reporter_name, author_username, reason, notes)
  ON public.reported_posts TO authenticated;
GRANT ALL ON public.reported_posts TO service_role;
DROP POLICY IF EXISTS reported_posts_report ON public.reported_posts;
CREATE POLICY reported_posts_report ON public.reported_posts FOR INSERT TO authenticated
  WITH CHECK (reporter_id = (SELECT auth.uid())::text);
DROP POLICY IF EXISTS reported_posts_staff ON public.reported_posts;
CREATE POLICY reported_posts_staff ON public.reported_posts FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')))
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')));

-- 6. Log of moderation, read in the admin overview. Entries are never changed.
CREATE TABLE IF NOT EXISTS public.admin_actions (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_id         text NOT NULL,
  admin_username   text NOT NULL,
  target_user_id   text NOT NULL,
  target_username  text NOT NULL,
  action_type      text NOT NULL CHECK (action_type IN (
                     'kick', 'mute', 'unmute', 'ban', 'unban', 'timeout',
                     'warning', 'delete_message', 'slow_mode', 'promote',
                     'demote', 'role_change')),
  reason           text,
  room_id          text,
  duration         text,
  expires_at       timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS admin_actions_target ON public.admin_actions (target_user_id);
CREATE INDEX IF NOT EXISTS admin_actions_created ON public.admin_actions (created_at DESC);
ALTER TABLE public.admin_actions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.admin_actions FROM anon, authenticated;
GRANT SELECT, INSERT ON public.admin_actions TO authenticated;
GRANT ALL ON public.admin_actions TO service_role;
DROP POLICY IF EXISTS admin_actions_staff ON public.admin_actions;
CREATE POLICY admin_actions_staff ON public.admin_actions FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')))
  WITH CHECK (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = (SELECT auth.uid())
                 AND p.role IN ('admin', 'root_admin', 'root-admin', 'moderator')));
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
                     WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
                       AND tablename = 'admin_actions') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.admin_actions;
  END IF;
END $$;

-- 7. Only for the worker
CREATE TABLE IF NOT EXISTS public.client_errors (
  id                bigserial PRIMARY KEY,
  error             text NOT NULL,
  library           text,
  stack             text,
  context           text,
  platform          text,
  client_timestamp  timestamptz,
  received_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS client_errors_received ON public.client_errors (received_at DESC);
CREATE TABLE IF NOT EXISTS public.admin_rate_limits (
  admin_id       text NOT NULL,
  action         text NOT NULL,
  bucket_minute  timestamptz NOT NULL,
  count          integer NOT NULL DEFAULT 1,
  PRIMARY KEY (admin_id, action, bucket_minute)
);
CREATE TABLE IF NOT EXISTS public.user_push_preferences (
  user_id         uuid UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  legacy_user_id  text UNIQUE,
  disabled_types  text[] NOT NULL DEFAULT '{}',
  dnd_until       timestamptz,
  updated_at      timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.client_errors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_rate_limits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_push_preferences ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.client_errors, public.admin_rate_limits, public.user_push_preferences
  FROM anon, authenticated;
GRANT ALL ON public.client_errors, public.admin_rate_limits, public.user_push_preferences
  TO service_role;
GRANT USAGE ON SEQUENCE public.client_errors_id_seq TO service_role;
-- Runs on every release, so both stay small.
DELETE FROM public.client_errors WHERE received_at < now() - interval '60 days';
DELETE FROM public.admin_rate_limits WHERE bucket_minute < now() - interval '1 day';

-- 8. "Zuletzt gesehen"
CREATE OR REPLACE FUNCTION public.touch_auth_presence() RETURNS boolean
LANGUAGE sql SECURITY DEFINER SET search_path = '' AS $$
  WITH me AS (
    UPDATE public.profiles SET last_seen_at = now() WHERE id = auth.uid() RETURNING 1
  )
  SELECT EXISTS (SELECT 1 FROM me);
$$;
REVOKE ALL ON FUNCTION public.touch_auth_presence() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.touch_auth_presence() TO authenticated;
