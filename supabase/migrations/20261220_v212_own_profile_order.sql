-- v212: The own profile is the one with a name.
--
-- A device sign-in creates a row with an automatic name. When an older,
-- named row is bound to the same sign-in (auth_uid, v205), that one is the
-- person's profile. Same rule as profileForUid() in workers/src/lib/actor.js.
-- Idempotent: safe to run several times. No data is changed.
CREATE OR REPLACE FUNCTION public.my_profile() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT to_jsonb(p) FROM public.profiles p
  WHERE auth.uid() IS NOT NULL AND (p.id = auth.uid() OR p.auth_uid = auth.uid())
  ORDER BY (p.id = auth.uid()
            AND COALESCE(p.username, '') <> ''
            AND p.username !~* '^user_[0-9a-f_]{8,}$') DESC,
           (p.auth_uid = auth.uid()) DESC NULLS LAST
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.my_profile() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_profile() TO authenticated;
