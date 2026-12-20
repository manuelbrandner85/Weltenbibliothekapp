-- The optional fields of the profile can be saved, also empty (v229).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text);
CREATE TABLE public.notification_queue (id uuid PRIMARY KEY);
INSERT INTO public.profiles VALUES ('00000000-0000-0000-0000-000000000001', 'Anna');

\ir ../migrations/20261220_v229_profile_columns.sql
\ir ../migrations/20261220_v229_profile_columns.sql

UPDATE public.profiles SET birth_first_name = NULL, birth_middle_names = NULL, birth_last_name = 'Tal';
INSERT INTO public.notification_queue (id, scheduled_at, legacy_user_id)
  VALUES ('00000000-0000-0000-0000-000000000002', now(), 'x');
DO $$
BEGIN
  ASSERT (SELECT username = 'Anna' AND birth_last_name = 'Tal' AND NOT birth_time_unknown
    FROM public.profiles), 'row kept, new fields saved';
END $$;
