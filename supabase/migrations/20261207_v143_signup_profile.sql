-- v143: Profil zu jeder neuen Anmeldung, auch ohne E-Mail (Geraete-Anmeldung).
-- Einzige Stelle fuer handle_new_user. Ein Fehler beim Profil darf die
-- Anmeldung nie verhindern.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_name text := NULLIF(trim(COALESCE(
    NEW.raw_user_meta_data->>'username',
    split_part(NEW.email, '@', 1))), '');
  v_shown text := COALESCE(NULLIF(trim(NEW.raw_user_meta_data->>'display_name'), ''), v_name);
  v_try text;
BEGIN
  IF lower(v_name) = 'weltenbibliothek' THEN
    v_name := NULL;
  END IF;

  -- Ohne Namen bleibt er leer, damit der Nutzer ihn spaeter selbst setzen
  -- kann. Geht das nicht (Name vergeben, Pflichtfeld), kommt ein Ersatzname.
  FOREACH v_try IN ARRAY ARRAY[v_name, NULL, 'user_' || replace(NEW.id::text, '-', '')]
  LOOP
    BEGIN
      INSERT INTO public.profiles (id, username, display_name, role, world)
      VALUES (NEW.id, v_try, COALESCE(v_shown, v_try), 'user', 'materie')
      ON CONFLICT (id) DO NOTHING;
      RETURN NEW;
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'handle_new_user: % (%)', SQLERRM, SQLSTATE;
    END;
  END LOOP;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
