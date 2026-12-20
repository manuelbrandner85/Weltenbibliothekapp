-- v220: The team can reconnect an account after a new installation.
--
-- Every device sign-in creates a nameless profile row, so linking always
-- ended in uid_has_profile (v208), and accounts made with a sign-in of their
-- own could not be linked at all. Now:
--   * the device's own nameless row no longer counts as a profile,
--   * member accounts with or without an old device id can be linked,
--     also again after the next new installation,
--   * team accounts are never linked this way (they use their password).
-- Runs on every release, so every step can be repeated.
CREATE OR REPLACE FUNCTION public.link_profile_auth_uid(p_profile_id uuid, p_auth_uid uuid)
RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE row_role text; row_uid uuid; hit boolean;
BEGIN
  -- Through the API only with the server key (the grants say the same).
  IF session_user = 'authenticator' AND NOT public.caller_is_service() THEN
    RAISE EXCEPTION 'not allowed' USING ERRCODE = '42501';
  END IF;
  IF p_profile_id IS NULL OR p_auth_uid IS NULL THEN RETURN 'not_found'; END IF;
  SELECT true, p.role, p.auth_uid INTO hit, row_role, row_uid
    FROM public.profiles p WHERE p.id = p_profile_id FOR UPDATE;
  IF hit IS NULL THEN RETURN 'not_found'; END IF;
  IF COALESCE(row_role, 'user') <> 'user' THEN RETURN 'team_account'; END IF;
  IF p_profile_id = p_auth_uid OR row_uid = p_auth_uid THEN RETURN 'linked'; END IF;
  IF NOT EXISTS (SELECT 1 FROM auth.users u WHERE u.id = p_auth_uid) THEN RETURN 'no_user'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles p
             WHERE p.id <> p_profile_id
               AND (p.auth_uid = p_auth_uid
                    OR (p.id = p_auth_uid AND COALESCE(p.username, '') <> ''
                        AND p.username !~* '^user_[0-9a-f_]{8,}$'))) THEN
    RETURN 'uid_has_profile';
  END IF;
  UPDATE public.profiles SET auth_uid = p_auth_uid WHERE id = p_profile_id;
  -- The nameless row of the device must not show the same name once more.
  UPDATE public.profiles SET display_name = username
    WHERE id = p_auth_uid AND display_name IS DISTINCT FROM username;
  RETURN 'linked';
END $$;
REVOKE ALL ON FUNCTION public.link_profile_auth_uid(uuid, uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.link_profile_auth_uid(uuid, uuid) TO service_role;
