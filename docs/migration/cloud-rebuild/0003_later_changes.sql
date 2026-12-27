-- (20260907160000_anon_read_use_cases is already part of the base rebuild)
-- ===== 20260923120000_v2_04_versioned_core_model.sql =====
-- V2-04 — Versioned core data model (additive only)
-- Wave W1: adapt use_case_versions + opportunities; add opportunity_versions,
-- use_case_canvas_sections, lifecycle_status / soft-delete columns, tenant integrity,
-- immutable version triggers, studio-canvas storage path policies.
--
-- Pattern: ADD (nullable) → BACKFILL → VALIDATE (report) → ENFORCE later (not this file).
-- Do NOT create parallel v2_* renames. Deferred: evidence_items (V2-05), scorecard_versions
-- (V2-09), decisions (V2-10), value_contracts (V2-13), agents/data_assets/vendors (V2-08).

-- ---------------------------------------------------------------------------
-- 1. Shared helpers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.enforce_workspace_org_match()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.workspace_id IS NOT NULL AND NEW.organization_id IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.workspaces w
      WHERE w.id = NEW.workspace_id
        AND w.organization_id = NEW.organization_id
    ) THEN
      RAISE EXCEPTION 'Tenant integrity violation: workspace % does not belong to organization %',
        NEW.workspace_id, NEW.organization_id;
    END IF;
  END IF;

  -- Prefer deriving organization from workspace when only workspace is set.
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.enforce_workspace_org_match() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.enforce_workspace_org_match() TO authenticated, service_role;

-- Append-only versions: reject UPDATE/DELETE of identity + snapshot payload.
CREATE OR REPLACE FUNCTION public.prevent_version_mutation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Immutable version rows cannot be deleted';
  END IF;
  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.version IS DISTINCT FROM OLD.version
     OR NEW.snapshot IS DISTINCT FROM OLD.snapshot
     OR (TG_TABLE_NAME = 'use_case_versions' AND NEW.use_case_id IS DISTINCT FROM OLD.use_case_id)
     OR (TG_TABLE_NAME = 'opportunity_versions' AND NEW.opportunity_id IS DISTINCT FROM OLD.opportunity_id)
  THEN
    RAISE EXCEPTION 'Immutable version fields cannot be updated';
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.prevent_version_mutation() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.prevent_version_mutation() TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.sync_tenancy_from_opportunity()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.workspace_id IS NULL OR NEW.organization_id IS NULL THEN
    SELECT o.workspace_id, o.organization_id
      INTO NEW.workspace_id, NEW.organization_id
    FROM public.opportunities o
    WHERE o.id = NEW.opportunity_id;
  END IF;
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.sync_tenancy_from_opportunity() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_tenancy_from_opportunity() TO authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 2. Adapt ai_use_cases / opportunities / use_case_versions
-- ---------------------------------------------------------------------------

ALTER TABLE public.ai_use_cases
  ADD COLUMN IF NOT EXISTS lifecycle_status text,
  ADD COLUMN IF NOT EXISTS deleted_at timestamptz,
  ADD COLUMN IF NOT EXISTS current_version_id uuid;

ALTER TABLE public.opportunities
  ADD COLUMN IF NOT EXISTS lifecycle_status text,
  ADD COLUMN IF NOT EXISTS deleted_at timestamptz,
  ADD COLUMN IF NOT EXISTS current_version_id uuid;

ALTER TABLE public.use_case_versions
  ADD COLUMN IF NOT EXISTS kind text,
  ADD COLUMN IF NOT EXISTS label text,
  ADD COLUMN IF NOT EXISTS published_at timestamptz;

-- Soft-delete index helpers (partial — only deleted rows / active filters later)
CREATE INDEX IF NOT EXISTS ai_use_cases_lifecycle_status_idx
  ON public.ai_use_cases (workspace_id, lifecycle_status)
  WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS opportunities_lifecycle_status_idx
  ON public.opportunities (workspace_id, lifecycle_status)
  WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS ai_use_cases_deleted_at_idx
  ON public.ai_use_cases (deleted_at)
  WHERE deleted_at IS NOT NULL;
CREATE INDEX IF NOT EXISTS opportunities_deleted_at_idx
  ON public.opportunities (deleted_at)
  WHERE deleted_at IS NOT NULL;

-- Tenant integrity on existing Studio parents (INSERT/UPDATE)
DROP TRIGGER IF EXISTS trg_ai_use_cases_tenant_integrity ON public.ai_use_cases;
CREATE TRIGGER trg_ai_use_cases_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.ai_use_cases
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_opportunities_tenant_integrity ON public.opportunities;
CREATE TRIGGER trg_opportunities_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.opportunities
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_use_case_versions_tenant_integrity ON public.use_case_versions;
CREATE TRIGGER trg_use_case_versions_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.use_case_versions
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_use_case_versions_immutable ON public.use_case_versions;
CREATE TRIGGER trg_use_case_versions_immutable
  BEFORE UPDATE OR DELETE ON public.use_case_versions
  FOR EACH ROW EXECUTE FUNCTION public.prevent_version_mutation();

-- Kind check (nullable until backfill validates; enforce later with NOT NULL)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'use_case_versions_kind_check'
  ) THEN
    ALTER TABLE public.use_case_versions
      ADD CONSTRAINT use_case_versions_kind_check
      CHECK (kind IS NULL OR kind IN ('draft', 'submitted', 'published'));
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 3. opportunity_versions (mirror of use_case_versions — proven missing)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.opportunity_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  opportunity_id uuid NOT NULL REFERENCES public.opportunities (id) ON DELETE CASCADE,
  version integer NOT NULL,
  kind text,
  label text,
  note text,
  snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  organization_id uuid,
  workspace_id uuid,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  published_at timestamptz,
  UNIQUE (opportunity_id, version),
  CONSTRAINT opportunity_versions_kind_check
    CHECK (kind IS NULL OR kind IN ('draft', 'submitted', 'published'))
);

CREATE INDEX IF NOT EXISTS opportunity_versions_opportunity_idx
  ON public.opportunity_versions (opportunity_id, version DESC);
CREATE INDEX IF NOT EXISTS opportunity_versions_workspace_idx
  ON public.opportunity_versions (workspace_id)
  WHERE workspace_id IS NOT NULL;

DROP TRIGGER IF EXISTS sync_opportunity_versions_tenancy ON public.opportunity_versions;
CREATE TRIGGER sync_opportunity_versions_tenancy
  BEFORE INSERT ON public.opportunity_versions
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_opportunity();

DROP TRIGGER IF EXISTS trg_opportunity_versions_tenant_integrity ON public.opportunity_versions;
CREATE TRIGGER trg_opportunity_versions_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.opportunity_versions
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_opportunity_versions_immutable ON public.opportunity_versions;
CREATE TRIGGER trg_opportunity_versions_immutable
  BEFORE UPDATE OR DELETE ON public.opportunity_versions
  FOR EACH ROW EXECUTE FUNCTION public.prevent_version_mutation();

ALTER TABLE public.opportunity_versions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members can read opportunity versions" ON public.opportunity_versions;
CREATE POLICY "Workspace members can read opportunity versions"
  ON public.opportunity_versions FOR SELECT TO authenticated
  USING (
    workspace_id IS NOT NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace members can create opportunity versions" ON public.opportunity_versions;
CREATE POLICY "Workspace members can create opportunity versions"
  ON public.opportunity_versions FOR INSERT TO authenticated
  WITH CHECK (
    created_by = auth.uid()
    AND workspace_id IS NOT NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );
-- No UPDATE/DELETE policies — immutability + trigger.

GRANT SELECT, INSERT ON public.opportunity_versions TO authenticated;
GRANT ALL ON public.opportunity_versions TO service_role;

-- ---------------------------------------------------------------------------
-- 4. use_case_canvas_sections (Studio Canvas V2 storage — proven missing)
--    Workshop canvas tables are ADAPTED as-is (no parallel rename).
--    version_id NULL = live draft row; non-null = snapshot bound to immutable version.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.use_case_canvas_sections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  use_case_id uuid NOT NULL REFERENCES public.ai_use_cases (id) ON DELETE CASCADE,
  version_id uuid REFERENCES public.use_case_versions (id) ON DELETE CASCADE,
  section_key text NOT NULL,
  title text,
  content jsonb NOT NULL DEFAULT '{}'::jsonb,
  rationale text,
  confidence text,
  evidence_refs jsonb NOT NULL DEFAULT '[]'::jsonb,
  organization_id uuid,
  workspace_id uuid,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT use_case_canvas_sections_key_check
    CHECK (section_key ~ '^[a-z][a-z0-9_]*$'),
  CONSTRAINT use_case_canvas_sections_confidence_check
    CHECK (confidence IS NULL OR confidence IN ('low', 'medium', 'high'))
);

-- One live draft per section; one snapshot copy per version+section.
CREATE UNIQUE INDEX IF NOT EXISTS use_case_canvas_sections_draft_uniq
  ON public.use_case_canvas_sections (use_case_id, section_key)
  WHERE version_id IS NULL AND deleted_at IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS use_case_canvas_sections_version_uniq
  ON public.use_case_canvas_sections (use_case_id, version_id, section_key)
  WHERE version_id IS NOT NULL AND deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS use_case_canvas_sections_workspace_idx
  ON public.use_case_canvas_sections (workspace_id)
  WHERE deleted_at IS NULL;

DROP TRIGGER IF EXISTS sync_canvas_sections_tenancy ON public.use_case_canvas_sections;
CREATE TRIGGER sync_canvas_sections_tenancy
  BEFORE INSERT ON public.use_case_canvas_sections
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();

DROP TRIGGER IF EXISTS trg_canvas_sections_tenant_integrity ON public.use_case_canvas_sections;
CREATE TRIGGER trg_canvas_sections_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.use_case_canvas_sections
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_canvas_sections_updated ON public.use_case_canvas_sections;
CREATE TRIGGER trg_canvas_sections_updated
  BEFORE UPDATE ON public.use_case_canvas_sections
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.use_case_canvas_sections ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read canvas sections" ON public.use_case_canvas_sections;
CREATE POLICY "Workspace members read canvas sections"
  ON public.use_case_canvas_sections FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND workspace_id IS NOT NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert canvas sections" ON public.use_case_canvas_sections;
CREATE POLICY "Workspace editors insert canvas sections"
  ON public.use_case_canvas_sections FOR INSERT TO authenticated
  WITH CHECK (
    created_by = auth.uid()
    AND workspace_id IS NOT NULL
    AND public.workspace_can_edit(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors update canvas sections" ON public.use_case_canvas_sections;
CREATE POLICY "Workspace editors update canvas sections"
  ON public.use_case_canvas_sections FOR UPDATE TO authenticated
  USING (
    workspace_id IS NOT NULL
    AND public.workspace_can_edit(auth.uid(), workspace_id)
  )
  WITH CHECK (
    workspace_id IS NOT NULL
    AND public.workspace_can_edit(auth.uid(), workspace_id)
  );

-- Soft delete = UPDATE deleted_at (no hard DELETE grant for members).
GRANT SELECT, INSERT, UPDATE ON public.use_case_canvas_sections TO authenticated;
GRANT ALL ON public.use_case_canvas_sections TO service_role;

-- Optional FK from parents to current version (added after both tables exist)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'ai_use_cases_current_version_id_fkey'
  ) THEN
    ALTER TABLE public.ai_use_cases
      ADD CONSTRAINT ai_use_cases_current_version_id_fkey
      FOREIGN KEY (current_version_id) REFERENCES public.use_case_versions (id)
      ON DELETE SET NULL;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'opportunities_current_version_id_fkey'
  ) THEN
    ALTER TABLE public.opportunities
      ADD CONSTRAINT opportunities_current_version_id_fkey
      FOREIGN KEY (current_version_id) REFERENCES public.opportunity_versions (id)
      ON DELETE SET NULL;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 5. Storage path policies for Studio canvas attachments
--    Path: studio-canvas/{workspace_id}/{use_case_id}/...
-- ---------------------------------------------------------------------------

-- (file bucket is created with the storage tool, not in a migration)

DROP POLICY IF EXISTS "studio canvas read workspace" ON storage.objects;
CREATE POLICY "studio canvas read workspace"
  ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'studio-canvas'
    AND public.user_in_workspace(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "studio canvas insert workspace" ON storage.objects;
CREATE POLICY "studio canvas insert workspace"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'studio-canvas'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "studio canvas update workspace" ON storage.objects;
CREATE POLICY "studio canvas update workspace"
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'studio-canvas'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  )
  WITH CHECK (
    bucket_id = 'studio-canvas'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "studio canvas delete workspace" ON storage.objects;
CREATE POLICY "studio canvas delete workspace"
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'studio-canvas'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

-- ---------------------------------------------------------------------------
-- 6. Backfill (nullable columns only — no NOT NULL enforcement yet)
-- ---------------------------------------------------------------------------

-- Lifecycle map (matches src/lib/lifecycle/map.ts). Unmapped domain statuses stay NULL.
UPDATE public.ai_use_cases u
SET lifecycle_status = CASE lower(u.status)
  WHEN 'idea' THEN 'idea'
  WHEN 'in_design' THEN 'designing'
  WHEN 'defined' THEN 'review_ready'
  WHEN 'draft' THEN 'designing'
  WHEN 'review' THEN 'under_review'
  WHEN 'submitted_for_review' THEN 'under_review'
  WHEN 'approved' THEN 'approved_pilot'
  WHEN 'published' THEN 'production'
  WHEN 'unpublished' THEN 'on_hold'
  WHEN 'archived' THEN 'archived'
  ELSE u.lifecycle_status
END
WHERE u.lifecycle_status IS NULL;

UPDATE public.opportunities o
SET lifecycle_status = CASE o.status::text
  WHEN 'signal' THEN 'idea'
  WHEN 'opportunity' THEN 'triage'
  WHEN 'qualified' THEN 'designing'
  WHEN 'converted' THEN 'designing'
  WHEN 'deferred' THEN 'on_hold'
  WHEN 'archived' THEN 'archived'
  ELSE o.lifecycle_status
END
WHERE o.lifecycle_status IS NULL;

-- Tenancy backfill on existing version rows
UPDATE public.use_case_versions v
SET
  workspace_id = COALESCE(v.workspace_id, u.workspace_id),
  organization_id = COALESCE(v.organization_id, u.organization_id, public.workspace_org(COALESCE(v.workspace_id, u.workspace_id)))
FROM public.ai_use_cases u
WHERE v.use_case_id = u.id
  AND (v.workspace_id IS NULL OR v.organization_id IS NULL);

UPDATE public.use_case_versions
SET kind = COALESCE(kind, 'submitted')
WHERE kind IS NULL;

-- Point current_version_id at latest version when missing
UPDATE public.ai_use_cases u
SET current_version_id = (
  SELECT v.id
  FROM public.use_case_versions v
  WHERE v.use_case_id = u.id
  ORDER BY v.version DESC
  LIMIT 1
)
WHERE u.current_version_id IS NULL
  AND EXISTS (SELECT 1 FROM public.use_case_versions v WHERE v.use_case_id = u.id);

-- Seed one published-style opportunity snapshot for existing rows (idempotent version=1)
INSERT INTO public.opportunity_versions (
  opportunity_id, version, kind, label, note, snapshot, organization_id, workspace_id, created_by, published_at
)
SELECT
  o.id,
  1,
  'submitted',
  'Initial capture',
  'V2-04 backfill snapshot',
  to_jsonb(o) - 'ai_suggestions',
  o.organization_id,
  o.workspace_id,
  o.created_by,
  NULL
FROM public.opportunities o
WHERE NOT EXISTS (
  SELECT 1 FROM public.opportunity_versions ov WHERE ov.opportunity_id = o.id AND ov.version = 1
);

UPDATE public.opportunities o
SET current_version_id = (
  SELECT v.id FROM public.opportunity_versions v
  WHERE v.opportunity_id = o.id
  ORDER BY v.version DESC
  LIMIT 1
)
WHERE o.current_version_id IS NULL
  AND EXISTS (SELECT 1 FROM public.opportunity_versions v WHERE v.opportunity_id = o.id);

-- ===== 20260923140000_v2_05_evidence_foundation.sql =====
-- V2-05 — Evidence, provenance and audit foundation (additive)
-- Creates evidence_items as the reusable SoR for Canvas, scores, reviews,
-- value actuals and exports. Existing benefit-evidence JSON and workshop
-- canvas documents remain; this table does not rename them.

-- ---------------------------------------------------------------------------
-- 1. evidence_items
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.evidence_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid,
  workspace_id uuid NOT NULL,
  -- Polymorphic subject (use_case | opportunity | canvas_section | score |
  -- review | benefit | export | workshop)
  subject_type text NOT NULL,
  subject_id uuid NOT NULL,
  -- Optional bind to an immutable business version (use_case_versions /
  -- opportunity_versions id). Nullable for live drafts.
  record_version_id uuid,
  kind text NOT NULL,
  label text NOT NULL,
  url text,
  note text,
  storage_path text,
  mime_type text,
  size_bytes integer,
  source text,
  owner_user_id uuid,
  owner_label text,
  collected_at date,
  reviewed_at date,
  confidentiality text NOT NULL DEFAULT 'internal',
  applicable_fields text[] NOT NULL DEFAULT '{}',
  integrity_hash text,
  retention_label text,
  -- Indicators: active | stale | missing | conflict | revoked
  status text NOT NULL DEFAULT 'active',
  status_note text,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT evidence_items_kind_check
    CHECK (kind IN ('link', 'note', 'file')),
  CONSTRAINT evidence_items_subject_type_check
    CHECK (subject_type IN (
      'use_case', 'opportunity', 'canvas_section', 'score',
      'review', 'benefit', 'export', 'workshop'
    )),
  CONSTRAINT evidence_items_confidentiality_check
    CHECK (confidentiality IN ('public', 'internal', 'confidential', 'restricted')),
  CONSTRAINT evidence_items_status_check
    CHECK (status IN ('active', 'stale', 'missing', 'conflict', 'revoked')),
  CONSTRAINT evidence_items_kind_payload_check
    CHECK (
      (kind = 'link' AND url IS NOT NULL AND storage_path IS NULL)
      OR (kind = 'note' AND note IS NOT NULL AND storage_path IS NULL)
      OR (kind = 'file' AND storage_path IS NOT NULL)
    ),
  CONSTRAINT evidence_items_label_len CHECK (char_length(label) BETWEEN 1 AND 200),
  CONSTRAINT evidence_items_url_https CHECK (
    url IS NULL OR url ~* '^https?://'
  )
);

CREATE INDEX IF NOT EXISTS evidence_items_workspace_idx
  ON public.evidence_items (workspace_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS evidence_items_subject_idx
  ON public.evidence_items (subject_type, subject_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS evidence_items_status_idx
  ON public.evidence_items (workspace_id, status)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS evidence_items_version_idx
  ON public.evidence_items (record_version_id)
  WHERE record_version_id IS NOT NULL AND deleted_at IS NULL;

DROP TRIGGER IF EXISTS trg_evidence_items_tenant_integrity ON public.evidence_items;
CREATE TRIGGER trg_evidence_items_tenant_integrity
  BEFORE INSERT OR UPDATE ON public.evidence_items
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_evidence_items_updated ON public.evidence_items;
CREATE TRIGGER trg_evidence_items_updated
  BEFORE UPDATE ON public.evidence_items
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.evidence_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read evidence" ON public.evidence_items;
CREATE POLICY "Workspace members read evidence"
  ON public.evidence_items FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert evidence" ON public.evidence_items;
CREATE POLICY "Workspace editors insert evidence"
  ON public.evidence_items FOR INSERT TO authenticated
  WITH CHECK (
    created_by = auth.uid()
    AND public.workspace_can_edit(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors update evidence" ON public.evidence_items;
CREATE POLICY "Workspace editors update evidence"
  ON public.evidence_items FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

-- No hard DELETE for members — soft-delete via UPDATE deleted_at / status=revoked.

GRANT SELECT, INSERT, UPDATE ON public.evidence_items TO authenticated;
GRANT ALL ON public.evidence_items TO service_role;

-- ---------------------------------------------------------------------------
-- 2. Storage bucket — workspace-scoped evidence files
--    Path: evidence-items/{workspace_id}/{subject_type}/{subject_id}/{file}
-- ---------------------------------------------------------------------------

-- (file bucket is created with the storage tool, not in a migration)

DROP POLICY IF EXISTS "evidence items read workspace" ON storage.objects;
CREATE POLICY "evidence items read workspace"
  ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'evidence-items'
    AND public.user_in_workspace(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "evidence items insert workspace" ON storage.objects;
CREATE POLICY "evidence items insert workspace"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'evidence-items'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "evidence items update workspace" ON storage.objects;
CREATE POLICY "evidence items update workspace"
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'evidence-items'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  )
  WITH CHECK (
    bucket_id = 'evidence-items'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

DROP POLICY IF EXISTS "evidence items delete workspace" ON storage.objects;
CREATE POLICY "evidence items delete workspace"
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'evidence-items'
    AND public.workspace_can_edit(auth.uid(), ((storage.foldername(name))[1])::uuid)
  );

-- ===== 20260923160000_v2_06_opportunity_intake.sql =====
-- V2-06 — Opportunity Intake V2 (additive)
-- Adds FR-02 fields missing from the capture model: sponsor, affected users,
-- geography and constraints. Existing columns (pain, process, baseline,
-- outcome, urgency, owner, stakeholders, evidence) are unchanged.

ALTER TABLE public.opportunities
  ADD COLUMN IF NOT EXISTS sponsor_name text,
  ADD COLUMN IF NOT EXISTS affected_users text,
  ADD COLUMN IF NOT EXISTS geography text,
  ADD COLUMN IF NOT EXISTS constraints_text text;

COMMENT ON COLUMN public.opportunities.sponsor_name IS
  'Named executive or business sponsor for the opportunity (FR-02).';
COMMENT ON COLUMN public.opportunities.affected_users IS
  'Who feels the pain today — roles, teams or citizen groups (FR-02).';
COMMENT ON COLUMN public.opportunities.geography IS
  'Geographic or jurisdiction scope of the problem (FR-02).';
COMMENT ON COLUMN public.opportunities.constraints_text IS
  'Known constraints: policy, budget, timing, technology or regulatory (FR-02).';

-- ===== 20260923180000_v2_08_solution_design.sql =====
-- V2-08 — Agentic and AI System Designer (additive)
-- One solution-design record per Studio use case. Agentic control fields are
-- nullable for non-agentic types; Pilot Authorization readiness is enforced
-- in application logic (action limits, human checkpoints, kill switch).

CREATE TABLE IF NOT EXISTS public.use_case_solution_designs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  use_case_id uuid NOT NULL REFERENCES public.ai_use_cases (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  -- Core solution classification (FR-04)
  solution_type text,
  modality_notes text,
  model_options text,
  tool_options text,
  vendor_options text,
  build_buy_partner text,
  human_role text,
  autonomy_level text,
  -- Agentic workflow (required for readiness when solution_type is agentic)
  agent_goal text,
  planning_method text,
  tools_actions jsonb NOT NULL DEFAULT '[]'::jsonb,
  identities_credentials text,
  memory text,
  knowledge_sources text,
  delegation text,
  human_checkpoints text,
  action_limits text,
  transaction_limits text,
  sandbox text,
  kill_switch text,
  observability text,
  fallback text,
  -- Per-field confirmation: { fieldKey: { status: confirmed|ai_draft|missing, note? } }
  field_meta jsonb NOT NULL DEFAULT '{}'::jsonb,
  -- OWASP GenAI prompt responses keyed by catalogue id (configurable prompts, not legal conclusions)
  owasp_responses jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT use_case_solution_designs_use_case_unique UNIQUE (use_case_id),
  CONSTRAINT use_case_solution_designs_solution_type_check
    CHECK (
      solution_type IS NULL OR solution_type IN (
        'analytics', 'predictive_ml', 'generative_ai', 'assistant_copilot',
        'rag', 'computer_vision', 'speech', 'optimization', 'automation',
        'agentic_workflow', 'robotics', 'hybrid', 'undecided'
      )
    ),
  CONSTRAINT use_case_solution_designs_build_buy_check
    CHECK (
      build_buy_partner IS NULL OR build_buy_partner IN (
        'build', 'buy', 'partner', 'hybrid', 'undecided'
      )
    ),
  CONSTRAINT use_case_solution_designs_autonomy_check
    CHECK (
      autonomy_level IS NULL OR autonomy_level IN (
        'advisory_only', 'human_in_the_loop', 'human_on_the_loop',
        'bounded_autonomous', 'undecided'
      )
    )
);

CREATE INDEX IF NOT EXISTS use_case_solution_designs_workspace_idx
  ON public.use_case_solution_designs (workspace_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS use_case_solution_designs_type_idx
  ON public.use_case_solution_designs (workspace_id, solution_type)
  WHERE deleted_at IS NULL;

DROP TRIGGER IF EXISTS trg_use_case_solution_designs_tenant ON public.use_case_solution_designs;
CREATE TRIGGER trg_use_case_solution_designs_tenant
  BEFORE INSERT OR UPDATE ON public.use_case_solution_designs
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_use_case_solution_designs_updated ON public.use_case_solution_designs;
CREATE TRIGGER trg_use_case_solution_designs_updated
  BEFORE UPDATE ON public.use_case_solution_designs
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.use_case_solution_designs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read solution designs" ON public.use_case_solution_designs;
CREATE POLICY "Workspace members read solution designs"
  ON public.use_case_solution_designs FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert solution designs" ON public.use_case_solution_designs;
CREATE POLICY "Workspace editors insert solution designs"
  ON public.use_case_solution_designs FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update solution designs" ON public.use_case_solution_designs;
CREATE POLICY "Workspace editors update solution designs"
  ON public.use_case_solution_designs FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors soft-delete solution designs" ON public.use_case_solution_designs;
CREATE POLICY "Workspace editors soft-delete solution designs"
  ON public.use_case_solution_designs FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

GRANT SELECT, INSERT, UPDATE ON public.use_case_solution_designs TO authenticated;
GRANT ALL ON public.use_case_solution_designs TO service_role;

-- ===== 20260923200000_v2_09_scoring_engine.sql =====
-- V2-09 — Scoring Engine V2 (additive)
-- Extends scorecard_results with criterion assessments, uncertainty band,
-- evidence completeness and a reconciliation flag. Published scorecard
-- definitions become immutable. Existing result numbers are NOT recomputed.

-- ---------------------------------------------------------------------------
-- 1. scorecard_results — V2 fields (nullable; legacy rows unchanged visually)
-- ---------------------------------------------------------------------------

ALTER TABLE public.scorecard_results
  ADD COLUMN IF NOT EXISTS criterion_assessments jsonb NOT NULL DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS uncertainty_low numeric,
  ADD COLUMN IF NOT EXISTS uncertainty_high numeric,
  ADD COLUMN IF NOT EXISTS evidence_completeness numeric,
  ADD COLUMN IF NOT EXISTS reconciliation_status text NOT NULL DEFAULT 'current';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'scorecard_results_reconciliation_check'
  ) THEN
    ALTER TABLE public.scorecard_results
      ADD CONSTRAINT scorecard_results_reconciliation_check
      CHECK (reconciliation_status IN ('current', 'legacy_pending', 'reconciled'));
  END IF;
END $$;

COMMENT ON COLUMN public.scorecard_results.criterion_assessments IS
  'Per-criterion rationale, confidence, evidence note, assessor and timestamp (FR-06).';
COMMENT ON COLUMN public.scorecard_results.uncertainty_low IS
  'Lower bound of uncertainty band (0–100). Null on legacy rows until reconciled.';
COMMENT ON COLUMN public.scorecard_results.uncertainty_high IS
  'Upper bound of uncertainty band (0–100). Null on legacy rows until reconciled.';
COMMENT ON COLUMN public.scorecard_results.evidence_completeness IS
  'Share of criterion weight with attached evidence (0–1). Separate from answer completeness.';
COMMENT ON COLUMN public.scorecard_results.reconciliation_status IS
  'legacy_pending = backfilled V2 columns not yet reviewed; never rewrite displayed scores blindly.';

-- Backfill: flag legacy rows for reconciliation review; do not rewrite scores.
UPDATE public.scorecard_results
SET reconciliation_status = 'legacy_pending'
WHERE uncertainty_low IS NULL
  AND uncertainty_high IS NULL
  AND reconciliation_status = 'current';

-- ---------------------------------------------------------------------------
-- 2. scorecards — draft / published / archived + immutability of published
-- ---------------------------------------------------------------------------

DO $$
BEGIN
  ALTER TABLE public.scorecards DROP CONSTRAINT IF EXISTS scorecards_status_check;
EXCEPTION WHEN undefined_object THEN NULL;
END $$;

ALTER TABLE public.scorecards
  DROP CONSTRAINT IF EXISTS scorecards_status_check;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'scorecards_status_check'
  ) THEN
    ALTER TABLE public.scorecards
      ADD CONSTRAINT scorecards_status_check
      CHECK (status IN ('draft', 'published', 'archived'));
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.prevent_published_scorecard_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD.status = 'published' AND (
    NEW.definition IS DISTINCT FROM OLD.definition
    OR NEW.slug IS DISTINCT FROM OLD.slug
    OR NEW.version IS DISTINCT FROM OLD.version
    OR NEW.name IS DISTINCT FROM OLD.name
  ) THEN
    RAISE EXCEPTION
      'Published scorecard versions are immutable (V2-09). Clone to a draft to edit.';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_scorecards_immutable_published ON public.scorecards;
CREATE TRIGGER trg_scorecards_immutable_published
  BEFORE UPDATE ON public.scorecards
  FOR EACH ROW EXECUTE FUNCTION public.prevent_published_scorecard_mutation();

-- Allow draft → published and published → archived without definition change.
COMMENT ON FUNCTION public.prevent_published_scorecard_mutation() IS
  'Blocks edits to slug/version/name/definition once status is published.';

-- ===== 20260923220000_v2_10_decision_gates.sql =====
-- V2-10 — Decision gates and review workflow (additive)
-- Default gates live in application catalogue (FR-08). Reviews, immutable
-- decision events, and open conditions/change-requests are stored here.

-- ---------------------------------------------------------------------------
-- 1. decision_gate_reviews — active/historical review per use case + gate
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.decision_gate_reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid,
  workspace_id uuid NOT NULL,
  use_case_id uuid NOT NULL REFERENCES public.ai_use_cases (id) ON DELETE CASCADE,
  gate_key text NOT NULL,
  status text NOT NULL DEFAULT 'draft',
  submitted_by uuid,
  submitted_at timestamptz,
  sla_due_at timestamptz,
  -- Immutable business version pinned at submit (use_case_versions.id)
  record_version_id uuid,
  decision_authority text NOT NULL,
  sod_enabled boolean NOT NULL DEFAULT true,
  sla_hours integer NOT NULL DEFAULT 72,
  -- Latest decision event (nullable until first decide)
  current_event_id uuid,
  -- Informational gaps (rule/AI). Never grants authority to decide or close.
  missing_inputs jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT decision_gate_reviews_gate_key_check
    CHECK (gate_key IN (
      'intake', 'discovery_complete', 'investment_review',
      'pilot_authorization', 'scale_authorization', 'retirement_review'
    )),
  CONSTRAINT decision_gate_reviews_status_check
    CHECK (status IN (
      'draft', 'submitted', 'in_review', 'changes_requested',
      'approved', 'approved_with_conditions', 'held', 'rejected'
    )),
  CONSTRAINT decision_gate_reviews_sla_hours_check
    CHECK (sla_hours > 0 AND sla_hours <= 8760)
);

CREATE UNIQUE INDEX IF NOT EXISTS decision_gate_reviews_open_unique
  ON public.decision_gate_reviews (use_case_id, gate_key)
  WHERE deleted_at IS NULL
    AND status NOT IN ('approved', 'held', 'rejected');

CREATE INDEX IF NOT EXISTS decision_gate_reviews_inbox_idx
  ON public.decision_gate_reviews (workspace_id, status, sla_due_at)
  WHERE deleted_at IS NULL
    AND status IN ('submitted', 'in_review', 'changes_requested', 'approved_with_conditions');

CREATE INDEX IF NOT EXISTS decision_gate_reviews_use_case_idx
  ON public.decision_gate_reviews (use_case_id)
  WHERE deleted_at IS NULL;

-- ---------------------------------------------------------------------------
-- 2. decision_gate_events — append-only decision / submit records
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.decision_gate_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  review_id uuid NOT NULL REFERENCES public.decision_gate_reviews (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  action text NOT NULL,
  actor_id uuid NOT NULL,
  rationale text,
  -- Snapshots at decision time (immutable)
  conditions_snapshot jsonb NOT NULL DEFAULT '[]'::jsonb,
  change_requests_snapshot jsonb NOT NULL DEFAULT '[]'::jsonb,
  record_version_id uuid,
  decision_authority text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT decision_gate_events_action_check
    CHECK (action IN (
      'submit', 'request_changes', 'approve_with_conditions',
      'approve', 'hold', 'reject'
    ))
);

CREATE INDEX IF NOT EXISTS decision_gate_events_review_idx
  ON public.decision_gate_events (review_id, created_at DESC);

-- Prevent mutation of immutable decision events
CREATE OR REPLACE FUNCTION public.prevent_gate_event_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'decision_gate_events are append-only';
END;
$$;

DROP TRIGGER IF EXISTS trg_decision_gate_events_no_update ON public.decision_gate_events;
CREATE TRIGGER trg_decision_gate_events_no_update
  BEFORE UPDATE OR DELETE ON public.decision_gate_events
  FOR EACH ROW EXECUTE FUNCTION public.prevent_gate_event_mutation();

-- Wire current_event_id FK after events table exists
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'decision_gate_reviews_current_event_fkey'
  ) THEN
    ALTER TABLE public.decision_gate_reviews
      ADD CONSTRAINT decision_gate_reviews_current_event_fkey
      FOREIGN KEY (current_event_id)
      REFERENCES public.decision_gate_events (id)
      ON DELETE SET NULL;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 3. decision_gate_open_items — conditions + field change requests
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.decision_gate_open_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  review_id uuid NOT NULL REFERENCES public.decision_gate_reviews (id) ON DELETE CASCADE,
  event_id uuid NOT NULL REFERENCES public.decision_gate_events (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  kind text NOT NULL,
  field_key text,
  body text NOT NULL,
  status text NOT NULL DEFAULT 'open',
  closed_by uuid,
  closed_at timestamptz,
  close_note text,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT decision_gate_open_items_kind_check
    CHECK (kind IN ('condition', 'change_request')),
  CONSTRAINT decision_gate_open_items_status_check
    CHECK (status IN ('open', 'closed')),
  CONSTRAINT decision_gate_open_items_change_field_check
    CHECK (
      (kind = 'change_request' AND field_key IS NOT NULL)
      OR (kind = 'condition' AND field_key IS NULL)
    ),
  CONSTRAINT decision_gate_open_items_body_len
    CHECK (char_length(body) BETWEEN 1 AND 2000)
);

CREATE INDEX IF NOT EXISTS decision_gate_open_items_open_idx
  ON public.decision_gate_open_items (review_id, status)
  WHERE status = 'open';

CREATE INDEX IF NOT EXISTS decision_gate_open_items_workspace_idx
  ON public.decision_gate_open_items (workspace_id, status)
  WHERE status = 'open';

-- ---------------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------------

DROP TRIGGER IF EXISTS trg_decision_gate_reviews_tenant ON public.decision_gate_reviews;
CREATE TRIGGER trg_decision_gate_reviews_tenant
  BEFORE INSERT OR UPDATE ON public.decision_gate_reviews
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_decision_gate_reviews_updated ON public.decision_gate_reviews;
CREATE TRIGGER trg_decision_gate_reviews_updated
  BEFORE UPDATE ON public.decision_gate_reviews
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_decision_gate_events_tenant ON public.decision_gate_events;
CREATE TRIGGER trg_decision_gate_events_tenant
  BEFORE INSERT OR UPDATE ON public.decision_gate_events
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_decision_gate_open_items_tenant ON public.decision_gate_open_items;
CREATE TRIGGER trg_decision_gate_open_items_tenant
  BEFORE INSERT OR UPDATE ON public.decision_gate_open_items
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_decision_gate_open_items_updated ON public.decision_gate_open_items;
CREATE TRIGGER trg_decision_gate_open_items_updated
  BEFORE UPDATE ON public.decision_gate_open_items
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------

ALTER TABLE public.decision_gate_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.decision_gate_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.decision_gate_open_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read gate reviews" ON public.decision_gate_reviews;
CREATE POLICY "Workspace members read gate reviews"
  ON public.decision_gate_reviews FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert gate reviews" ON public.decision_gate_reviews;
CREATE POLICY "Workspace editors insert gate reviews"
  ON public.decision_gate_reviews FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update gate reviews" ON public.decision_gate_reviews;
CREATE POLICY "Workspace editors update gate reviews"
  ON public.decision_gate_reviews FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace members read gate events" ON public.decision_gate_events;
CREATE POLICY "Workspace members read gate events"
  ON public.decision_gate_events FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors insert gate events" ON public.decision_gate_events;
CREATE POLICY "Workspace editors insert gate events"
  ON public.decision_gate_events FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

-- No UPDATE/DELETE policies on events (append-only; trigger also blocks)

DROP POLICY IF EXISTS "Workspace members read gate open items" ON public.decision_gate_open_items;
CREATE POLICY "Workspace members read gate open items"
  ON public.decision_gate_open_items FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors insert gate open items" ON public.decision_gate_open_items;
CREATE POLICY "Workspace editors insert gate open items"
  ON public.decision_gate_open_items FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update gate open items" ON public.decision_gate_open_items;
CREATE POLICY "Workspace editors update gate open items"
  ON public.decision_gate_open_items FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

GRANT SELECT, INSERT, UPDATE ON public.decision_gate_reviews TO authenticated;
GRANT SELECT, INSERT ON public.decision_gate_events TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.decision_gate_open_items TO authenticated;
GRANT ALL ON public.decision_gate_reviews TO service_role;
GRANT ALL ON public.decision_gate_events TO service_role;
GRANT ALL ON public.decision_gate_open_items TO service_role;

COMMENT ON TABLE public.decision_gate_reviews IS
  'FR-08 decision gate review instances. Config defaults in app; SoD + SLA enforced in app.';
COMMENT ON TABLE public.decision_gate_events IS
  'Append-only gate submit/decide events with authority, rationale and version pin.';
COMMENT ON TABLE public.decision_gate_open_items IS
  'Approve-with-conditions and field-level change requests; stay visible until human close.';

-- ===== 20260923240000_v2_11_governance_preview.sql =====
-- V2-11 — Governance applicability preview (additive)
-- Informational facts + mapped themes for Canvas; CyberX handoff metadata.
-- Authoritative risk/assurance remains in CyberX after consented handoff.

CREATE TABLE IF NOT EXISTS public.use_case_governance_previews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  use_case_id uuid NOT NULL REFERENCES public.ai_use_cases (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  -- FR-07 fact capture
  facts jsonb NOT NULL DEFAULT '{}'::jsonb,
  -- Mapped themes snapshot (recomputed on save; versioned via content_pack_*)
  mappings jsonb NOT NULL DEFAULT '[]'::jsonb,
  content_pack_version text NOT NULL,
  content_pack_date date NOT NULL,
  content_pack_source text NOT NULL,
  -- Last CyberX handoff attempt (honest delivery status)
  handoff_delivery_status text NOT NULL DEFAULT 'not_attempted',
  handoff_request_id uuid,
  package_integrity_hash text,
  package_generated_at timestamptz,
  package_json jsonb,
  consent jsonb,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT use_case_governance_previews_use_case_unique UNIQUE (use_case_id),
  CONSTRAINT use_case_governance_previews_delivery_check
    CHECK (handoff_delivery_status IN (
      'not_attempted', 'endpoint_unavailable', 'package_ready',
      'queued', 'endpoint_delivered'
    ))
);

CREATE INDEX IF NOT EXISTS use_case_governance_previews_workspace_idx
  ON public.use_case_governance_previews (workspace_id)
  WHERE deleted_at IS NULL;

DROP TRIGGER IF EXISTS trg_use_case_governance_previews_tenant ON public.use_case_governance_previews;
CREATE TRIGGER trg_use_case_governance_previews_tenant
  BEFORE INSERT OR UPDATE ON public.use_case_governance_previews
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_use_case_governance_previews_updated ON public.use_case_governance_previews;
CREATE TRIGGER trg_use_case_governance_previews_updated
  BEFORE UPDATE ON public.use_case_governance_previews
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.use_case_governance_previews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read governance previews" ON public.use_case_governance_previews;
CREATE POLICY "Workspace members read governance previews"
  ON public.use_case_governance_previews FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert governance previews" ON public.use_case_governance_previews;
CREATE POLICY "Workspace editors insert governance previews"
  ON public.use_case_governance_previews FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update governance previews" ON public.use_case_governance_previews;
CREATE POLICY "Workspace editors update governance previews"
  ON public.use_case_governance_previews FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

GRANT SELECT, INSERT, UPDATE ON public.use_case_governance_previews TO authenticated;
GRANT ALL ON public.use_case_governance_previews TO service_role;

COMMENT ON TABLE public.use_case_governance_previews IS
  'FR-07 informational governance readiness preview. Not legal advice. CyberX owns authoritative records after consented handoff.';

-- ===== 20260923260000_v2_12_dependencies_scenarios.sql =====
-- V2-12 — Portfolio dependencies and saved scenarios (additive)
-- Typed dependencies beyond portfolio_items.depends_on uuid[].
-- Scenarios adjust weights/budget/capacity/constraints without mutating baseline.

CREATE TABLE IF NOT EXISTS public.portfolio_dependencies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  portfolio_id uuid NOT NULL REFERENCES public.portfolios (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  from_use_case_id uuid NOT NULL,
  dependency_type text NOT NULL,
  to_use_case_id uuid,
  label text NOT NULL,
  notes text,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT portfolio_dependencies_type_check
    CHECK (dependency_type IN (
      'data', 'model', 'vendor', 'platform', 'integration',
      'policy', 'skills', 'prerequisite_use_case'
    )),
  CONSTRAINT portfolio_dependencies_label_len
    CHECK (char_length(label) BETWEEN 1 AND 200),
  CONSTRAINT portfolio_dependencies_prereq_check
    CHECK (
      dependency_type <> 'prerequisite_use_case'
      OR to_use_case_id IS NOT NULL
    )
);

CREATE INDEX IF NOT EXISTS portfolio_dependencies_portfolio_idx
  ON public.portfolio_dependencies (portfolio_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS portfolio_dependencies_from_idx
  ON public.portfolio_dependencies (from_use_case_id)
  WHERE deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS public.portfolio_scenarios (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  portfolio_id uuid NOT NULL REFERENCES public.portfolios (id) ON DELETE CASCADE,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  name text NOT NULL,
  description text NOT NULL DEFAULT '',
  weights jsonb NOT NULL DEFAULT '{"value":1,"feasibility":1,"governability":1,"urgency":1}'::jsonb,
  budget numeric,
  capacity numeric,
  constraints_text text NOT NULL DEFAULT '',
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT portfolio_scenarios_name_len
    CHECK (char_length(name) BETWEEN 1 AND 120)
);

CREATE INDEX IF NOT EXISTS portfolio_scenarios_portfolio_idx
  ON public.portfolio_scenarios (portfolio_id)
  WHERE deleted_at IS NULL;

-- Triggers
DROP TRIGGER IF EXISTS trg_portfolio_dependencies_tenant ON public.portfolio_dependencies;
CREATE TRIGGER trg_portfolio_dependencies_tenant
  BEFORE INSERT OR UPDATE ON public.portfolio_dependencies
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_portfolio_dependencies_updated ON public.portfolio_dependencies;
CREATE TRIGGER trg_portfolio_dependencies_updated
  BEFORE UPDATE ON public.portfolio_dependencies
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS trg_portfolio_scenarios_tenant ON public.portfolio_scenarios;
CREATE TRIGGER trg_portfolio_scenarios_tenant
  BEFORE INSERT OR UPDATE ON public.portfolio_scenarios
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_portfolio_scenarios_updated ON public.portfolio_scenarios;
CREATE TRIGGER trg_portfolio_scenarios_updated
  BEFORE UPDATE ON public.portfolio_scenarios
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- RLS
ALTER TABLE public.portfolio_dependencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_scenarios ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read portfolio dependencies" ON public.portfolio_dependencies;
CREATE POLICY "Workspace members read portfolio dependencies"
  ON public.portfolio_dependencies FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors write portfolio dependencies" ON public.portfolio_dependencies;
CREATE POLICY "Workspace editors write portfolio dependencies"
  ON public.portfolio_dependencies FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update portfolio dependencies" ON public.portfolio_dependencies;
CREATE POLICY "Workspace editors update portfolio dependencies"
  ON public.portfolio_dependencies FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace members read portfolio scenarios" ON public.portfolio_scenarios;
CREATE POLICY "Workspace members read portfolio scenarios"
  ON public.portfolio_scenarios FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors write portfolio scenarios" ON public.portfolio_scenarios;
CREATE POLICY "Workspace editors write portfolio scenarios"
  ON public.portfolio_scenarios FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update portfolio scenarios" ON public.portfolio_scenarios;
CREATE POLICY "Workspace editors update portfolio scenarios"
  ON public.portfolio_scenarios FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

GRANT SELECT, INSERT, UPDATE ON public.portfolio_dependencies TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.portfolio_scenarios TO authenticated;
GRANT ALL ON public.portfolio_dependencies TO service_role;
GRANT ALL ON public.portfolio_scenarios TO service_role;

COMMENT ON TABLE public.portfolio_dependencies IS
  'FR-09 typed portfolio dependencies (data/model/vendor/…). List-first; graph is derived.';
COMMENT ON TABLE public.portfolio_scenarios IS
  'FR-09 saved what-if scenarios. Never mutate portfolio_items / approved baseline.';

-- ===== 20260923280000_v2_14_roadmap_brief.sql =====
-- V2-14 — Roadmap gate/status + versioned implementation brief (additive)
-- Roadmap remains a view over portfolio_items; brief is a versioned delivery artifact.

ALTER TABLE public.portfolio_items
  ADD COLUMN IF NOT EXISTS gate_key text,
  ADD COLUMN IF NOT EXISTS roadmap_status text NOT NULL DEFAULT 'planned';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'portfolio_items_gate_key_check'
  ) THEN
    ALTER TABLE public.portfolio_items
      ADD CONSTRAINT portfolio_items_gate_key_check
      CHECK (
        gate_key IS NULL OR gate_key IN (
          'intake', 'discovery_complete', 'investment_review',
          'pilot_authorization', 'scale_authorization', 'retirement_review'
        )
      );
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'portfolio_items_roadmap_status_check'
  ) THEN
    ALTER TABLE public.portfolio_items
      ADD CONSTRAINT portfolio_items_roadmap_status_check
      CHECK (roadmap_status IN (
        'planned', 'in_progress', 'blocked', 'at_risk', 'complete', 'deferred'
      ));
  END IF;
END $$;

COMMENT ON COLUMN public.portfolio_items.gate_key IS
  'FR-10 linked decision gate (informational pointer; authority stays on decision_gate_*).';
COMMENT ON COLUMN public.portfolio_items.roadmap_status IS
  'FR-10 delivery status on the roadmap membership (distinct from portfolio decision).';

CREATE TABLE IF NOT EXISTS public.implementation_briefs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  use_case_id uuid NOT NULL,
  portfolio_id uuid REFERENCES public.portfolios (id) ON DELETE SET NULL,
  organization_id uuid,
  workspace_id uuid NOT NULL,
  version integer NOT NULL DEFAULT 1,
  status text NOT NULL DEFAULT 'draft',
  title text NOT NULL DEFAULT 'Implementation brief',
  outcomes text NOT NULL DEFAULT '',
  scope text NOT NULL DEFAULT '',
  assumptions text NOT NULL DEFAULT '',
  architecture text NOT NULL DEFAULT '',
  data_needs text NOT NULL DEFAULT '',
  human_controls text NOT NULL DEFAULT '',
  measures text NOT NULL DEFAULT '',
  acceptance_criteria text NOT NULL DEFAULT '',
  handoff_links jsonb NOT NULL DEFAULT '[]'::jsonb,
  record_version text,
  scoring_version text,
  published_at timestamptz,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT implementation_briefs_status_check
    CHECK (status IN ('draft', 'published')),
  CONSTRAINT implementation_briefs_version_positive
    CHECK (version >= 1),
  CONSTRAINT implementation_briefs_use_case_version_unique
    UNIQUE (use_case_id, version)
);

CREATE INDEX IF NOT EXISTS implementation_briefs_workspace_idx
  ON public.implementation_briefs (workspace_id)
  WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS implementation_briefs_use_case_idx
  ON public.implementation_briefs (use_case_id)
  WHERE deleted_at IS NULL;

DROP TRIGGER IF EXISTS trg_implementation_briefs_tenant ON public.implementation_briefs;
CREATE TRIGGER trg_implementation_briefs_tenant
  BEFORE INSERT OR UPDATE ON public.implementation_briefs
  FOR EACH ROW EXECUTE FUNCTION public.enforce_workspace_org_match();

DROP TRIGGER IF EXISTS trg_implementation_briefs_updated ON public.implementation_briefs;
CREATE TRIGGER trg_implementation_briefs_updated
  BEFORE UPDATE ON public.implementation_briefs
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Published briefs are immutable (content columns only).
CREATE OR REPLACE FUNCTION public.prevent_published_brief_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD.status = 'published' AND NEW.status = 'published' THEN
    IF NEW.outcomes IS DISTINCT FROM OLD.outcomes
      OR NEW.scope IS DISTINCT FROM OLD.scope
      OR NEW.assumptions IS DISTINCT FROM OLD.assumptions
      OR NEW.architecture IS DISTINCT FROM OLD.architecture
      OR NEW.data_needs IS DISTINCT FROM OLD.data_needs
      OR NEW.human_controls IS DISTINCT FROM OLD.human_controls
      OR NEW.measures IS DISTINCT FROM OLD.measures
      OR NEW.acceptance_criteria IS DISTINCT FROM OLD.acceptance_criteria
      OR NEW.handoff_links IS DISTINCT FROM OLD.handoff_links
      OR NEW.title IS DISTINCT FROM OLD.title
      OR NEW.version IS DISTINCT FROM OLD.version
    THEN
      RAISE EXCEPTION 'Published implementation briefs are immutable; clone a new draft version.';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_implementation_briefs_immutable ON public.implementation_briefs;
CREATE TRIGGER trg_implementation_briefs_immutable
  BEFORE UPDATE ON public.implementation_briefs
  FOR EACH ROW EXECUTE FUNCTION public.prevent_published_brief_mutation();

ALTER TABLE public.implementation_briefs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workspace members read implementation briefs" ON public.implementation_briefs;
CREATE POLICY "Workspace members read implementation briefs"
  ON public.implementation_briefs FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );

DROP POLICY IF EXISTS "Workspace editors insert implementation briefs" ON public.implementation_briefs;
CREATE POLICY "Workspace editors insert implementation briefs"
  ON public.implementation_briefs FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

DROP POLICY IF EXISTS "Workspace editors update implementation briefs" ON public.implementation_briefs;
CREATE POLICY "Workspace editors update implementation briefs"
  ON public.implementation_briefs FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));

GRANT SELECT, INSERT, UPDATE ON public.implementation_briefs TO authenticated;
GRANT ALL ON public.implementation_briefs TO service_role;

COMMENT ON TABLE public.implementation_briefs IS
  'FR-10 versioned implementation brief for delivery handoff. Published rows are immutable.';

-- ===== 20260923300000_v2_15_workshop_mode.sql =====
-- V2-15 — Workshop Mode V2 (additive)
-- Agenda, teams, challenges, timeboxes, anonymous ideation, AI cluster proposals,
-- voting mode, and hard idempotency for workshop→opportunity conversion.

ALTER TABLE public.workshops
  ADD COLUMN IF NOT EXISTS agenda jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS teams jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS challenge_statements jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS timeboxes jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS allow_anonymous boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS voting_mode text NOT NULL DEFAULT 'score';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'workshops_voting_mode_check'
  ) THEN
    ALTER TABLE public.workshops
      ADD CONSTRAINT workshops_voting_mode_check
      CHECK (voting_mode IN ('score', 'dot'));
  END IF;
END $$;

COMMENT ON COLUMN public.workshops.agenda IS 'FR-12 facilitator agenda items (ordered).';
COMMENT ON COLUMN public.workshops.teams IS 'FR-12 workshop teams.';
COMMENT ON COLUMN public.workshops.challenge_statements IS 'FR-12 challenge statements for ideation.';
COMMENT ON COLUMN public.workshops.timeboxes IS 'FR-12 stage/agenda timeboxes.';
COMMENT ON COLUMN public.workshops.allow_anonymous IS 'FR-12 optional anonymous ideation.';
COMMENT ON COLUMN public.workshops.voting_mode IS 'FR-12 score (1–5) or dot voting.';

CREATE TABLE IF NOT EXISTS public.workshop_cluster_proposals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  workshop_id uuid NOT NULL REFERENCES public.workshops (id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL,
  proposed_label text NOT NULL,
  summary text NOT NULL DEFAULT '',
  item_ids uuid[] NOT NULL DEFAULT '{}',
  status text NOT NULL DEFAULT 'pending',
  source text NOT NULL DEFAULT 'ai',
  reason text,
  confirmed_by uuid,
  confirmed_at timestamptz,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT workshop_cluster_proposals_status_check
    CHECK (status IN ('pending', 'accepted', 'rejected')),
  CONSTRAINT workshop_cluster_proposals_source_check
    CHECK (source IN ('ai', 'facilitator')),
  CONSTRAINT workshop_cluster_proposals_label_len
    CHECK (char_length(proposed_label) BETWEEN 1 AND 200)
);

CREATE INDEX IF NOT EXISTS workshop_cluster_proposals_workshop_idx
  ON public.workshop_cluster_proposals (workshop_id)
  WHERE deleted_at IS NULL AND status = 'pending';

DROP TRIGGER IF EXISTS trg_workshop_cluster_proposals_updated ON public.workshop_cluster_proposals;
CREATE TRIGGER trg_workshop_cluster_proposals_updated
  BEFORE UPDATE ON public.workshop_cluster_proposals
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.workshop_cluster_proposals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Workshop members read cluster proposals" ON public.workshop_cluster_proposals;
CREATE POLICY "Workshop members read cluster proposals"
  ON public.workshop_cluster_proposals FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.workshop_is_member(workshop_id, auth.uid())
  );

DROP POLICY IF EXISTS "Facilitators insert cluster proposals" ON public.workshop_cluster_proposals;
CREATE POLICY "Facilitators insert cluster proposals"
  ON public.workshop_cluster_proposals FOR INSERT TO authenticated
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));

DROP POLICY IF EXISTS "Facilitators update cluster proposals" ON public.workshop_cluster_proposals;
CREATE POLICY "Facilitators update cluster proposals"
  ON public.workshop_cluster_proposals FOR UPDATE TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));

GRANT SELECT, INSERT, UPDATE ON public.workshop_cluster_proposals TO authenticated;
GRANT ALL ON public.workshop_cluster_proposals TO service_role;

COMMENT ON TABLE public.workshop_cluster_proposals IS
  'FR-12 AI/facilitator cluster proposals. Merges require explicit facilitator accept.';

-- Idempotent workshop→opportunity conversion (soft: unique source_reference when set).
CREATE UNIQUE INDEX IF NOT EXISTS opportunities_workshop_source_reference_uidx
  ON public.opportunities (source_reference)
  WHERE source = 'workshop' AND source_reference IS NOT NULL;

-- ===== 20260923320000_v2_17_ai_feedback.sql =====
-- V2-17 — AI suggestion feedback (redacted telemetry only)
-- Stores Apply / Dismiss / helpfulness. Never stores prompts, bodies or secrets.

CREATE TABLE IF NOT EXISTS public.ai_suggestion_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  organization_id uuid,
  workspace_id uuid,
  task text NOT NULL,
  action text NOT NULL,
  prompt_version text NOT NULL,
  entity_type text,
  entity_id uuid,
  correlation_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ai_suggestion_feedback_action_check
    CHECK (action IN ('apply', 'dismiss', 'helpful', 'unhelpful'))
);

CREATE INDEX IF NOT EXISTS ai_suggestion_feedback_user_idx
  ON public.ai_suggestion_feedback (user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS ai_suggestion_feedback_task_idx
  ON public.ai_suggestion_feedback (task, action, created_at DESC);

ALTER TABLE public.ai_suggestion_feedback ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users insert own AI feedback" ON public.ai_suggestion_feedback;
CREATE POLICY "Users insert own AI feedback"
  ON public.ai_suggestion_feedback FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS "Users read own AI feedback" ON public.ai_suggestion_feedback;
CREATE POLICY "Users read own AI feedback"
  ON public.ai_suggestion_feedback FOR SELECT TO authenticated
  USING (user_id = auth.uid());

GRANT SELECT, INSERT ON public.ai_suggestion_feedback TO authenticated;
GRANT ALL ON public.ai_suggestion_feedback TO service_role;

COMMENT ON TABLE public.ai_suggestion_feedback IS
  'FR-14 Apply/Dismiss/Feedback telemetry. No suggestion bodies, prompts or secrets.';

-- ===== 20260923340000_v2_18_enterprise_identity.sql =====
-- V2-18 — Enterprise identity, localization and sovereignty readiness (additive)
-- SSO/OIDC|SAML config + JIT domain policy · tenant residency/AI routes ·
-- support-access grants (no impersonation). SCIM deliberately omitted.

-- ---------------------------------------------------------------------------
-- 1. Tenant sovereignty policy on organizations
-- ---------------------------------------------------------------------------
ALTER TABLE public.organizations
  ADD COLUMN IF NOT EXISTS data_region text NOT NULL DEFAULT 'unspecified',
  ADD COLUMN IF NOT EXISTS allowed_ai_provider_routes jsonb NOT NULL DEFAULT '["default"]'::jsonb,
  ADD COLUMN IF NOT EXISTS preferred_locale text NOT NULL DEFAULT 'en';

DO $$ BEGIN
  ALTER TABLE public.organizations
    ADD CONSTRAINT organizations_data_region_check
    CHECK (data_region IN (
      'unspecified', 'eu', 'us', 'me', 'apac', 'private', 'airgap_reserved'
    ));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  ALTER TABLE public.organizations
    ADD CONSTRAINT organizations_preferred_locale_check
    CHECK (preferred_locale IN ('en', 'ar'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

COMMENT ON COLUMN public.organizations.data_region IS
  'FR-18 declared data residency preference. Not an automatic infra move.';
COMMENT ON COLUMN public.organizations.allowed_ai_provider_routes IS
  'FR-18 allow-list of AI provider route keys (e.g. default, openai, gemini, local).';
COMMENT ON COLUMN public.organizations.preferred_locale IS
  'FR-18 preferred UI/report locale (en baseline, ar RTL).';

-- ---------------------------------------------------------------------------
-- 2. Per-organisation SSO / OIDC / SAML configuration
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.organization_sso_configs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations (id) ON DELETE CASCADE,
  protocol text NOT NULL DEFAULT 'oidc',
  enabled boolean NOT NULL DEFAULT false,
  -- Domain allow-list for discovery + JIT (lowercase, no @)
  allowed_domains text[] NOT NULL DEFAULT '{}',
  jit_enabled boolean NOT NULL DEFAULT true,
  default_member_role text NOT NULL DEFAULT 'viewer',
  -- Provider wiring (Supabase Auth / IdP metadata — no secrets in plaintext columns)
  provider_slug text,
  metadata_url text,
  entity_id text,
  attribute_email_claim text NOT NULL DEFAULT 'email',
  attribute_name_claim text NOT NULL DEFAULT 'name',
  notes text,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT organization_sso_configs_org_unique UNIQUE (organization_id),
  CONSTRAINT organization_sso_configs_protocol_check
    CHECK (protocol IN ('oidc', 'saml')),
  CONSTRAINT organization_sso_configs_role_check
    CHECK (default_member_role IN ('owner', 'admin', 'contributor', 'viewer', 'facilitator'))
);

CREATE INDEX IF NOT EXISTS organization_sso_configs_domain_gin
  ON public.organization_sso_configs USING gin (allowed_domains)
  WHERE deleted_at IS NULL AND enabled = true;

DROP TRIGGER IF EXISTS trg_organization_sso_configs_updated ON public.organization_sso_configs;
CREATE TRIGGER trg_organization_sso_configs_updated
  BEFORE UPDATE ON public.organization_sso_configs
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

ALTER TABLE public.organization_sso_configs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org members read SSO config" ON public.organization_sso_configs;
CREATE POLICY "Org members read SSO config"
  ON public.organization_sso_configs FOR SELECT TO authenticated
  USING (
    deleted_at IS NULL
    AND public.is_org_member(auth.uid(), organization_id)
  );

DROP POLICY IF EXISTS "Org managers write SSO config" ON public.organization_sso_configs;
CREATE POLICY "Org managers write SSO config"
  ON public.organization_sso_configs FOR ALL TO authenticated
  USING (
    deleted_at IS NULL
    AND EXISTS (
      SELECT 1 FROM public.organization_members m
      WHERE m.organization_id = organization_sso_configs.organization_id
        AND m.user_id = auth.uid()
        AND m.status = 'active'
        AND m.role IN ('owner', 'admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organization_members m
      WHERE m.organization_id = organization_sso_configs.organization_id
        AND m.user_id = auth.uid()
        AND m.status = 'active'
        AND m.role IN ('owner', 'admin')
    )
  );

-- Anonymous / signed-out discovery needs a narrow service path; authenticated
-- users may also discover their own domain via server fn (service role).
GRANT SELECT, INSERT, UPDATE ON public.organization_sso_configs TO authenticated;
GRANT ALL ON public.organization_sso_configs TO service_role;

COMMENT ON TABLE public.organization_sso_configs IS
  'FR-18 / FR security: per-org OIDC or SAML config with domain allow-list and JIT. SCIM not provisioned.';

-- ---------------------------------------------------------------------------
-- 3. Support access / break-glass (explicit, time-bound, NO impersonation)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.support_access_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations (id) ON DELETE CASCADE,
  workspace_id uuid NOT NULL REFERENCES public.workspaces (id) ON DELETE CASCADE,
  -- Support operator acts as themselves — never as the tenant user
  grantee_user_id uuid NOT NULL,
  granted_by uuid NOT NULL,
  reason text NOT NULL,
  scopes text[] NOT NULL DEFAULT ARRAY['read']::text[],
  starts_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz NOT NULL,
  revoked_at timestamptz,
  revoke_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT support_access_grants_window_check CHECK (ends_at > starts_at),
  CONSTRAINT support_access_grants_reason_len CHECK (char_length(reason) BETWEEN 8 AND 500)
);

CREATE INDEX IF NOT EXISTS support_access_grants_active_idx
  ON public.support_access_grants (grantee_user_id, workspace_id)
  WHERE revoked_at IS NULL;

CREATE OR REPLACE FUNCTION public.has_support_access(_user_id uuid, _workspace_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.support_access_grants g
    WHERE g.grantee_user_id = _user_id
      AND g.workspace_id = _workspace_id
      AND g.revoked_at IS NULL
      AND g.starts_at <= now()
      AND g.ends_at > now()
  );
$$;

REVOKE EXECUTE ON FUNCTION public.has_support_access(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_support_access(uuid, uuid) TO authenticated, service_role;

ALTER TABLE public.support_access_grants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Org managers read support grants" ON public.support_access_grants;
CREATE POLICY "Org managers read support grants"
  ON public.support_access_grants FOR SELECT TO authenticated
  USING (
    grantee_user_id = auth.uid()
    OR public.is_org_member(auth.uid(), organization_id)
  );

DROP POLICY IF EXISTS "Org managers insert support grants" ON public.support_access_grants;
CREATE POLICY "Org managers insert support grants"
  ON public.support_access_grants FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organization_members m
      WHERE m.organization_id = support_access_grants.organization_id
        AND m.user_id = auth.uid()
        AND m.status = 'active'
        AND m.role IN ('owner', 'admin')
    )
  );

DROP POLICY IF EXISTS "Org managers update support grants" ON public.support_access_grants;
CREATE POLICY "Org managers update support grants"
  ON public.support_access_grants FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.organization_members m
      WHERE m.organization_id = support_access_grants.organization_id
        AND m.user_id = auth.uid()
        AND m.status = 'active'
        AND m.role IN ('owner', 'admin')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.organization_members m
      WHERE m.organization_id = support_access_grants.organization_id
        AND m.user_id = auth.uid()
        AND m.status = 'active'
        AND m.role IN ('owner', 'admin')
    )
  );

GRANT SELECT, INSERT, UPDATE ON public.support_access_grants TO authenticated;
GRANT ALL ON public.support_access_grants TO service_role;

COMMENT ON TABLE public.support_access_grants IS
  'FR-16 time-bound support access. Grantee keeps own identity — impersonation prohibited.';
COMMENT ON FUNCTION public.has_support_access(uuid, uuid) IS
  'True when caller holds an unexpired, unrevoked support grant for the workspace.';

-- ===== 20260923360000_v2_19_content_governance.sql =====
-- V2-19 — Repository content governance and seed upgrade (additive)
-- Workflow: draft → review → approved → published → deprecated
-- Provenance fields + evidence class (example vs verified case study vs pattern).
-- Never invent outcomes, clients or ROI in seed data.

-- ---------------------------------------------------------------------------
-- 1. use_cases — governance columns
-- ---------------------------------------------------------------------------
ALTER TABLE public.use_cases
  ADD COLUMN IF NOT EXISTS license_usage_note text,
  ADD COLUMN IF NOT EXISTS content_owner_name text,
  ADD COLUMN IF NOT EXISTS content_owner_id uuid,
  ADD COLUMN IF NOT EXISTS content_reviewer_id uuid,
  ADD COLUMN IF NOT EXISTS content_reviewer_name text,
  ADD COLUMN IF NOT EXISTS last_reviewed_at timestamptz,
  ADD COLUMN IF NOT EXISTS superseded_by_id uuid,
  ADD COLUMN IF NOT EXISTS evidence_class text NOT NULL DEFAULT 'example',
  ADD COLUMN IF NOT EXISTS provenance_url text;


DO $$ BEGIN
  ALTER TABLE public.use_cases
    ADD CONSTRAINT use_cases_evidence_class_check
    CHECK (evidence_class IN ('example', 'verified_case_study', 'pattern_template'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  ALTER TABLE public.use_cases
    ADD CONSTRAINT use_cases_superseded_by_fkey
    FOREIGN KEY (superseded_by_id) REFERENCES public.use_cases (id) ON DELETE SET NULL;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- Align content_status vocabulary (text column — additive values only)
COMMENT ON COLUMN public.use_cases.content_status IS
  'Editorial workflow: draft | submitted_for_review | approved | published | unpublished | deprecated | archived';
COMMENT ON COLUMN public.use_cases.evidence_class IS
  'FR-01: example (illustrative) | verified_case_study (attributable) | pattern_template (reusable shape). Never invent ROI.';
COMMENT ON COLUMN public.use_cases.license_usage_note IS
  'FR-01 license / usage note shown to consumers.';
COMMENT ON COLUMN public.use_cases.last_reviewed_at IS
  'FR-01 last human review date (editorial).';
COMMENT ON COLUMN public.use_cases.superseded_by_id IS
  'FR-01 pointer to the record that replaces this one when deprecated.';

-- Add deprecated to enum if missing (Postgres ADD VALUE is transactional-safe IF NOT EXISTS on PG 15+)
DO $$ BEGIN
  ALTER TYPE public.use_case_status ADD VALUE IF NOT EXISTS 'deprecated';
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- ---------------------------------------------------------------------------
-- 2. use_case_patterns — governance + template taxonomy
-- ---------------------------------------------------------------------------
ALTER TABLE public.use_case_patterns
  ADD COLUMN IF NOT EXISTS slug text,
  ADD COLUMN IF NOT EXISTS evidence_class text NOT NULL DEFAULT 'pattern_template',
  ADD COLUMN IF NOT EXISTS template_kind text,
  ADD COLUMN IF NOT EXISTS sector_context text,
  ADD COLUMN IF NOT EXISTS provenance text NOT NULL DEFAULT 'aigilityx_editorial',
  ADD COLUMN IF NOT EXISTS provenance_note text,
  ADD COLUMN IF NOT EXISTS provenance_url text,
  ADD COLUMN IF NOT EXISTS license_usage_note text,
  ADD COLUMN IF NOT EXISTS content_owner_name text,
  ADD COLUMN IF NOT EXISTS content_reviewer_name text,
  ADD COLUMN IF NOT EXISTS last_reviewed_at timestamptz,
  ADD COLUMN IF NOT EXISTS superseded_by_id uuid,
  ADD COLUMN IF NOT EXISTS content_status text NOT NULL DEFAULT 'draft';

DO $$ BEGIN
  ALTER TABLE public.use_case_patterns
    ADD CONSTRAINT use_case_patterns_evidence_class_check
    CHECK (evidence_class IN ('example', 'verified_case_study', 'pattern_template'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  ALTER TABLE public.use_case_patterns
    ADD CONSTRAINT use_case_patterns_template_kind_check
    CHECK (template_kind IS NULL OR template_kind IN (
      'genai', 'rag', 'predictive_ml', 'computer_vision', 'automation', 'agentic_workflow'
    ));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  ALTER TABLE public.use_case_patterns
    ADD CONSTRAINT use_case_patterns_sector_context_check
    CHECK (sector_context IS NULL OR sector_context IN (
      'enterprise', 'sme', 'government', 'defense', 'regulated_industry'
    ));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS use_case_patterns_slug_uidx
  ON public.use_case_patterns (slug)
  WHERE slug IS NOT NULL;

DO $$ BEGIN
  ALTER TABLE public.use_case_patterns
    ADD CONSTRAINT use_case_patterns_superseded_by_fkey
    FOREIGN KEY (superseded_by_id) REFERENCES public.use_case_patterns (id) ON DELETE SET NULL;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

COMMENT ON TABLE public.use_case_patterns IS
  'FR-01 reusable pattern templates. Seed only reviewed, attributable shapes — no invented clients/ROI.';
COMMENT ON COLUMN public.use_case_patterns.sample_kpis IS
  'Metric *categories* only. Never store fabricated numeric outcomes.';

-- Extend anon column-level SELECT so public catalogue can read governance fields
-- once operators apply this migration (see also 20260929120000 for already-live DBs).
GRANT SELECT (
  provenance_url,
  evidence_class,
  license_usage_note,
  content_owner_name,
  content_owner_id,
  content_reviewer_id,
  content_reviewer_name,
  last_reviewed_at,
  superseded_by_id
) ON public.use_cases TO anon;

-- ===== 20260923360100_v2_19_pattern_template_seed.sql =====
-- V2-19 seed — reviewed pattern templates only.
-- Evidence class = pattern_template. No client names. No numeric ROI.
-- Idempotent on slug.

INSERT INTO public.use_case_patterns (
  slug, title, summary, business_problem, status, content_status, evidence_class,
  template_kind, sector_context, provenance, provenance_note, license_usage_note,
  content_owner_name, content_reviewer_name, last_reviewed_at,
  sample_kpis, controls, access_tier
)
VALUES
(
  'genai-enterprise',
  'Enterprise GenAI drafting with human approval',
  'Draft internal communications or documents with mandatory human review before release.',
  'Knowledge workers spend disproportionate time on first drafts of routine documents.',
  'published', 'published', 'pattern_template', 'genai', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["cycle time to first draft","human edit rate","policy exception rate"]'::jsonb,
  '["human approval gate","prompt/output logging","data-classification filter"]'::jsonb,
  'free'
),
(
  'genai-sme',
  'SME customer-reply drafting assistant',
  'Suggest reply drafts for common customer questions; agent always sends the final message.',
  'Small teams lack capacity to answer repetitive inquiries consistently.',
  'published', 'published', 'pattern_template', 'genai', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["time to first response","reply acceptance rate"]'::jsonb,
  '["PII redaction","human send control","tone/brand checklist"]'::jsonb,
  'free'
),
(
  'genai-government',
  'Public-service correspondence drafting',
  'Assist caseworkers drafting citizen correspondence with mandatory supervisor release.',
  'Case volumes create backlog on routine correspondence.',
  'published', 'published', 'pattern_template', 'genai', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["correspondence backlog","supervisor rejection rate"]'::jsonb,
  '["records retention","accessibility review","appeal path"]'::jsonb,
  'free'
),
(
  'genai-defense',
  'Mission planning narrative assistant (non-operational)',
  'Support staff officers drafting planning narratives offline from operational systems.',
  'Planning staff spend time reformatting known inputs into narrative form.',
  'published', 'published', 'pattern_template', 'genai', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["staff hours on narrative packaging"]'::jsonb,
  '["air-gap / offline mode","classification boundary","no autonomous action"]'::jsonb,
  'free'
),
(
  'genai-regulated-industry',
  'Regulated disclosure draft assistant',
  'Help prepare first drafts of regulated disclosures; compliance owns release.',
  'Disclosure cycles consume scarce compliance capacity on formatting and first pass.',
  'published', 'published', 'pattern_template', 'genai', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["draft turnaround","compliance rework rate"]'::jsonb,
  '["regulated lexicon filter","dual control release","audit trail"]'::jsonb,
  'free'
),
(
  'rag-enterprise',
  'Enterprise policy Q&A over approved corpus',
  'Answer employee questions only from a curated, versioned policy corpus with citations.',
  'Employees cannot reliably find the current approved policy answer.',
  'published', 'published', 'pattern_template', 'rag', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["citation coverage","unsupported-answer rate","time-to-answer"]'::jsonb,
  '["corpus ACL","citation required","stale-document flag"]'::jsonb,
  'free'
),
(
  'rag-sme',
  'SME product-handbook assistant',
  'Retrieve answers from the company''s product handbook with source links.',
  'New hires and partners ask the same handbook questions repeatedly.',
  'published', 'published', 'pattern_template', 'rag', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["deflection of repeat questions","handbook hit rate"]'::jsonb,
  '["single source of truth","no external web browse"]'::jsonb,
  'free'
),
(
  'rag-government',
  'Citizen guidance retrieval with citations',
  'Retrieve published guidance for citizens with clear citations and ''not legal advice'' notice.',
  'Citizens struggle to navigate fragmented published guidance.',
  'published', 'published', 'pattern_template', 'rag', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["citation presence","escalation to human rate"]'::jsonb,
  '["published-corpus only","disclaimer","language accessibility"]'::jsonb,
  'free'
),
(
  'rag-defense',
  'Doctrine library retrieval (classified-aware)',
  'Retrieve from an authorized doctrine library; refuse out-of-corpus questions.',
  'Staff lose time locating the correct doctrine excerpt.',
  'published', 'published', 'pattern_template', 'rag', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["retrieval precision proxies","refuse rate for OOD queries"]'::jsonb,
  '["classification labels","need-to-know ACL","no generative freestyle"]'::jsonb,
  'free'
),
(
  'rag-regulated-industry',
  'Procedure retrieval for frontline staff',
  'Return the current approved procedure step with version stamp.',
  'Frontline staff risk using outdated printed procedures.',
  'published', 'published', 'pattern_template', 'rag', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["version match rate","procedure open-to-action time"]'::jsonb,
  '["version pinning","offline cache policy","change notification"]'::jsonb,
  'free'
),
(
  'predictive-ml-enterprise',
  'Enterprise demand / workload forecast support',
  'Produce forecasts as decision support; planners own the plan.',
  'Planners lack timely signal on demand shifts.',
  'published', 'published', 'pattern_template', 'predictive_ml', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["forecast residual error band","planner override rate"]'::jsonb,
  '["feature lineage","drift monitoring","human plan ownership"]'::jsonb,
  'free'
),
(
  'predictive-ml-sme',
  'SME inventory replenishment signal',
  'Flag SKUs likely to stock out; purchasing confirms orders.',
  'Stockouts and overstock both hurt cash and service.',
  'published', 'published', 'pattern_template', 'predictive_ml', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["stockout incidents","excess inventory days"]'::jsonb,
  '["supplier lead-time assumptions documented","human order confirm"]'::jsonb,
  'free'
),
(
  'predictive-ml-government',
  'Service demand forecast for staffing',
  'Forecast expected service volumes to inform staffing — not automated rostering.',
  'Demand spikes create citizen wait times.',
  'published', 'published', 'pattern_template', 'predictive_ml', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["wait-time trend","forecast vs actual band"]'::jsonb,
  '["fairness review","no automated denial of service"]'::jsonb,
  'free'
),
(
  'predictive-ml-defense',
  'Logistics demand signal (support systems)',
  'Estimate consumable demand for logistics planning with human confirmation.',
  'Logistics planners need earlier demand signals for consumables.',
  'published', 'published', 'pattern_template', 'predictive_ml', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["fill-rate trend","planner acceptance"]'::jsonb,
  '["non-operational scope","model card","human confirmation"]'::jsonb,
  'free'
),
(
  'predictive-ml-regulated-industry',
  'Risk-score decision support (non-binding)',
  'Surface a risk score to underwriters/analysts; humans make the decision.',
  'Analysts need consistent risk signals without ceding authority.',
  'published', 'published', 'pattern_template', 'predictive_ml', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["override rate","documentation completeness"]'::jsonb,
  '["explainability summary","adverse-action process","model monitoring"]'::jsonb,
  'free'
),
(
  'computer-vision-enterprise',
  'Enterprise visual inspection assist',
  'Flag potential defects on a line; quality engineers confirm disposition.',
  'Manual inspection misses intermittent defects under volume.',
  'published', 'published', 'pattern_template', 'computer_vision', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["false-positive rate band","engineer confirm latency"]'::jsonb,
  '["lighting/calibration SOP","human disposition","privacy of workers"]'::jsonb,
  'free'
),
(
  'computer-vision-sme',
  'SME shelf / stock visual check',
  'Detect empty shelf facings from store cameras or handheld photos for staff follow-up.',
  'Small retailers lack continuous shelf auditing capacity.',
  'published', 'published', 'pattern_template', 'computer_vision', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["facing gap detection rate","staff follow-up completion"]'::jsonb,
  '["camera purpose notice","no biometric ID","human restock action"]'::jsonb,
  'free'
),
(
  'computer-vision-government',
  'Infrastructure condition photo triage',
  'Triage citizen/inspector photos of infrastructure issues for work-order queueing.',
  'Inspection photo backlogs delay maintenance prioritization.',
  'published', 'published', 'pattern_template', 'computer_vision', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["triage latency","misroute rate"]'::jsonb,
  '["geolocation minimization","human work-order create"]'::jsonb,
  'free'
),
(
  'computer-vision-defense',
  'Equipment condition assist (non-targeting)',
  'Assist maintainers reviewing equipment condition imagery; no targeting use.',
  'Maintainers need consistent first-pass condition cues.',
  'published', 'published', 'pattern_template', 'computer_vision', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["maintainer acceptance","rework after assist"]'::jsonb,
  '["explicit non-targeting scope","classification handling"]'::jsonb,
  'free'
),
(
  'computer-vision-regulated-industry',
  'Safety PPE compliance assist',
  'Flag possible PPE non-compliance for supervisor follow-up — not automated discipline.',
  'Safety teams cannot watch every zone continuously.',
  'published', 'published', 'pattern_template', 'computer_vision', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["flag precision proxies","supervisor follow-up rate"]'::jsonb,
  '["no automated sanctions","worker notice","retention limits"]'::jsonb,
  'free'
),
(
  'automation-enterprise',
  'Enterprise invoice field extraction + queue',
  'Extract invoice fields into AP queue; clerks confirm before posting.',
  'AP clerks re-key high volumes of similar invoices.',
  'published', 'published', 'pattern_template', 'automation', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["straight-through candidate rate","clerk correction rate"]'::jsonb,
  '["dual control posting","vendor master checks"]'::jsonb,
  'free'
),
(
  'automation-sme',
  'SME order-status status sync',
  'Push order status updates from system of record to customer channels with templates.',
  'Owners manually copy status into email/chat.',
  'published', 'published', 'pattern_template', 'automation', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["manual status touches","customer chase messages"]'::jsonb,
  '["template approval","PII minimization"]'::jsonb,
  'free'
),
(
  'automation-government',
  'Form intake validation assist',
  'Validate required fields and attachments on intake forms before case creation.',
  'Incomplete submissions create rework loops for citizens and staff.',
  'published', 'published', 'pattern_template', 'automation', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["incomplete submission rate","rework cycles"]'::jsonb,
  '["accessibility","clear error messages","human exception path"]'::jsonb,
  'free'
),
(
  'automation-defense',
  'Support-ticket routing assist',
  'Suggest ticket routing for IT/support desks; agents confirm assignment.',
  'Misrouted tickets delay resolution.',
  'published', 'published', 'pattern_template', 'automation', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["first-route accuracy proxies","agent override rate"]'::jsonb,
  '["no auto-close","audit of overrides"]'::jsonb,
  'free'
),
(
  'automation-regulated-industry',
  'KYC document checklist automation',
  'Check that required KYC documents are present before analyst review.',
  'Analysts waste time on incomplete KYC packs.',
  'published', 'published', 'pattern_template', 'automation', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["pack completeness rate","analyst idle waits"]'::jsonb,
  '["retention rules","human KYC decision"]'::jsonb,
  'free'
),
(
  'agentic-workflow-enterprise',
  'Enterprise research agent with human checkpoints',
  'Agent gathers internal sources into a brief; human approves any external send or action.',
  'Analysts spend cycles assembling known internal sources.',
  'published', 'published', 'pattern_template', 'agentic_workflow', 'enterprise',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["brief assembly time","checkpoint rejection rate"]'::jsonb,
  '["tool allow-list","kill switch","action limits"]'::jsonb,
  'free'
),
(
  'agentic-workflow-sme',
  'SME scheduling agent (propose only)',
  'Propose meeting or job slots; human confirms bookings.',
  'Owners lose time coordinating schedules across channels.',
  'published', 'published', 'pattern_template', 'agentic_workflow', 'sme',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["propose-to-confirm latency","cancelled proposes"]'::jsonb,
  '["no silent booking","calendar write gated"]'::jsonb,
  'free'
),
(
  'agentic-workflow-government',
  'Case preparation agent with officer control',
  'Assemble case packs from approved systems; officer decides next step.',
  'Officers spend time gathering the same case artifacts repeatedly.',
  'published', 'published', 'pattern_template', 'agentic_workflow', 'government',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["pack completeness","officer edit distance"]'::jsonb,
  '["segregation of duties","no auto-decision","audit log"]'::jsonb,
  'free'
),
(
  'agentic-workflow-defense',
  'Logistics coordination agent (advisory)',
  'Propose logistics coordination steps inside policy bounds; human executes.',
  'Coordination overhead slows routine logistics tasks.',
  'published', 'published', 'pattern_template', 'agentic_workflow', 'defense',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["proposal acceptance","policy violation blocks"]'::jsonb,
  '["sandbox","kill switch","no weapon/targeting tools"]'::jsonb,
  'free'
),
(
  'agentic-workflow-regulated-industry',
  'Compliance evidence gathering agent',
  'Collect evidence artifacts for a control test; compliance reviewer closes the finding.',
  'Evidence chase consumes audit cycles.',
  'published', 'published', 'pattern_template', 'agentic_workflow', 'regulated_industry',
  'aigilityx_editorial',
  'AIgilityX editorial pattern. Reviewed for structure and honesty. Contains no client names and no measured outcomes.',
  'UseCasesX™ editorial pattern template. Free to adapt inside a licensed workspace. Do not republish as a verified case study without independent attribution.',
  'AIgilityX Editorial', 'AIgilityX Editorial', '2026-09-24T00:00:00Z',
  '["evidence pack lead time","re-open rate"]'::jsonb,
  '["read-only connectors preferred","human close only"]'::jsonb,
  'free'
)
ON CONFLICT (slug) WHERE slug IS NOT NULL DO UPDATE SET
  title = EXCLUDED.title,
  summary = EXCLUDED.summary,
  business_problem = EXCLUDED.business_problem,
  status = EXCLUDED.status,
  content_status = EXCLUDED.content_status,
  evidence_class = EXCLUDED.evidence_class,
  template_kind = EXCLUDED.template_kind,
  sector_context = EXCLUDED.sector_context,
  provenance = EXCLUDED.provenance,
  provenance_note = EXCLUDED.provenance_note,
  license_usage_note = EXCLUDED.license_usage_note,
  content_owner_name = EXCLUDED.content_owner_name,
  content_reviewer_name = EXCLUDED.content_reviewer_name,
  last_reviewed_at = EXCLUDED.last_reviewed_at,
  sample_kpis = EXCLUDED.sample_kpis,
  controls = EXCLUDED.controls,
  updated_at = now();

-- ===== 20260929120000_v2_19_anon_use_cases_column_grants.sql =====
-- V2-19 follow-up: extend anon column-level SELECT on use_cases.
-- Root cause: 20260907160000 revoked table SELECT from anon and granted a
-- fixed column list. Later additive columns (quality_*, provenance_url,
-- V2-19 governance fields, submitted_by) were never added to that grant, so
-- publicClient() listUseCases fails with:
--   permission denied for table use_cases (42501)
-- while SELECT id, title still works.

GRANT SELECT (
  provenance_url,
  quality_status,
  quality_checked_at,
  submitted_by,
  evidence_class,
  license_usage_note,
  content_owner_name,
  content_owner_id,
  content_reviewer_id,
  content_reviewer_name,
  last_reviewed_at,
  superseded_by_id
) ON public.use_cases TO anon;

-- ===== 20260929180000_founding_access_requests.sql =====
-- Founding Access request → review → invite flow.
-- Pre-signup lead capture: anon may INSERT only. Admins review and invite.
-- Additive only.

CREATE TABLE IF NOT EXISTS public.founding_access_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name text NOT NULL,
  work_email text NOT NULL,
  organization text NOT NULL,
  role_title text,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'rejected')),
  requested_at timestamptz NOT NULL DEFAULT now(),
  reviewed_at timestamptz,
  reviewed_by uuid,
  notes text,
  invite_user_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT founding_access_requests_email_format
    CHECK (
      work_email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
      AND length(work_email) BETWEEN 3 AND 320
    ),
  CONSTRAINT founding_access_requests_name_len
    CHECK (length(trim(full_name)) BETWEEN 1 AND 120),
  CONSTRAINT founding_access_requests_org_len
    CHECK (length(trim(organization)) BETWEEN 1 AND 200)
);

-- One open request per email; history of decided rows is allowed.
CREATE UNIQUE INDEX IF NOT EXISTS founding_access_requests_pending_email_key
  ON public.founding_access_requests (lower(work_email))
  WHERE status = 'pending';

CREATE INDEX IF NOT EXISTS founding_access_requests_status_requested_idx
  ON public.founding_access_requests (status, requested_at DESC);

GRANT INSERT ON public.founding_access_requests TO anon, authenticated;
GRANT SELECT, UPDATE ON public.founding_access_requests TO authenticated;
GRANT ALL ON public.founding_access_requests TO service_role;

ALTER TABLE public.founding_access_requests ENABLE ROW LEVEL SECURITY;

-- Anon / authenticated: INSERT only (column whitelist via WITH CHECK).
DROP POLICY IF EXISTS "Anyone can submit founding access request" ON public.founding_access_requests;
CREATE POLICY "Anyone can submit founding access request"
  ON public.founding_access_requests
  AS PERMISSIVE
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (
    coalesce(status, 'pending') = 'pending'
    AND reviewed_at IS NULL
    AND reviewed_by IS NULL
    AND notes IS NULL
    AND invite_user_id IS NULL
    AND work_email IS NOT NULL
    AND length(work_email) BETWEEN 3 AND 320
    AND work_email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
    AND length(trim(full_name)) BETWEEN 1 AND 120
    AND length(trim(organization)) BETWEEN 1 AND 200
  );

-- No SELECT / UPDATE / DELETE policies for anon → denied by default.

DROP POLICY IF EXISTS "Admins read founding access requests" ON public.founding_access_requests;
CREATE POLICY "Admins read founding access requests"
  ON public.founding_access_requests
  FOR SELECT
  TO authenticated
  USING (public.is_admin_tier(auth.uid()));

DROP POLICY IF EXISTS "Admins update founding access requests" ON public.founding_access_requests;
CREATE POLICY "Admins update founding access requests"
  ON public.founding_access_requests
  FOR UPDATE
  TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));

DROP TRIGGER IF EXISTS founding_access_requests_updated_at ON public.founding_access_requests;
CREATE TRIGGER founding_access_requests_updated_at
  BEFORE UPDATE ON public.founding_access_requests
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ===== 20261028180000_rls_telemetry_and_role_hardening.sql =====
-- Additive RLS hardening (enterprise readiness).
-- Owner applies to TEST project first. Do NOT run against production from agents.
-- Idempotent: DROP POLICY IF EXISTS + CREATE POLICY. No table/column drops.

-- ---------------------------------------------------------------------------
-- 1. user_roles — only super_admin may INSERT / UPDATE / DELETE
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Admins manage roles" ON public.user_roles;
DROP POLICY IF EXISTS "Super admins manage roles" ON public.user_roles;

CREATE POLICY "Super admins manage roles"
  ON public.user_roles
  FOR ALL
  TO authenticated
  USING (public.has_role(auth.uid(), 'super_admin'::public.app_role))
  WITH CHECK (public.has_role(auth.uid(), 'super_admin'::public.app_role));

-- Keep self-read (if present from prior migrations).
DROP POLICY IF EXISTS "Users view their own roles" ON public.user_roles;
CREATE POLICY "Users view their own roles"
  ON public.user_roles
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 2. use_case_views — no unrestricted insert; anon may log with null user_id
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Anyone log view" ON public.use_case_views;
DROP POLICY IF EXISTS "Log own view" ON public.use_case_views;

CREATE POLICY "Log own view"
  ON public.use_case_views
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (
    (auth.uid() IS NULL AND user_id IS NULL)
    OR user_id = auth.uid()
  );

-- ---------------------------------------------------------------------------
-- 3. use_case_downloads — same pattern
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Anyone log download" ON public.use_case_downloads;
DROP POLICY IF EXISTS "Log own download" ON public.use_case_downloads;

CREATE POLICY "Log own download"
  ON public.use_case_downloads
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (
    (auth.uid() IS NULL AND user_id IS NULL)
    OR user_id = auth.uid()
  );

-- ---------------------------------------------------------------------------
-- 4. integration_events — authenticated only; user_id must match caller
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Anyone log integration event" ON public.integration_events;
DROP POLICY IF EXISTS "Log own integration event" ON public.integration_events;

CREATE POLICY "Log own integration event"
  ON public.integration_events
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid());

COMMENT ON POLICY "Super admins manage roles" ON public.user_roles IS
  'Enterprise readiness: role grants restricted to super_admin.';
COMMENT ON POLICY "Log own view" ON public.use_case_views IS
  'Telemetry insert: user_id IS NULL (anon) OR user_id = auth.uid().';

-- ===== 20261111111500_gate_decisions_server_only.sql =====
-- Decisions (approve/hold/reject/conditions/changes) and closing open items
-- are only written by the permission-checked server workflow (service role).
DROP POLICY IF EXISTS "Workspace editors update gate reviews" ON public.decision_gate_reviews;
CREATE POLICY "Workspace editors update gate reviews"
  ON public.decision_gate_reviews FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id)
         AND status IN ('draft', 'submitted', 'in_review', 'changes_requested'))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id)
              AND status IN ('draft', 'submitted', 'in_review'));

DROP POLICY IF EXISTS "Workspace editors insert gate reviews" ON public.decision_gate_reviews;
CREATE POLICY "Workspace editors insert gate reviews"
  ON public.decision_gate_reviews FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id)
              AND status IN ('draft', 'submitted'));

DROP POLICY IF EXISTS "Workspace editors insert gate events" ON public.decision_gate_events;
CREATE POLICY "Workspace editors insert gate events"
  ON public.decision_gate_events FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id) AND action = 'submit');

DROP POLICY IF EXISTS "Workspace editors insert gate open items" ON public.decision_gate_open_items;
CREATE POLICY "Workspace editors insert gate open items"
  ON public.decision_gate_open_items FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id) AND status = 'open');

DROP POLICY IF EXISTS "Workspace editors update gate open items" ON public.decision_gate_open_items;
CREATE POLICY "Workspace editors update gate open items"
  ON public.decision_gate_open_items FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id) AND status = 'open')
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id) AND status = 'open');

-- ===== 20261219063500_pro_write_gate_and_erp_verification_guard.sql =====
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

