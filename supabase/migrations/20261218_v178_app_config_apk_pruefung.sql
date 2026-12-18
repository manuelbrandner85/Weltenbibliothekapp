-- v178: Pruefsumme und Groesse der APK, damit die App jedes Update vor dem
-- Installieren prueft. Mehrfach ausfuehrbar.
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS apk_sha256 text
  CHECK (apk_sha256 IS NULL OR apk_sha256 ~ '^[0-9a-f]{64}$');
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS apk_size bigint
  CHECK (apk_size IS NULL OR apk_size > 0);
