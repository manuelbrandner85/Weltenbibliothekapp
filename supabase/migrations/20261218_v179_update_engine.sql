-- v179: signiertes Update-Verzeichnis, stufenweiser Rollout und anonyme
-- Update-Rueckmeldungen. Mehrfach ausfuehrbar.

ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS update_manifest text;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS update_signature text;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_percent smallint
  NOT NULL DEFAULT 100 CHECK (rollout_percent BETWEEN 0 AND 100);
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused boolean
  NOT NULL DEFAULT false;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused_reason text;

-- Anonyme Rueckmeldungen: nur Versionen und Ergebnis, keine Nutzer- oder
-- Geraetekennung. Die App darf nur einfuegen, nicht lesen.
CREATE TABLE IF NOT EXISTS public.update_reports (
  id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  created_at   timestamptz NOT NULL DEFAULT now(),
  from_version text NOT NULL CHECK (from_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'),
  to_version   text NOT NULL CHECK (to_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'),
  outcome      text NOT NULL CHECK (outcome IN ('installed','download_failed',
                 'verify_failed','install_failed','permission_missing','manifest_invalid')),
  reason       text CHECK (reason IS NULL OR length(reason) <= 120)
);
CREATE INDEX IF NOT EXISTS update_reports_version_idx
  ON public.update_reports (to_version, created_at DESC);

ALTER TABLE public.update_reports ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "update_reports_insert" ON public.update_reports;
CREATE POLICY "update_reports_insert" ON public.update_reports
  FOR INSERT TO anon, authenticated WITH CHECK (true);
REVOKE SELECT, UPDATE, DELETE ON public.update_reports FROM anon, authenticated;
GRANT INSERT ON public.update_reports TO anon, authenticated;

-- Kein automatischer Rollout-Stopp aus diesen Meldungen: sie sind anonym
-- und koennten gefaelscht werden. rollout_paused setzt nur der Admin.
DROP TRIGGER IF EXISTS update_reports_watch ON public.update_reports;
DROP FUNCTION IF EXISTS public.update_reports_watch();
