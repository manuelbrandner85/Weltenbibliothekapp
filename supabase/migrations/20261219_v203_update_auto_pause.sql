-- v203: Automatische Pause des Stufen-Rollouts (Weltenbibliothek 7.0, Nr. 26).
-- Zaehlt nur Rueckmeldungen, die an ein geprueftes, angemeldetes Konto
-- gebunden sind: eine je Konto und Version, Konto aelter als 7 Tage, nicht
-- gesperrt, keine anonyme Geraete-Anmeldung. Die Automatik haelt nur an
-- (rollout_paused); sie setzt nie zurueck und aendert nie die Mindestversion.
-- Mehrfach ausfuehrbar. Nur der Worker (service_role) darf schreiben/lesen.

ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused_by text;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused_at timestamptz;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_resumed_at timestamptz;

CREATE TABLE IF NOT EXISTS public.update_verified_reports (
  user_id    uuid NOT NULL,
  to_version text NOT NULL CHECK (to_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'),
  outcome    text NOT NULL CHECK (outcome IN ('installed', 'failed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, to_version)
);
CREATE INDEX IF NOT EXISTS update_verified_reports_version_idx
  ON public.update_verified_reports (to_version, created_at);

ALTER TABLE public.update_verified_reports ENABLE ROW LEVEL SECURITY;
-- No policies: anon and authenticated see and write nothing.
REVOKE ALL ON public.update_verified_reports FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT ON public.update_verified_reports TO service_role;

-- Rule (one place, used by the function below and shown in the admin view):
--   counted: reports for app_config.latest_version made after the last
--            resume by the admin (rollout_resumed_at), one per account.
--   pause when failed >= 5 AND failed * 100 >= 20 * (failed + installed).
CREATE OR REPLACE FUNCTION public.update_report_verified(
  p_user uuid, p_to_version text, p_outcome text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  c_min_fails     CONSTANT int := 5;
  c_min_rate      CONSTANT int := 20;
  c_min_age       CONSTANT interval := interval '7 days';
  v_kind    text;
  v_cfg     record;
  v_prof    record;
  v_anon    boolean;
  v_fails   int;
  v_total   int;
  v_reason  text;
  v_paused  boolean := false;
BEGIN
  IF p_user IS NULL OR p_to_version IS NULL
     OR p_to_version !~ '^[0-9]+\.[0-9]+\.[0-9]+$' THEN
    RETURN jsonb_build_object('error', 'invalid');
  END IF;
  v_kind := CASE
    WHEN p_outcome = 'installed' THEN 'installed'
    WHEN p_outcome IN ('download_failed', 'verify_failed', 'install_failed') THEN 'failed'
    ELSE NULL END;
  IF v_kind IS NULL THEN
    RETURN jsonb_build_object('counted', false);
  END IF;

  -- Account checks: real account (not an anonymous device sign-in), older
  -- than 7 days, not banned.
  SELECT COALESCE((to_jsonb(u) ->> 'is_anonymous')::boolean, false) INTO v_anon
    FROM auth.users u WHERE u.id = p_user;
  IF NOT FOUND OR v_anon THEN
    RETURN jsonb_build_object('counted', false);
  END IF;
  SELECT p.created_at, COALESCE(p.is_banned, false) AS banned INTO v_prof
    FROM public.profiles p WHERE p.id = p_user;
  IF NOT FOUND OR v_prof.banned OR v_prof.created_at IS NULL
     OR v_prof.created_at > now() - c_min_age THEN
    RETURN jsonb_build_object('counted', false);
  END IF;

  -- Only the version that is being rolled out right now.
  SELECT latest_version, rollout_paused, rollout_resumed_at INTO v_cfg
    FROM public.app_config WHERE platform = 'android';
  IF NOT FOUND OR v_cfg.latest_version IS DISTINCT FROM p_to_version THEN
    RETURN jsonb_build_object('counted', false);
  END IF;

  INSERT INTO public.update_verified_reports (user_id, to_version, outcome)
  VALUES (p_user, p_to_version, v_kind)
  ON CONFLICT (user_id, to_version) DO NOTHING;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('counted', false);
  END IF;

  IF v_cfg.rollout_paused THEN
    RETURN jsonb_build_object('counted', true, 'paused', false);
  END IF;

  SELECT count(*) FILTER (WHERE outcome = 'failed'), count(*)
    INTO v_fails, v_total
    FROM public.update_verified_reports
   WHERE to_version = p_to_version
     AND created_at > COALESCE(v_cfg.rollout_resumed_at, '-infinity'::timestamptz);

  IF v_fails >= c_min_fails AND v_fails * 100 >= c_min_rate * v_total THEN
    v_reason := format('Automatisch angehalten: %s Geräte melden Probleme mit %s',
                       v_fails, p_to_version);
    UPDATE public.app_config
       SET rollout_paused = true,
           rollout_paused_reason = v_reason,
           rollout_paused_by = 'auto',
           rollout_paused_at = now()
     WHERE platform = 'android'
       AND rollout_paused = false
       AND latest_version = p_to_version;
    v_paused := FOUND;
    IF v_paused AND to_regclass('public.admin_audit_log') IS NOT NULL THEN
      EXECUTE 'INSERT INTO public.admin_audit_log (admin_username, action, target_identity, details)
               VALUES ($1, $2, $3, $4)'
        USING 'Automatik', 'update_rollout_auto_pause', 'android',
              jsonb_build_object('version', p_to_version, 'failed', v_fails,
                                 'total', v_total, 'reason', v_reason);
    END IF;
  END IF;

  RETURN jsonb_build_object('counted', true, 'paused', v_paused);
END;
$$;

REVOKE ALL ON FUNCTION public.update_report_verified(uuid, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_report_verified(uuid, text, text) TO service_role;
