-- v147: Wer nur einen automatischen Ersatznamen hat, kann seinen eigenen setzen.
CREATE OR REPLACE FUNCTION public.enforce_username_immutability()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public, pg_temp AS $$
DECLARE
  v_caller_role TEXT;
  v_has_approval BOOLEAN;
BEGIN
  -- Username unveraendert? Nichts zu tun.
  IF OLD.username IS NULL OR NEW.username IS NULL THEN
    RETURN NEW;
  END IF;
  IF OLD.username = NEW.username THEN
    RETURN NEW;
  END IF;

  -- Automatisch vergebener Ersatzname: der eigene Name darf ihn abloesen.
  IF OLD.username ~ '^user_([0-9]+|[0-9a-f]{32})$' THEN
    RETURN NEW;
  END IF;

  -- Service-Role darf alles
  IF auth.role() = 'service_role' THEN
    RETURN NEW;
  END IF;

  -- Caller-Role ermitteln (eigene Profil-Zeile)
  SELECT role INTO v_caller_role
  FROM public.profiles
  WHERE id = auth.uid();

  -- Root-Admin darf alles
  IF v_caller_role = 'root_admin' THEN
    RETURN NEW;
  END IF;

  -- Sonst: pruefen ob ein approved Change-Request existiert
  SELECT EXISTS (
    SELECT 1 FROM public.username_change_requests
    WHERE profile_id = NEW.id
      AND requested_username = NEW.username
      AND status = 'approved'
      AND decided_at > NOW() - INTERVAL '7 days'
  ) INTO v_has_approval;

  IF NOT v_has_approval THEN
    RAISE EXCEPTION 'Username-Aenderung erfordert Admin-Approval. '
                    'Stelle einen Antrag via /api/profile/username-change-request.';
  END IF;

  RETURN NEW;
END;
$$;
