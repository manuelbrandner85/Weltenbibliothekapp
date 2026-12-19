-- v208: Linking an older profile row to a sign-in, done by the team.
--
-- Profiles made before sign-ins existed carry only an old device id
-- (legacy_user_id). That id is no proof of ownership, so the server never
-- links such a row on its own (v205). Instead:
--   1. account_requests gets the type 'profile_link' and the row it is
--      about (target_profile_id); the worker files one when a save is
--      refused with link_required.
--   2. link_profile_auth_uid() links a row to a sign-in, server key only,
--      with all checks in one statement.

DO $$
BEGIN
  IF to_regclass('public.account_requests') IS NULL THEN RETURN; END IF;
  ALTER TABLE public.account_requests ADD COLUMN IF NOT EXISTS target_profile_id uuid;
  ALTER TABLE public.account_requests DROP CONSTRAINT IF EXISTS account_requests_type_chk;
  ALTER TABLE public.account_requests ADD CONSTRAINT account_requests_type_chk
    CHECK (type IN ('reactivation', 'appeal', 'self_deletion', 'profile_link'));
  -- One open request per sign-in and row.
  CREATE UNIQUE INDEX IF NOT EXISTS account_requests_one_open_link
    ON public.account_requests (user_id, target_profile_id)
    WHERE type = 'profile_link' AND status = 'pending';
  ALTER TABLE public.account_requests ENABLE ROW LEVEL SECURITY;
END $$;

-- Result: linked, not_found, not_legacy, already_linked, uid_has_profile,
-- no_user. Only the server key may call it.
CREATE OR REPLACE FUNCTION public.link_profile_auth_uid(p_profile_id uuid, p_auth_uid uuid)
RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE row_legacy text; row_uid uuid; hit boolean;
BEGIN
  -- Through the API only with the server key (the grants say the same).
  IF session_user = 'authenticator' AND NOT public.caller_is_service() THEN
    RAISE EXCEPTION 'not allowed' USING ERRCODE = '42501';
  END IF;
  IF p_profile_id IS NULL OR p_auth_uid IS NULL THEN RETURN 'not_found'; END IF;
  SELECT true, p.legacy_user_id, p.auth_uid INTO hit, row_legacy, row_uid
    FROM public.profiles p WHERE p.id = p_profile_id FOR UPDATE;
  IF hit IS NULL THEN RETURN 'not_found'; END IF;
  IF row_legacy IS NULL OR row_legacy = '' THEN RETURN 'not_legacy'; END IF;
  IF row_uid IS NOT NULL THEN RETURN 'already_linked'; END IF;
  IF NOT EXISTS (SELECT 1 FROM auth.users u WHERE u.id = p_auth_uid) THEN RETURN 'no_user'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles p
             WHERE p.id <> p_profile_id AND (p.id = p_auth_uid OR p.auth_uid = p_auth_uid)) THEN
    RETURN 'uid_has_profile';
  END IF;
  UPDATE public.profiles SET auth_uid = p_auth_uid WHERE id = p_profile_id;
  RETURN 'linked';
END $$;
REVOKE ALL ON FUNCTION public.link_profile_auth_uid(uuid, uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.link_profile_auth_uid(uuid, uuid) TO service_role;
