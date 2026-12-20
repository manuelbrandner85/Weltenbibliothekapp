-- v229: every field the profile form saves has its column. v94, v104 and v96
-- were never on the list of applied files. Idempotent, deletes nothing.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS avatar_emoji text,
  ADD COLUMN IF NOT EXISTS bio text,
  ADD COLUMN IF NOT EXISTS birth_date date,
  ADD COLUMN IF NOT EXISTS birth_time time,
  ADD COLUMN IF NOT EXISTS birth_place text,
  ADD COLUMN IF NOT EXISTS birth_latitude numeric(9, 6),
  ADD COLUMN IF NOT EXISTS birth_longitude numeric(9, 6),
  ADD COLUMN IF NOT EXISTS timezone_offset_hours numeric(4, 2),
  ADD COLUMN IF NOT EXISTS birth_time_unknown boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS gender text,
  ADD COLUMN IF NOT EXISTS birth_first_name text,
  ADD COLUMN IF NOT EXISTS birth_middle_names text,
  ADD COLUMN IF NOT EXISTS birth_last_name text,
  ADD COLUMN IF NOT EXISTS numerology_push_enabled boolean DEFAULT true;

DO $$
BEGIN
  IF to_regclass('public.notification_queue') IS NOT NULL THEN
    ALTER TABLE public.notification_queue
      ADD COLUMN IF NOT EXISTS scheduled_at timestamptz,
      ADD COLUMN IF NOT EXISTS legacy_user_id text;
  END IF;
  IF to_regclass('public.push_subscriptions') IS NOT NULL THEN
    ALTER TABLE public.push_subscriptions ADD COLUMN IF NOT EXISTS legacy_user_id text;
  END IF;
  -- The names at birth stay private, the other new columns are readable.
  IF to_regprocedure('public.apply_profile_column_grants()') IS NOT NULL THEN
    PERFORM public.apply_profile_column_grants();
  END IF;
END $$;

NOTIFY pgrst, 'reload schema';
