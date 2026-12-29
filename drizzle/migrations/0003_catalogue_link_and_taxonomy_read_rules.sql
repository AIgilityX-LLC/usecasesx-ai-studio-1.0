DO $$
DECLARE
  t text;
  pub text;
  mine text;
  mods text := '((select public.has_role((select auth.uid()), ''admin''::public.app_role)) OR (select public.has_role((select auth.uid()), ''moderator''::public.app_role)))';
BEGIN
  -- 1. Catalogue link tables
  FOREACH t IN ARRAY ARRAY[
    'use_case_industries','use_case_capabilities','use_case_business_functions',
    'use_case_countries','use_case_gov_functions','use_case_processes','use_case_strategic_themes'
  ] LOOP
    pub := format('EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = %I.use_case_id AND u.status = ''published''::public.use_case_status)', t);
    mine := format('EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = %I.use_case_id AND u.submitted_by = (select auth.uid()))', t);

    EXECUTE format('GRANT SELECT ON public.%I TO anon', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);

    EXECUTE format('CREATE POLICY "Visitors read links of published use cases" ON public.%I FOR SELECT TO anon USING (%s)', t, pub);
    EXECUTE format('CREATE POLICY "Members read published or own links" ON public.%I FOR SELECT TO authenticated USING (%s OR %s OR %s)', t, pub, mine, mods);
    EXECUTE format('CREATE POLICY "Authors and moderators add links" ON public.%I FOR INSERT TO authenticated WITH CHECK (%s OR %s)', t, mine, mods);
    EXECUTE format('CREATE POLICY "Authors and moderators update links" ON public.%I FOR UPDATE TO authenticated USING (%s OR %s) WITH CHECK (%s OR %s)', t, mine, mods, mine, mods);
    EXECUTE format('CREATE POLICY "Authors and moderators remove links" ON public.%I FOR DELETE TO authenticated USING (%s OR %s)', t, mine, mods);
  END LOOP;

  -- 2. Category lists
  FOREACH t IN ARRAY ARRAY[
    'taxonomy_processes','taxonomy_lifecycle_stages','taxonomy_risk_levels',
    'taxonomy_strategic_themes','taxonomy_value_themes'
  ] LOOP
    EXECUTE format('GRANT SELECT ON public.%I TO anon', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);

    EXECUTE format('CREATE POLICY "Visitors read published entries" ON public.%I FOR SELECT TO anon USING (is_published = true)', t);
    EXECUTE format('CREATE POLICY "Members read published or own organization entries" ON public.%I FOR SELECT TO authenticated USING (is_published = true OR (organization_id IS NOT NULL AND organization_id = (select public.user_org_id((select auth.uid())))) OR %s)', t, mods);
    EXECUTE format('CREATE POLICY "Moderators add entries" ON public.%I FOR INSERT TO authenticated WITH CHECK (%s)', t, mods);
    EXECUTE format('CREATE POLICY "Moderators update entries" ON public.%I FOR UPDATE TO authenticated USING (%s) WITH CHECK (%s)', t, mods, mods);
    EXECUTE format('CREATE POLICY "Moderators remove entries" ON public.%I FOR DELETE TO authenticated USING (%s)', t, mods);
  END LOOP;

  -- 3. Workspace use case link tables
  FOREACH t IN ARRAY ARRAY[
    'ai_use_case_org_units','ai_use_case_processes','ai_use_case_strategic_themes','ai_use_case_value_themes'
  ] LOOP
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);

    EXECUTE format('CREATE POLICY "Organization members read use case links" ON public.%I FOR SELECT TO authenticated USING (public.user_can_access_use_case((select auth.uid()), use_case_id))', t);
    EXECUTE format('CREATE POLICY "Organization members add use case links" ON public.%I FOR INSERT TO authenticated WITH CHECK (public.user_can_access_use_case((select auth.uid()), use_case_id))', t);
    EXECUTE format('CREATE POLICY "Organization members update use case links" ON public.%I FOR UPDATE TO authenticated USING (public.user_can_access_use_case((select auth.uid()), use_case_id)) WITH CHECK (public.user_can_access_use_case((select auth.uid()), use_case_id))', t);
    EXECUTE format('CREATE POLICY "Organization members remove use case links" ON public.%I FOR DELETE TO authenticated USING (public.user_can_access_use_case((select auth.uid()), use_case_id))', t);
  END LOOP;
END $$;