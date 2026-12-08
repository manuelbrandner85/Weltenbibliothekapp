-- v145: Verwaltete Spalten in profiles pflegt nur der Server.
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
  ELSE
    NEW.role := OLD.role;
    NEW.is_banned := OLD.is_banned;
    NEW.shadow_banned := OLD.shadow_banned;
    NEW.muted_until := OLD.muted_until;
    NEW.legacy_user_id := OLD.legacy_user_id;
    NEW.username := COALESCE(NEW.username, OLD.username);
  END IF;
  RETURN NEW;
END $$;
-- Last in alphabetical order, so it runs after the other BEFORE triggers.
DROP TRIGGER IF EXISTS zz_keep_managed_columns ON public.profiles;
CREATE TRIGGER zz_keep_managed_columns BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.keep_managed_profile_columns();
