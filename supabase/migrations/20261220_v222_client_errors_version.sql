-- Errors of the phones also carry the version of the app. Safe to run again.
ALTER TABLE public.client_errors ADD COLUMN IF NOT EXISTS app_version text;
ALTER TABLE public.client_errors ADD COLUMN IF NOT EXISTS build_stamp bigint;
