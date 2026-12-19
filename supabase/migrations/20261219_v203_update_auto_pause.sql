-- v203: Automatische Pause des Stufen-Rollouts (Weltenbibliothek 7.0, Nr. 26).
-- Zaehlt nur Rueckmeldungen, die an ein geprueftes, angemeldetes Konto
-- gebunden sind: echtes Konto (keine anonyme Geraete-Anmeldung, E-Mail
-- bestaetigt), laut auth.users aelter als 7 Tage, nicht gesperrt, und dem
-- der Server diese Version vorher angeboten hat (eigene Stufe aus der
-- Konto-Kennung, nicht vom Geraet gewaehlt). Eine Meldung je Konto und
-- Version. Die Automatik haelt nur an (rollout_paused); sie setzt nie zurueck
-- und aendert nie die Mindestversion. Jede Pause steht im Admin-Protokoll.
-- Mehrfach ausfuehrbar. Nur der Worker (service_role) darf schreiben/lesen.

ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused_by text;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_paused_at timestamptz;
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_resumed_at timestamptz;

-- Versions the server offered to an account (POST /api/updates/offer).
-- forced: offered only because the device says it is below min_version.
-- The device names its own version, so forced offers never count for the
-- automatic pause; only staged offers (bucket from the account id) do.
CREATE TABLE IF NOT EXISTS public.update_offers (
  user_id    uuid NOT NULL,
  to_version text NOT NULL CHECK (to_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'),
  forced     boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, to_version)
);
ALTER TABLE public.update_offers ADD COLUMN IF NOT EXISTS forced boolean NOT NULL DEFAULT false;
CREATE INDEX IF NOT EXISTS update_offers_version_idx
  ON public.update_offers (to_version);

CREATE TABLE IF NOT EXISTS public.update_verified_reports (
  user_id    uuid NOT NULL,
  to_version text NOT NULL CHECK (to_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'),
  outcome    text NOT NULL CHECK (outcome IN ('installed', 'failed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, to_version)
);
CREATE INDEX IF NOT EXISTS update_verified_reports_version_idx
  ON public.update_verified_reports (to_version, created_at);

-- No policies: anon and authenticated see and write nothing.
ALTER TABLE public.update_offers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.update_verified_reports ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.update_offers FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.update_verified_reports FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT ON public.update_offers TO service_role;
GRANT SELECT, INSERT ON public.update_verified_reports TO service_role;

-- profiles.created_at is kept by the server as well (age is read from
-- auth.users anyway). Same function as v145 plus created_at.
CREATE OR REPLACE FUNCTION public.keep_managed_profile_columns() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user NOT IN ('anon', 'authenticated') THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'INSERT' THEN
    NEW.role := 'user';
    NEW.is_banned := false;
    NEW.shadow_banned := false;
    NEW.muted_until := NULL;
    NEW.legacy_user_id := NULL;
    NEW.created_at := now();
  ELSE
    NEW.role := OLD.role;
    NEW.is_banned := OLD.is_banned;
    NEW.shadow_banned := OLD.shadow_banned;
    NEW.muted_until := OLD.muted_until;
    NEW.legacy_user_id := OLD.legacy_user_id;
    NEW.username := COALESCE(NEW.username, OLD.username);
    NEW.created_at := OLD.created_at;
  END IF;
  RETURN NEW;
END $$;

-- Real, confirmed, aged, not banned account.
CREATE OR REPLACE FUNCTION public.update_account_qualifies(p_user uuid)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  c_min_age CONSTANT interval := interval '7 days';
  u jsonb;
BEGIN
  SELECT to_jsonb(x) INTO u FROM auth.users x WHERE x.id = p_user;
  IF u IS NULL THEN RETURN false; END IF;
  IF COALESCE((u ->> 'is_anonymous')::boolean, false) THEN RETURN false; END IF;
  IF u ->> 'email_confirmed_at' IS NULL THEN RETURN false; END IF;
  IF u ->> 'created_at' IS NULL
     OR (u ->> 'created_at')::timestamptz > now() - c_min_age THEN
    RETURN false;
  END IF;
  IF COALESCE((u ->> 'banned_until')::timestamptz > now(), false) THEN RETURN false; END IF;
  RETURN EXISTS (SELECT 1 FROM public.profiles p
                  WHERE p.id = p_user AND NOT COALESCE(p.is_banned, false));
END;
$$;

-- Bucket 0..99 of an account, from its id (the device cannot choose it).
CREATE OR REPLACE FUNCTION public.update_account_bucket(p_user uuid)
RETURNS int
LANGUAGE sql
IMMUTABLE
SET search_path = public, pg_temp
AS $$
  SELECT ((('x' || substr(md5(p_user::text), 1, 8))::bit(32)::bigint) % 100)::int
$$;

CREATE OR REPLACE FUNCTION public.update_version_lt(a text, b text)
RETURNS boolean
LANGUAGE sql
IMMUTABLE
SET search_path = public, pg_temp
AS $$
  SELECT string_to_array(a, '.')::int[] < string_to_array(b, '.')::int[]
$$;

-- Records that the server offers p_to_version to the account. Same stages
-- as the app: 5 % (first 6 h), 25 % (24 h), 50 % (48 h), then 100 %, capped
-- by rollout_percent; a forced update (below min_version) is always offered.
CREATE OR REPLACE FUNCTION public.update_offer_verified(
  p_user uuid, p_from_version text, p_to_version text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_cfg      record;
  v_released timestamptz;
  v_stage    int := 100;
  v_hours    double precision;
  v_forced   boolean;
BEGIN
  IF p_user IS NULL
     OR p_to_version IS NULL OR p_to_version !~ '^[0-9]+\.[0-9]+\.[0-9]+$'
     OR p_from_version IS NULL OR p_from_version !~ '^[0-9]+\.[0-9]+\.[0-9]+$' THEN
    RETURN jsonb_build_object('error', 'invalid');
  END IF;
  SELECT latest_version, min_version, rollout_percent, rollout_paused, update_manifest
    INTO v_cfg FROM public.app_config WHERE platform = 'android';
  IF NOT FOUND OR v_cfg.latest_version IS DISTINCT FROM p_to_version
     OR NOT update_version_lt(p_from_version, p_to_version)
     OR NOT update_account_qualifies(p_user) THEN
    RETURN jsonb_build_object('offered', false);
  END IF;
  v_forced := v_cfg.min_version IS NOT NULL AND v_cfg.min_version ~ '^[0-9]+\.[0-9]+\.[0-9]+$'
              AND update_version_lt(p_from_version, v_cfg.min_version);
  IF NOT v_forced THEN
    IF v_cfg.rollout_paused THEN
      RETURN jsonb_build_object('offered', false);
    END IF;
    BEGIN
      v_released := (v_cfg.update_manifest::jsonb ->> 'releasedAt')::timestamptz;
    EXCEPTION WHEN OTHERS THEN
      v_released := NULL;
    END;
    IF v_released IS NOT NULL THEN
      v_hours := extract(epoch FROM now() - v_released) / 3600;
      v_stage := CASE WHEN v_hours < 6 THEN 5 WHEN v_hours < 24 THEN 25
                      WHEN v_hours < 48 THEN 50 ELSE 100 END;
    END IF;
    IF update_account_bucket(p_user) >= least(v_stage, COALESCE(v_cfg.rollout_percent, 100)) THEN
      RETURN jsonb_build_object('offered', false);
    END IF;
  END IF;
  -- A later staged offer turns a forced one into a staged one, never back.
  INSERT INTO public.update_offers AS o (user_id, to_version, forced)
  VALUES (p_user, p_to_version, v_forced)
  ON CONFLICT (user_id, to_version) DO UPDATE SET forced = false
    WHERE o.forced AND NOT EXCLUDED.forced;
  RETURN jsonb_build_object('offered', true);
END;
$$;

-- Rule (one place, used below and shown in the admin view), for the version
-- being rolled out, counting reports after the last resume (rollout_resumed_at),
-- one per account, only from accounts that were offered the version before
-- in a stage (forced offers do not count, neither as report nor in the cohort):
--   pause when failed >= greatest(5, ceil(2 % of the accounts offered))
--          and failed * 100 >= 20 * (failed + installed).
CREATE OR REPLACE FUNCTION public.update_report_verified(
  p_user uuid, p_to_version text, p_outcome text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  c_min_fails     CONSTANT int := 5;
  c_cohort_pct    CONSTANT int := 2;
  c_min_rate      CONSTANT int := 20;
  v_kind    text;
  v_cfg     record;
  v_offered int;
  v_need    int;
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
  IF v_kind IS NULL OR NOT update_account_qualifies(p_user) THEN
    RETURN jsonb_build_object('counted', false);
  END IF;

  -- Only the version that is being rolled out right now ...
  SELECT latest_version, rollout_paused, rollout_resumed_at INTO v_cfg
    FROM public.app_config WHERE platform = 'android';
  IF NOT FOUND OR v_cfg.latest_version IS DISTINCT FROM p_to_version THEN
    RETURN jsonb_build_object('counted', false);
  END IF;
  -- ... and only when the server offered it to this account before, in a
  -- rollout stage (not forced: the device names its own old version).
  IF NOT EXISTS (SELECT 1 FROM public.update_offers o
                  WHERE o.user_id = p_user AND o.to_version = p_to_version
                    AND NOT o.forced AND o.created_at < now()) THEN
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

  SELECT count(*) INTO v_offered FROM public.update_offers
   WHERE to_version = p_to_version AND NOT forced;
  v_need := greatest(c_min_fails, ceil(v_offered * c_cohort_pct / 100.0)::int);

  SELECT count(*) FILTER (WHERE outcome = 'failed'), count(*)
    INTO v_fails, v_total
    FROM public.update_verified_reports
   WHERE to_version = p_to_version
     AND created_at > COALESCE(v_cfg.rollout_resumed_at, '-infinity'::timestamptz);

  IF v_fails >= v_need AND v_fails * 100 >= c_min_rate * v_total THEN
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
    IF v_paused THEN
      -- The admin is always told: audit row, shown in the update centre.
      INSERT INTO public.admin_audit_log (admin_username, action, target_identity, details)
      VALUES ('Automatik', 'update_rollout_auto_pause', 'android',
              jsonb_build_object('version', p_to_version, 'failed', v_fails,
                                 'total', v_total, 'offered', v_offered,
                                 'needed', v_need, 'reason', v_reason));
    END IF;
  END IF;

  RETURN jsonb_build_object('counted', true, 'paused', v_paused);
END;
$$;

REVOKE ALL ON FUNCTION public.update_account_qualifies(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_account_bucket(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_version_lt(text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_offer_verified(uuid, text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_report_verified(uuid, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_account_qualifies(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_account_bucket(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_version_lt(text, text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_offer_verified(uuid, text, text) TO service_role;
GRANT EXECUTE ON FUNCTION public.update_report_verified(uuid, text, text) TO service_role;
