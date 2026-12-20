-- v213: which update each device runs, for the admin area.
-- One row per signed-in account (device sign-ins included): app version,
-- build time of the running code and a downloaded patch that waits for a
-- restart. Written only by the worker after it checked the token.
-- build_stamp (UTC seconds) is set by the release workflows; the row of the
-- newest update in update_history carries the same number.

ALTER TABLE public.update_history ADD COLUMN IF NOT EXISTS build_stamp bigint;

CREATE TABLE IF NOT EXISTS public.update_status (
  user_id       uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  app_version   text NOT NULL CHECK (app_version ~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$'),
  build_stamp   bigint NOT NULL DEFAULT 0 CHECK (build_stamp >= 0),
  patch         int CHECK (patch >= 0),
  active_since  timestamptz NOT NULL DEFAULT now(),
  pending_patch int CHECK (pending_patch >= 0),
  pending_at    timestamptz,
  seen_at       timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS update_status_seen_idx ON public.update_status (seen_at DESC);

ALTER TABLE public.update_status ENABLE ROW LEVEL SECURITY;
-- No policy: neither the app nor guests read or write the table directly.
REVOKE ALL ON public.update_status FROM anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.update_status TO service_role;

CREATE OR REPLACE FUNCTION public.save_update_status(
  p_user uuid, p_version text, p_stamp bigint, p_patch int, p_pending int)
RETURNS void LANGUAGE sql SECURITY INVOKER SET search_path = public AS $$
  INSERT INTO public.update_status AS t
    (user_id, app_version, build_stamp, patch, pending_patch, pending_at)
  VALUES (p_user, p_version, p_stamp, p_patch, p_pending,
          CASE WHEN p_pending IS NULL THEN NULL ELSE now() END)
  ON CONFLICT (user_id) DO UPDATE SET
    active_since = CASE
      WHEN (t.app_version, t.build_stamp, t.patch)
           IS DISTINCT FROM (excluded.app_version, excluded.build_stamp, excluded.patch)
      THEN now() ELSE t.active_since END,
    -- The time a patch arrived stays until another one arrives.
    pending_at = CASE
      WHEN excluded.pending_patch IS NULL THEN NULL
      WHEN t.pending_patch = excluded.pending_patch THEN t.pending_at
      ELSE now() END,
    app_version = excluded.app_version,
    build_stamp = excluded.build_stamp,
    patch = excluded.patch,
    pending_patch = excluded.pending_patch,
    seen_at = now();
$$;
REVOKE ALL ON FUNCTION public.save_update_status(uuid, text, bigint, int, int)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.save_update_status(uuid, text, bigint, int, int) TO service_role;
