-- Security hardening (additive, idempotent).
-- 1. Pro-only Studio modules (data readiness, blueprints, SARPI integration
--    links): writes now require a Pro-or-higher plan in the database itself,
--    not only in the browser gate. Reads and deletes are unchanged.
-- 2. ERP verification status on benefits can only be set by the server-side
--    reconciliation workflow, never by a workspace member's own write.

CREATE OR REPLACE FUNCTION public.has_pro_write_access(_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.user_id = _user_id
      AND (
        p.entitlement_tier IN ('pro', 'enterprise')
        OR p.plan_type IN ('pro', 'enterprise', 'sovereign')
      )
      AND (p.entitlement_expires_at IS NULL OR p.entitlement_expires_at > now())
  ) OR public.is_admin_tier(_user_id);
$$;

REVOKE EXECUTE ON FUNCTION public.has_pro_write_access(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_pro_write_access(uuid) TO authenticated, service_role;

-- data_readiness_assessments ------------------------------------------------
DROP POLICY IF EXISTS "Members access data readiness" ON public.data_readiness_assessments;
DROP POLICY IF EXISTS "Members read data readiness" ON public.data_readiness_assessments;
DROP POLICY IF EXISTS "Members delete data readiness" ON public.data_readiness_assessments;
DROP POLICY IF EXISTS "Pro members insert data readiness" ON public.data_readiness_assessments;
DROP POLICY IF EXISTS "Pro members update data readiness" ON public.data_readiness_assessments;
CREATE POLICY "Members read data readiness"
  ON public.data_readiness_assessments FOR SELECT TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members delete data readiness"
  ON public.data_readiness_assessments FOR DELETE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Pro members insert data readiness"
  ON public.data_readiness_assessments FOR INSERT TO authenticated
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));
CREATE POLICY "Pro members update data readiness"
  ON public.data_readiness_assessments FOR UPDATE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id)
         AND public.has_pro_write_access(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));

-- blueprints ----------------------------------------------------------------
DROP POLICY IF EXISTS "Members access blueprints" ON public.blueprints;
DROP POLICY IF EXISTS "Members read blueprints" ON public.blueprints;
DROP POLICY IF EXISTS "Members delete blueprints" ON public.blueprints;
DROP POLICY IF EXISTS "Pro members insert blueprints" ON public.blueprints;
DROP POLICY IF EXISTS "Pro members update blueprints" ON public.blueprints;
CREATE POLICY "Members read blueprints"
  ON public.blueprints FOR SELECT TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members delete blueprints"
  ON public.blueprints FOR DELETE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Pro members insert blueprints"
  ON public.blueprints FOR INSERT TO authenticated
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));
CREATE POLICY "Pro members update blueprints"
  ON public.blueprints FOR UPDATE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id)
         AND public.has_pro_write_access(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));

-- integration_links ---------------------------------------------------------
DROP POLICY IF EXISTS "Members access integration links" ON public.integration_links;
DROP POLICY IF EXISTS "Members read integration links" ON public.integration_links;
DROP POLICY IF EXISTS "Members delete integration links" ON public.integration_links;
DROP POLICY IF EXISTS "Pro members insert integration links" ON public.integration_links;
DROP POLICY IF EXISTS "Pro members update integration links" ON public.integration_links;
CREATE POLICY "Members read integration links"
  ON public.integration_links FOR SELECT TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members delete integration links"
  ON public.integration_links FOR DELETE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Pro members insert integration links"
  ON public.integration_links FOR INSERT TO authenticated
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));
CREATE POLICY "Pro members update integration links"
  ON public.integration_links FOR UPDATE TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id)
         AND public.has_pro_write_access(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id)
              AND public.has_pro_write_access(auth.uid()));

-- use_case_benefits: ERP verification is server-owned -------------------------
-- Runs as the calling role (not SECURITY DEFINER) so current_user tells a
-- member's write ('authenticated') apart from the reconciliation workflow.
CREATE OR REPLACE FUNCTION public.guard_benefit_erp_verification()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  IF current_user NOT IN ('authenticated', 'anon') THEN
    RETURN NEW;
  END IF;

  IF TG_OP = 'INSERT' THEN
    NEW.erp_verification_status :=
      CASE WHEN NEW.erp_system IS NOT NULL AND NEW.erp_reference IS NOT NULL
           THEN 'pending' ELSE 'not_configured' END;
    NEW.erp_last_verified_at := NULL;
    RETURN NEW;
  END IF;

  IF NEW.erp_system IS DISTINCT FROM OLD.erp_system
     OR NEW.erp_reference IS DISTINCT FROM OLD.erp_reference THEN
    -- The ERP reference changed, so any earlier verification no longer applies.
    NEW.erp_verification_status :=
      CASE WHEN NEW.erp_system IS NOT NULL AND NEW.erp_reference IS NOT NULL
           THEN 'pending' ELSE 'not_configured' END;
    NEW.erp_last_verified_at := NULL;
  ELSE
    NEW.erp_verification_status := OLD.erp_verification_status;
    NEW.erp_last_verified_at := OLD.erp_last_verified_at;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_use_case_benefits_erp_guard ON public.use_case_benefits;
CREATE TRIGGER trg_use_case_benefits_erp_guard
BEFORE INSERT OR UPDATE ON public.use_case_benefits
FOR EACH ROW EXECUTE FUNCTION public.guard_benefit_erp_verification();
