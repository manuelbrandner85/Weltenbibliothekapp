-- v71: Rollen auf profiles vergibt nur der Server.
-- Aufrufe aus der App (anon, authenticated) koennen die Rolle nicht setzen
-- und den Hauptnamen nicht uebernehmen. Bestehende Rollen bleiben.
CREATE OR REPLACE FUNCTION public.auto_set_admin_role()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_reserved boolean := COALESCE(lower(trim(NEW.username)) = 'weltenbibliothek', false);
BEGIN
  IF COALESCE(auth.role(), '') IN ('anon', 'authenticated') THEN
    IF TG_OP = 'INSERT' THEN
      NEW.role := 'user';
      IF v_reserved THEN
        RAISE EXCEPTION 'Dieser Benutzername ist vergeben.' USING ERRCODE = '23505';
      END IF;
    ELSE
      NEW.role := OLD.role;
      IF v_reserved AND NEW.username IS DISTINCT FROM OLD.username THEN
        RAISE EXCEPTION 'Dieser Benutzername ist vergeben.' USING ERRCODE = '23505';
      END IF;
    END IF;
  ELSIF v_reserved AND NOT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE lower(trim(p.username)) = 'weltenbibliothek' AND p.id <> NEW.id
  ) THEN
    NEW.role := 'root_admin';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_auto_admin_role ON public.profiles;
CREATE TRIGGER trg_auto_admin_role
  BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.auto_set_admin_role();
