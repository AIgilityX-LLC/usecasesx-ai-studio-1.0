
-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Phase 2: CREATE TYPE (enums)
-- ---------------------------------------------------------------------------
CREATE TYPE public.app_role AS ENUM ('admin', 'moderator', 'contributor', 'viewer', 'super_admin', 'ai_hub_admin', 'usecasex_admin', 'content_manager', 'reviewer', 'editor', 'user');
CREATE TYPE public.maturity_stage AS ENUM ('concept', 'prototype', 'pilot', 'production', 'scaled');
CREATE TYPE public.opportunity_source AS ENUM ('scratch', 'repository', 'workshop', 'referral');
CREATE TYPE public.opportunity_status AS ENUM ('signal', 'opportunity', 'qualified', 'converted', 'deferred', 'archived');
CREATE TYPE public.opportunity_urgency AS ENUM ('now', 'next', 'later', 'unknown');
CREATE TYPE public.org_unit_type AS ENUM ('group', 'company', 'business_unit', 'department', 'team', 'program', 'project');
CREATE TYPE public.submission_status AS ENUM ('draft', 'submitted', 'in_review', 'approved', 'rejected');
CREATE TYPE public.use_case_status AS ENUM ('draft', 'review', 'published', 'archived', 'submitted_for_review', 'approved', 'unpublished');
CREATE TYPE public.use_case_visibility AS ENUM ('free_lite', 'pro', 'both', 'hidden');

-- ---------------------------------------------------------------------------
-- Phase 3: CREATE TABLE (no foreign keys; dependency order)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.ai_capabilities (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.ai_engines (
  allow_workspace_keys boolean NOT NULL DEFAULT true,
  base_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  editions text[] NOT NULL DEFAULT ARRAY['pro','enterprise']::text[],
  enabled boolean NOT NULL DEFAULT false,
  fallback_to_default boolean NOT NULL DEFAULT true,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_default boolean NOT NULL DEFAULT false,
  label text NOT NULL,
  model_id text NOT NULL,
  provider text NOT NULL,
  route text NOT NULL DEFAULT 'gateway',
  slug text NOT NULL UNIQUE,
  sort_order integer NOT NULL DEFAULT 100,
  tagline text,
  tier text NOT NULL DEFAULT 'balanced',
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.ai_engine_credentials (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  engine_slug text NOT NULL UNIQUE,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  key_ciphertext text NOT NULL,
  key_hint text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.ai_usage_events (
  completion_tokens integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  duration_ms integer,
  entity_id uuid,
  entity_type text,
  error_kind text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  model text NOT NULL,
  organization_id uuid,
  prompt_tokens integer,
  prompt_version text,
  provider_alias text NOT NULL,
  status text NOT NULL DEFAULT 'ok',
  task text NOT NULL,
  total_tokens integer,
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.audit_events (
  actor_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_id uuid,
  entity_type text NOT NULL,
  event_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  new_value jsonb,
  organization_id uuid,
  previous_value jsonb,
  request_id text,
  severity text NOT NULL DEFAULT 'info',
  source text,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.business_functions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.business_objectives (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.collections (
  created_at timestamptz NOT NULL DEFAULT now(),
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_public boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  share_token uuid NOT NULL DEFAULT gen_random_uuid(),
  slug text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.consent_records (
  analytics boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  decided_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  marketing boolean NOT NULL DEFAULT false,
  organization_id uuid,
  policy_version text NOT NULL DEFAULT 'v1',
  source text NOT NULL DEFAULT 'banner',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.countries (
  code text NOT NULL UNIQUE,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  region text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.cron_hook_tokens (
  created_at timestamptz NOT NULL DEFAULT now(),
  name text NOT NULL,
  token text NOT NULL,
  PRIMARY KEY (name)
);

CREATE TABLE IF NOT EXISTS public.cta_events (
  created_at timestamptz NOT NULL DEFAULT now(),
  cta text NOT NULL,
  device text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  referrer_host text,
  result_count integer,
  search_query text,
  session_id text,
  source_page text,
  target_platform text,
  target_route text,
  use_case_id uuid,
  user_id uuid,
  utm_campaign text,
  utm_medium text,
  utm_source text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.data_deletion_requests (
  cancelled_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  effective_at timestamptz NOT NULL DEFAULT (now() + interval '30 days'),
  grace_days integer NOT NULL DEFAULT 30,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  reason text,
  requested_at timestamptz NOT NULL DEFAULT now(),
  scope jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL DEFAULT 'scheduled',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.data_export_requests (
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  error_message text,
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '7 days'),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  payload jsonb,
  payload_bytes integer NOT NULL DEFAULT 0,
  progress integer NOT NULL DEFAULT 0,
  requested_at timestamptz NOT NULL DEFAULT now(),
  row_counts jsonb NOT NULL DEFAULT '{}'::jsonb,
  scope text[] NOT NULL DEFAULT ARRAY['profile',
  'opportunities',
  'use_cases',
  'portfolios',
  'saved',
  'feedback',
  'consents'],
  status text NOT NULL DEFAULT 'pending',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.demo_reset_log (
  actor_id uuid,
  actor_label text,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  result jsonb NOT NULL DEFAULT '{}'::jsonb,
  scenario_key text,
  scope text NOT NULL DEFAULT 'all',
  status text NOT NULL DEFAULT 'ok',
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.external_module_links (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  label text NOT NULL,
  module text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  url text NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.generated_reports (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  kind text NOT NULL,
  organization_id uuid,
  payload jsonb,
  title text NOT NULL,
  use_case_count integer NOT NULL DEFAULT 0,
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.gov_functions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.industries (
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.integration_events (
  created_at timestamptz NOT NULL DEFAULT now(),
  event_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  payload jsonb,
  source_module text NOT NULL,
  target_module text NOT NULL,
  use_case_id uuid,
  user_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.lead_captures (
  company text,
  confirmation_attempts integer NOT NULL DEFAULT 0,
  confirmation_last_attempt_at timestamptz,
  confirmation_last_error text,
  confirmation_next_retry_at timestamptz,
  confirmation_sent_at timestamptz,
  confirmation_status text NOT NULL DEFAULT 'pending',
  country text,
  created_at timestamptz NOT NULL DEFAULT now(),
  cta text,
  eligible boolean,
  email text NOT NULL,
  full_name text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  industry text,
  interest_area text,
  lead_status text NOT NULL DEFAULT 'new',
  notes text,
  reference_id text DEFAULT ('UCX-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))),
  referrer_host text,
  role text,
  source_page text,
  source_use_case uuid,
  utm_campaign text,
  utm_medium text,
  utm_source text,
  waitlist_status text NOT NULL DEFAULT 'pending',
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.lead_events (
  actor_id uuid,
  actor_label text,
  correlation_id text,
  created_at timestamptz NOT NULL DEFAULT now(),
  detail text,
  event_type text NOT NULL,
  from_status text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  lead_id uuid NOT NULL,
  to_status text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.module_events (
  created_at timestamptz NOT NULL DEFAULT now(),
  event_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  metadata jsonb NOT NULL DEFAULT '{}',
  module_key text NOT NULL,
  user_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.organizations (
  country text,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  industry text,
  is_demo boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  plan text NOT NULL DEFAULT 'lite',
  type text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.organization_members (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invited_by uuid,
  joined_at timestamptz NOT NULL DEFAULT now(),
  organization_id uuid NOT NULL,
  role text NOT NULL DEFAULT 'viewer',
  status text NOT NULL DEFAULT 'active',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  UNIQUE (organization_id, user_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.organization_units (
  created_at timestamptz NOT NULL DEFAULT now(),
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_active boolean NOT NULL DEFAULT true,
  name text NOT NULL,
  organization_id uuid NOT NULL,
  parent_id uuid,
  slug text,
  sort_order integer NOT NULL DEFAULT 0,
  unit_type public.org_unit_type NOT NULL DEFAULT 'department',
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, slug),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_browser_suite_runs (
  actor_email text,
  actor_id uuid,
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  duration_ms integer NOT NULL DEFAULT 0,
  failed integer NOT NULL DEFAULT 0,
  failing_specs jsonb NOT NULL DEFAULT '[]'::jsonb,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  notes text,
  participant_email text,
  passed integer NOT NULL DEFAULT 0,
  skipped integer NOT NULL DEFAULT 0,
  spec_results jsonb NOT NULL DEFAULT '[]'::jsonb,
  suite text NOT NULL DEFAULT 'p0-p1',
  total integer NOT NULL DEFAULT 0,
  verdict text NOT NULL DEFAULT 'unknown',
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_invitations (
  activated_at timestamptz,
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  email text NOT NULL,
  full_name text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invite_token text NOT NULL DEFAULT encode(gen_random_bytes(24), 'hex') UNIQUE,
  invited_at timestamptz NOT NULL DEFAULT now(),
  invited_by uuid,
  notes text,
  organization text,
  registered_at timestamptz,
  source text NOT NULL DEFAULT 'manual',
  status text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_applications (
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  country text,
  created_at timestamptz NOT NULL DEFAULT now(),
  decided_at timestamptz,
  decided_by uuid,
  decision_reason text,
  email text NOT NULL,
  full_name text NOT NULL,
  goals text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invitation_id uuid,
  organization text NOT NULL,
  referrer text,
  role_title text,
  sector text,
  source text NOT NULL DEFAULT 'self_serve',
  status text NOT NULL DEFAULT 'requested',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_agent text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_audit_events (
  action text NOT NULL,
  actor_id uuid,
  actor_kind text NOT NULL DEFAULT 'admin',
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  created_at timestamptz NOT NULL DEFAULT now(),
  from_status text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invitation_id uuid,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  reason text,
  subject_email text,
  subject_user_id uuid,
  to_status text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_checkpoint_responses (
  advisory_interest boolean NOT NULL DEFAULT false,
  blocked boolean NOT NULL DEFAULT false,
  checkpoint text NOT NULL,
  comment text,
  context_route text,
  created_at timestamptz NOT NULL DEFAULT now(),
  effort_rating smallint,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  journey_stage text,
  mission_step text,
  organization_id uuid,
  pilot_id uuid,
  portfolio_id uuid,
  rating smallint,
  use_case_ids uuid[] NOT NULL DEFAULT '{}'::uuid[],
  user_id uuid NOT NULL DEFAULT auth.uid(),
  value_rating smallint,
  willingness text,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_launch_check_runs (
  actor_email text,
  actor_id uuid,
  cohort text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  errored integer NOT NULL DEFAULT 0,
  failed integer NOT NULL DEFAULT 0,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  p0_failures integer NOT NULL DEFAULT 0,
  passed integer NOT NULL DEFAULT 0,
  results jsonb NOT NULL DEFAULT '[]'::jsonb,
  skipped integer NOT NULL DEFAULT 0,
  total integer NOT NULL DEFAULT 0,
  trigger text NOT NULL DEFAULT 'manual',
  trigger_detail text,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_milestone_approvals (
  cohort TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  decided_at TIMESTAMP WITH TIME ZONE,
  decided_by UUID,
  decided_by_label TEXT,
  decision_note TEXT,
  evidence JSONB NOT NULL DEFAULT '{}'::jsonb,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  milestone_key TEXT NOT NULL,
  participant_note TEXT,
  status TEXT NOT NULL DEFAULT 'submitted',
  submitted_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  user_id UUID NOT NULL,
  UNIQUE (user_id, cohort, milestone_key),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_onboarding_profiles (
  ai_experience text NOT NULL,
  availability text,
  cohort text NOT NULL,
  completed_at timestamp with time zone NOT NULL DEFAULT now(),
  contact_consent boolean NOT NULL DEFAULT false,
  country text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  expected_use_cases text,
  full_name text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invitation_id uuid,
  organization text NOT NULL,
  primary_goal text NOT NULL,
  role_title text NOT NULL,
  sector text NOT NULL,
  team_size text,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  UNIQUE (user_id, cohort),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_rc_waivers (
  approved_by uuid NOT NULL,
  approver_name text NOT NULL,
  approver_role text NOT NULL,
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  reason text NOT NULL,
  revoke_reason text,
  revoked_at timestamptz,
  revoked_by uuid,
  scope text NOT NULL DEFAULT 'pilot_evidence',
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_reminder_dispatches (
  channel text NOT NULL DEFAULT 'email',
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  created_at timestamptz NOT NULL DEFAULT now(),
  detail text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  idempotency_key text NOT NULL,
  invitation_id uuid,
  kind text NOT NULL,
  recipient_email text NOT NULL,
  status text NOT NULL DEFAULT 'queued',
  updated_at timestamptz NOT NULL DEFAULT now(),
  window_days integer,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_reminders (
  actor_id uuid,
  body text NOT NULL,
  checkpoint text,
  created_at timestamptz NOT NULL DEFAULT now(),
  dismissed_at timestamptz,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invitation_id uuid,
  kind text NOT NULL,
  mission_step text,
  read_at timestamptz,
  target_route text,
  title text NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_settings (
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  id boolean NOT NULL DEFAULT true,
  invitations_paused boolean NOT NULL DEFAULT false,
  pause_reason text,
  paused_at timestamptz,
  paused_by uuid,
  seat_target integer NOT NULL DEFAULT 25,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.pilot_verdict_snapshots (
  checkpoint_answers integer NOT NULL,
  cohort text NOT NULL DEFAULT 'founding-pilot-2026-08',
  created_at timestamptz NOT NULL DEFAULT now(),
  evidence_gap_state text,
  freeze_recommended boolean NOT NULL DEFAULT false,
  headline text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invited integer NOT NULL DEFAULT 0,
  p0_count integer NOT NULL DEFAULT 0,
  p1_count integer NOT NULL DEFAULT 0,
  reasons jsonb NOT NULL DEFAULT '[]'::jsonb,
  recorded_by uuid,
  registered integer NOT NULL DEFAULT 0,
  verdict text NOT NULL,
  waiver_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.plans (
  code text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  description text,
  limits jsonb NOT NULL DEFAULT '{}'::jsonb,
  name text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (code)
);

CREATE TABLE IF NOT EXISTS public.entitlements (
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  granted_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  notes text,
  organization_id uuid NOT NULL,
  plan_code text NOT NULL,
  revoked_at timestamptz,
  source text NOT NULL DEFAULT 'manual',
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.platform_modules (
  category text,
  created_at timestamptz NOT NULL DEFAULT now(),
  description text,
  external_url text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT true,
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.portfolios (
  created_at timestamptz NOT NULL DEFAULT now(),
  demo_template_key text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  last_reviewed_at timestamptz,
  name text NOT NULL,
  objective text,
  organization_id uuid,
  organization_unit_id uuid,
  parent_portfolio_id uuid,
  portfolio_type text NOT NULL DEFAULT 'Custom Portfolio',
  review_cadence text,
  review_notes text,
  status text NOT NULL DEFAULT 'Draft',
  target_department text,
  target_quarter text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  visibility text NOT NULL DEFAULT 'workspace',
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.portfolio_items (
  added_at timestamptz NOT NULL DEFAULT now(),
  added_by uuid,
  blocked_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  decision text NOT NULL DEFAULT 'under_review',
  delivery_owner text,
  delivery_stage text NOT NULL DEFAULT 'unscheduled',
  depends_on uuid[] NOT NULL DEFAULT '{}',
  funding_state text NOT NULL DEFAULT 'unfunded',
  last_reviewed_at timestamptz,
  milestone text,
  next_action text,
  notes text,
  planned_end_date date,
  planned_start_date date,
  portfolio_id uuid NOT NULL,
  rank integer,
  review_notes text,
  reviewed_by uuid,
  target_period text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  PRIMARY KEY (portfolio_id, use_case_id)
);

CREATE TABLE IF NOT EXISTS public.portfolio_shares (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL DEFAULT auth.uid(),
  expires_at timestamptz,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  label text,
  portfolio_id uuid NOT NULL,
  revoked_at timestamptz,
  token uuid NOT NULL DEFAULT gen_random_uuid(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.product_events (
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_id uuid,
  entity_type text,
  event_name text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  occurred_at timestamptz NOT NULL DEFAULT now(),
  organization_id uuid,
  properties jsonb NOT NULL DEFAULT '{}'::jsonb,
  request_id text,
  user_id uuid,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.product_feedback (
  allow_contact boolean NOT NULL DEFAULT false,
  assigned_at timestamptz,
  assigned_by uuid,
  assigned_to uuid,
  category text NOT NULL,
  contact_email text,
  context_route text,
  created_at timestamptz NOT NULL DEFAULT now(),
  due_at timestamptz,
  entity_id uuid,
  entity_type text,
  evidence_url text,
  first_response_at timestamptz,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  message text NOT NULL,
  organization_id uuid,
  priority text NOT NULL DEFAULT 'p3',
  resolution_note text,
  resolved_at timestamptz,
  resolved_by uuid,
  severity text NOT NULL DEFAULT 'normal',
  status text NOT NULL DEFAULT 'new',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL DEFAULT auth.uid(),
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.profiles (
  avatar_url text,
  country TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  email TEXT,
  entitlement_expires_at timestamptz,
  entitlement_tier text NOT NULL DEFAULT 'lite',
  founding_member boolean NOT NULL DEFAULT false,
  full_name TEXT,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  industry TEXT,
  main_ai_interest TEXT,
  organization TEXT,
  organization_id uuid,
  plan_type text NOT NULL DEFAULT 'pro_free',
  profile_completed BOOLEAN NOT NULL DEFAULT false,
  role TEXT,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  user_id UUID NOT NULL UNIQUE,
  user_role text NOT NULL DEFAULT 'registered_pro_user',
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.request_status_alerts (
  actor_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  due_at timestamptz,
  feedback_id uuid NOT NULL,
  from_status text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  priority text,
  read_at timestamptz,
  to_status text NOT NULL,
  user_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.saved_use_cases (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  organization_id uuid,
  priority text NOT NULL DEFAULT 'Medium',
  saved_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  user_id uuid NOT NULL,
  workspace_id uuid,
  UNIQUE (user_id, use_case_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_lifecycle_stages (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_maturity_levels (
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  description TEXT,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  is_published BOOLEAN NOT NULL DEFAULT false,
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by UUID,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_meta (
  id INTEGER NOT NULL DEFAULT 1,
  published_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  published_by UUID,
  version INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_processes (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT true,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_risk_levels (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_sectors (
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  description TEXT,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  is_featured boolean NOT NULL DEFAULT false,
  is_published BOOLEAN NOT NULL DEFAULT false,
  name TEXT NOT NULL,
  organization_id uuid,
  reviewed_at timestamptz,
  reviewed_by uuid,
  slug TEXT NOT NULL UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'draft',
  submitted_at timestamptz,
  submitted_by uuid,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by UUID,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_strategic_themes (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_tags (
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  description TEXT,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  is_published BOOLEAN NOT NULL DEFAULT false,
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_by UUID,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.taxonomy_value_themes (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_published boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_audit_log (
  action text NOT NULL,
  actor_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  detail text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  metadata jsonb,
  use_case_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_downloads (
  asset_kind text,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  session_id text,
  source_page text,
  use_case_id uuid NOT NULL,
  user_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_feedback (
  comment TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  is_hidden BOOLEAN NOT NULL DEFAULT false,
  is_public BOOLEAN NOT NULL DEFAULT true,
  sentiment TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  use_case_slug TEXT NOT NULL,
  user_id UUID NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_patterns (
  access_tier text NOT NULL DEFAULT 'free',
  ai_type text,
  business_problem text,
  complexity_level text,
  controls jsonb DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  data_inputs jsonb DEFAULT '[]'::jsonb,
  domain text,
  expected_outputs jsonb DEFAULT '[]'::jsonb,
  function_area text,
  government_domain text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  industry text,
  maturity_level text,
  risks jsonb DEFAULT '[]'::jsonb,
  sample_kpis jsonb DEFAULT '[]'::jsonb,
  status text NOT NULL,
  summary text,
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  value_potential text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_ratings (
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  rating SMALLINT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  use_case_slug TEXT NOT NULL,
  user_id UUID NOT NULL,
  UNIQUE (use_case_slug, user_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_scores (
  created_at timestamptz NOT NULL DEFAULT now(),
  feasibility smallint NOT NULL DEFAULT 0,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  readiness smallint NOT NULL DEFAULT 0,
  risk smallint NOT NULL DEFAULT 0,
  strategic smallint NOT NULL DEFAULT 0,
  total smallint NOT NULL DEFAULT 0,
  ttv smallint NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  user_id uuid NOT NULL,
  value smallint NOT NULL DEFAULT 0,
  workspace_id uuid,
  UNIQUE (user_id, use_case_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_submissions (
  ai_solution text,
  business_problem text,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  industry text,
  organization_id uuid,
  review_notes text,
  reviewed_at timestamptz,
  reviewed_by uuid,
  sector text,
  sources text[] NOT NULL DEFAULT '{}',
  status public.submission_status NOT NULL DEFAULT 'draft',
  summary text,
  tags text[] NOT NULL DEFAULT '{}',
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_views (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  referrer text,
  session_id text,
  source_page text,
  use_case_id uuid NOT NULL,
  user_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_cases (
  ai_solution_concept text,
  assurance_review_required boolean NOT NULL DEFAULT false,
  business_problem text,
  business_value text,
  complexity text,
  content_status text NOT NULL DEFAULT 'draft',
  cost_range text,
  created_at timestamptz NOT NULL DEFAULT now(),
  cyber_review_required boolean NOT NULL DEFAULT false,
  cybersecurity_notes text,
  data_required text,
  deployment_model text,
  display_order integer NOT NULL DEFAULT 0,
  effort_score smallint,
  evidence_urls text[] NOT NULL DEFAULT '{}'::text[],
  governance_notes text,
  governance_required boolean NOT NULL DEFAULT false,
  hero_image_url text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  impact_score smallint,
  implementation_notes text,
  is_featured boolean NOT NULL DEFAULT false,
  kpis text[] DEFAULT '{}'::text[],
  maturity public.maturity_stage,
  maturity_level text,
  maturity_score smallint,
  organization text,
  organization_type text,
  outcomes text,
  privacy_notes text,
  privacy_review_required boolean NOT NULL DEFAULT false,
  problem text,
  provenance text NOT NULL DEFAULT 'unspecified',
  provenance_note text,
  published_at timestamptz,
  quality_checked_at timestamptz,
  quality_status text NOT NULL DEFAULT 'unverified',
  recommended_platforms text[] DEFAULT '{}'::text[],
  region text,
  risk_level text,
  risk_score smallint,
  roi_areas text[] DEFAULT '{}'::text[],
  security_classification text,
  show_on_landing boolean NOT NULL DEFAULT false,
  slug text NOT NULL UNIQUE,
  solution text,
  status public.use_case_status NOT NULL DEFAULT 'draft',
  submitted_by uuid,
  summary text NOT NULL,
  time_to_value text,
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  value_potential text,
  visibility public.use_case_visibility NOT NULL DEFAULT 'both',
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.collection_items (
  collection_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  position integer NOT NULL DEFAULT 0,
  use_case_id uuid NOT NULL,
  UNIQUE (collection_id, use_case_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.shortlists (
  added_at timestamptz NOT NULL DEFAULT now(),
  organization_id uuid,
  use_case_id uuid NOT NULL,
  user_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (user_id, use_case_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_business_functions (
  business_function_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, business_function_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_business_objectives (
  objective_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, objective_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_capabilities (
  capability_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, capability_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_countries (
  country_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, country_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_gov_functions (
  gov_function_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, gov_function_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_industries (
  industry_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, industry_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_links (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  kind text DEFAULT 'evidence',
  label text NOT NULL,
  url text NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_metrics (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  label text NOT NULL,
  sort_order int DEFAULT 0,
  unit text,
  use_case_id uuid NOT NULL,
  value text NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_processes (
  process_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, process_id)
);

CREATE TABLE IF NOT EXISTS public.use_case_strategic_themes (
  theme_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, theme_id)
);

CREATE TABLE IF NOT EXISTS public.user_roles (
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  role public.app_role NOT NULL,
  user_id uuid NOT NULL,
  UNIQUE (user_id, role),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workspaces (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  demo_scenario_key text,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_demo boolean NOT NULL DEFAULT false,
  is_demo_template boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_type text,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.collab_assignments (
  assigned_by uuid NOT NULL,
  assignment_role text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_id uuid NOT NULL,
  entity_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  UNIQUE (entity_type, entity_id, user_id, assignment_role),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.collab_comments (
  author_id uuid NOT NULL,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_id uuid NOT NULL,
  entity_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  resolved_at timestamptz,
  resolved_by uuid,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.collab_review_states (
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_id uuid NOT NULL,
  entity_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  status text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid NOT NULL,
  workspace_id uuid NOT NULL,
  UNIQUE (entity_type, entity_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.demo_sample_copies (
  created_at timestamptz NOT NULL DEFAULT now(),
  entity_counts jsonb NOT NULL DEFAULT '{}'::jsonb,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  scenario_key text NOT NULL,
  scenario_label text NOT NULL,
  template_version text NOT NULL DEFAULT 'v1',
  user_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.scorecards (
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  created_by uuid,
  definition jsonb NOT NULL DEFAULT '{}'::jsonb,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  is_default boolean NOT NULL DEFAULT false,
  name text NOT NULL,
  organization_id uuid,
  slug text NOT NULL,
  status text NOT NULL DEFAULT 'published',
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.suite_handoff_requests (
  completed_at timestamptz,
  consent jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  delivery_mode text NOT NULL,
  dispatched_at timestamptz,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  owner_user_id uuid,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  request_type text NOT NULL,
  requested_by uuid NOT NULL,
  sensitivity text NOT NULL,
  source_version jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL,
  status_note text,
  subject_refs jsonb NOT NULL DEFAULT '[]'::jsonb,
  summary text,
  target text NOT NULL,
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_boards (
  board_type text,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  description text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  status text NOT NULL DEFAULT 'active',
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshops (
  business_functions text[] NOT NULL DEFAULT '{}',
  client_name text,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  ends_on date,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  objective text,
  organization_id uuid,
  outcome_report_id uuid,
  portfolio_id uuid,
  stage text NOT NULL DEFAULT 'context',
  starts_on date,
  status text NOT NULL DEFAULT 'draft',
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_canvas_documents (
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  label TEXT NOT NULL,
  mime_type TEXT NOT NULL,
  note TEXT,
  section TEXT NOT NULL,
  size_bytes BIGINT NOT NULL DEFAULT 0,
  storage_path TEXT NOT NULL UNIQUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  uploaded_by UUID NOT NULL,
  workshop_id UUID NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_canvas_versions (
  answered INTEGER NOT NULL DEFAULT 0,
  completeness INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_by UUID,
  id UUID NOT NULL DEFAULT gen_random_uuid(),
  note TEXT,
  sections JSONB NOT NULL DEFAULT '{}'::jsonb,
  version INTEGER NOT NULL,
  workshop_id UUID NOT NULL,
  UNIQUE (workshop_id, version),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_invitations (
  accepted_at timestamptz,
  accepted_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  display_name text,
  email text,
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '30 days'),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  max_uses integer NOT NULL DEFAULT 1,
  revoked_at timestamptz,
  role text NOT NULL DEFAULT 'participant',
  token text NOT NULL UNIQUE,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_count integer NOT NULL DEFAULT 0,
  workshop_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_items (
  business_function text,
  converted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  detail text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  kind text NOT NULL DEFAULT 'pain_point',
  merged_into_id uuid,
  opportunity_id uuid,
  source_item_id uuid,
  status text NOT NULL DEFAULT 'submitted',
  submitted_by uuid,
  submitted_by_name text,
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid,
  workshop_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_outcomes (
  created_at timestamptz NOT NULL DEFAULT now(),
  generated_by uuid,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  summary jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workshop_id uuid NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_participants (
  created_at timestamptz NOT NULL DEFAULT now(),
  display_name text NOT NULL,
  email text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  role text NOT NULL DEFAULT 'participant',
  user_id uuid,
  workshop_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_public_value_canvas (
  completeness integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  sections jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_by uuid,
  workshop_id uuid NOT NULL UNIQUE,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workshop_votes (
  created_at timestamptz NOT NULL DEFAULT now(),
  criterion text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  item_id uuid NOT NULL,
  score integer NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  voter_id uuid NOT NULL,
  workshop_id uuid NOT NULL,
  UNIQUE (item_id, voter_id, criterion),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workspace_ai_engines (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  enabled boolean NOT NULL DEFAULT true,
  engine_slug text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  key_ciphertext text NOT NULL,
  key_hint text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  UNIQUE (workspace_id, engine_slug),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workspace_export_preferences (
  columns text[] NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now(),
  export_key text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid,
  workspace_id uuid NOT NULL,
  UNIQUE (workspace_id, export_key),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workspace_invitations (
  accepted_at timestamptz,
  accepted_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  email text,
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '14 days'),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  invited_by uuid NOT NULL,
  max_uses integer NOT NULL DEFAULT 1,
  message text,
  organization_id uuid,
  revoked_at timestamptz,
  role text NOT NULL,
  token text NOT NULL UNIQUE,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_count integer NOT NULL DEFAULT 0,
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.workspace_members (
  added_by uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  joined_at timestamptz NOT NULL DEFAULT now(),
  role text NOT NULL DEFAULT 'viewer',
  updated_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  UNIQUE (workspace_id, user_id),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.ai_use_case_org_units (
  created_at timestamptz NOT NULL DEFAULT now(),
  org_unit_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, org_unit_id)
);

CREATE TABLE IF NOT EXISTS public.ai_use_case_processes (
  created_at timestamptz NOT NULL DEFAULT now(),
  process_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, process_id)
);

CREATE TABLE IF NOT EXISTS public.ai_use_case_strategic_themes (
  created_at timestamptz NOT NULL DEFAULT now(),
  theme_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, theme_id)
);

CREATE TABLE IF NOT EXISTS public.ai_use_case_value_themes (
  created_at timestamptz NOT NULL DEFAULT now(),
  theme_id uuid NOT NULL,
  use_case_id uuid NOT NULL,
  PRIMARY KEY (use_case_id, theme_id)
);

CREATE TABLE IF NOT EXISTS public.ai_use_cases (
  ai_type text,
  beneficiaries text,
  board_id uuid NOT NULL,
  completed_at timestamp with time zone,
  contributors jsonb NOT NULL DEFAULT '[]'::jsonb,
  controls jsonb DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  current_state text,
  current_step text,
  data_sources jsonb DEFAULT '[]'::jsonb,
  demo_template_key text,
  expected_benefits jsonb DEFAULT '[]'::jsonb,
  future_state text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  kpis jsonb DEFAULT '[]'::jsonb,
  minimum_viable_prediction text,
  mvp_scope text,
  organization_id uuid,
  owner_user_id uuid,
  pattern_id uuid,
  position integer NOT NULL DEFAULT 0,
  priority_score numeric,
  problem_statement text,
  risk_level text,
  risks jsonb DEFAULT '[]'::jsonb,
  source_opportunity_id uuid,
  source_use_case_id uuid,
  stakeholders jsonb DEFAULT '[]'::jsonb,
  status text NOT NULL DEFAULT 'idea',
  title text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  version integer NOT NULL DEFAULT 1,
  visibility text NOT NULL DEFAULT 'workspace',
  wizard_state jsonb NOT NULL DEFAULT '{}'::jsonb,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.blueprints (
  budget_assumptions text,
  business_case text,
  created_at timestamptz NOT NULL DEFAULT now(),
  data_requirements text,
  executive_summary text,
  governance_controls text,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  implementation_roadmap text,
  model_approach text,
  organization_id uuid,
  risk_summary text,
  success_metrics text,
  technical_scope text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.data_readiness_assessments (
  bias_risk_score numeric,
  created_at timestamptz NOT NULL DEFAULT now(),
  data_accessibility_score numeric,
  data_availability_score numeric,
  data_quality_score numeric,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  missing_data_gaps jsonb DEFAULT '[]'::jsonb,
  mitigation_recommendations jsonb DEFAULT '[]'::jsonb,
  organization_id uuid,
  overall_data_readiness_score numeric,
  ownership_clarity_score numeric,
  privacy_exposure_score numeric,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.feasibility_scores (
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  desirability_score numeric,
  feasibility_score numeric,
  governability_score numeric,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  notes text,
  organization_id uuid,
  recommendation text,
  sustainability_score numeric,
  total_score numeric,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  viability_score numeric,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.integration_links (
  created_at timestamptz NOT NULL DEFAULT now(),
  external_reference_id uuid,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  integration_type text NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb,
  organization_id uuid,
  status text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.opportunities (
  ai_assisted boolean NOT NULL DEFAULT false,
  ai_suggested_at timestamp with time zone,
  ai_suggestions jsonb,
  baseline text,
  business_function text,
  converted_at timestamp with time zone,
  converted_use_case_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  demo_template_key text,
  desired_outcome text,
  evidence jsonb NOT NULL DEFAULT '[]'::jsonb,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  org_unit_id uuid,
  organization_id uuid,
  owner_name text,
  owner_user_id uuid,
  pain_point text,
  process text,
  process_id uuid,
  source public.opportunity_source NOT NULL DEFAULT 'scratch',
  source_reference text,
  source_use_case_id uuid,
  stakeholders jsonb NOT NULL DEFAULT '[]'::jsonb,
  status public.opportunity_status NOT NULL,
  strategic_objective text,
  strategic_theme_id uuid,
  title text NOT NULL,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  urgency public.opportunity_urgency NOT NULL DEFAULT 'unknown',
  workspace_id uuid NOT NULL,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.scorecard_results (
  completeness numeric,
  composite_score numeric,
  confidence text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  dimensions jsonb NOT NULL DEFAULT '[]'::jsonb,
  explanation jsonb NOT NULL DEFAULT '{}'::jsonb,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  organization_id uuid,
  recommendation text,
  responses jsonb NOT NULL DEFAULT '{}'::jsonb,
  risk_adjusted_score numeric,
  scorecard_id uuid NOT NULL,
  scorecard_slug text NOT NULL,
  scorecard_version integer NOT NULL,
  use_case_id uuid NOT NULL,
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_benefits (
  baseline_value numeric,
  benefit_owner text,
  category text NOT NULL DEFAULT 'cost_reduction',
  confidence text NOT NULL DEFAULT 'medium',
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  currency text,
  erp_last_verified_at timestamptz,
  erp_reference text,
  erp_system text,
  erp_verification_status text NOT NULL DEFAULT 'not_configured',
  evidence_links jsonb NOT NULL DEFAULT '[]'::jsonb,
  evidence_source text,
  expected_value numeric,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  kpi text,
  measurement_frequency text NOT NULL DEFAULT 'quarterly',
  name text NOT NULL,
  notes text,
  organization_id uuid,
  period text NOT NULL DEFAULT 'annual',
  state text NOT NULL DEFAULT 'proposed',
  target_value numeric,
  unit_type text NOT NULL DEFAULT 'currency',
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  verification_method text NOT NULL DEFAULT 'manual',
  workspace_id uuid,
  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_deliverable_versions (
  content jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  deliverable_id uuid NOT NULL,
  deliverable_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  origin text NOT NULL DEFAULT 'authored',
  status text NOT NULL DEFAULT 'draft',
  summary text,
  use_case_id uuid NOT NULL,
  version integer NOT NULL,
  UNIQUE (deliverable_id, version),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_deliverables (
  content jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by uuid,
  deliverable_type text NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  organization_id uuid,
  status text NOT NULL DEFAULT 'not_started',
  updated_at timestamptz NOT NULL DEFAULT now(),
  use_case_id uuid NOT NULL,
  workspace_id uuid,
  UNIQUE (use_case_id, deliverable_type),

  PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS public.use_case_versions (
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  created_by uuid NOT NULL,
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  note text,
  organization_id uuid,
  snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  use_case_id uuid NOT NULL,
  version integer NOT NULL,
  workspace_id uuid,
  UNIQUE (use_case_id, version),

  PRIMARY KEY (id)
);


-- ---------------------------------------------------------------------------
-- Phase 4: ALTER TABLE ADD CONSTRAINT (foreign keys)
-- Phase 4b follows after FKs (UNIQUE constraints)
-- ---------------------------------------------------------------------------
ALTER TABLE public.ai_engine_credentials ADD CONSTRAINT ai_engine_credentials_engine_slug_fkey FOREIGN KEY (engine_slug) REFERENCES public.ai_engines (slug);
ALTER TABLE public.lead_events ADD CONSTRAINT lead_events_lead_id_fkey FOREIGN KEY (lead_id) REFERENCES public.lead_captures (id);
ALTER TABLE public.organization_members ADD CONSTRAINT organization_members_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.organization_units ADD CONSTRAINT organization_units_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.organization_units ADD CONSTRAINT organization_units_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.organization_units (id);
ALTER TABLE public.pilot_applications ADD CONSTRAINT pilot_applications_invitation_id_fkey FOREIGN KEY (invitation_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_audit_events ADD CONSTRAINT pilot_audit_events_invitation_id_fkey FOREIGN KEY (invitation_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_checkpoint_responses ADD CONSTRAINT pilot_checkpoint_responses_pilot_id_fkey FOREIGN KEY (pilot_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_onboarding_profiles ADD CONSTRAINT pilot_onboarding_profiles_invitation_id_fkey FOREIGN KEY (invitation_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_reminder_dispatches ADD CONSTRAINT pilot_reminder_dispatches_invitation_id_fkey FOREIGN KEY (invitation_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_reminders ADD CONSTRAINT pilot_reminders_invitation_id_fkey FOREIGN KEY (invitation_id) REFERENCES public.pilot_invitations (id);
ALTER TABLE public.pilot_verdict_snapshots ADD CONSTRAINT pilot_verdict_snapshots_waiver_id_fkey FOREIGN KEY (waiver_id) REFERENCES public.pilot_rc_waivers (id);
ALTER TABLE public.entitlements ADD CONSTRAINT entitlements_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.entitlements ADD CONSTRAINT entitlements_plan_code_fkey FOREIGN KEY (plan_code) REFERENCES public.plans (code);
ALTER TABLE public.portfolios ADD CONSTRAINT portfolios_organization_unit_id_fkey FOREIGN KEY (organization_unit_id) REFERENCES public.organization_units (id);
ALTER TABLE public.portfolios ADD CONSTRAINT portfolios_parent_portfolio_id_fkey FOREIGN KEY (parent_portfolio_id) REFERENCES public.portfolios (id);
ALTER TABLE public.portfolio_items ADD CONSTRAINT portfolio_items_portfolio_id_fkey FOREIGN KEY (portfolio_id) REFERENCES public.portfolios (id);
ALTER TABLE public.portfolio_shares ADD CONSTRAINT portfolio_shares_portfolio_id_fkey FOREIGN KEY (portfolio_id) REFERENCES public.portfolios (id);
ALTER TABLE public.profiles ADD CONSTRAINT profiles_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.request_status_alerts ADD CONSTRAINT request_status_alerts_feedback_id_fkey FOREIGN KEY (feedback_id) REFERENCES public.product_feedback (id);
ALTER TABLE public.taxonomy_lifecycle_stages ADD CONSTRAINT taxonomy_lifecycle_stages_org_fk FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.taxonomy_processes ADD CONSTRAINT taxonomy_processes_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.taxonomy_risk_levels ADD CONSTRAINT taxonomy_risk_levels_org_fk FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.taxonomy_sectors ADD CONSTRAINT taxonomy_sectors_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.taxonomy_strategic_themes ADD CONSTRAINT taxonomy_strategic_themes_org_fk FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.taxonomy_value_themes ADD CONSTRAINT taxonomy_value_themes_org_fk FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.collection_items ADD CONSTRAINT collection_items_collection_id_fkey FOREIGN KEY (collection_id) REFERENCES public.collections (id);
ALTER TABLE public.collection_items ADD CONSTRAINT collection_items_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.shortlists ADD CONSTRAINT shortlists_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_business_functions ADD CONSTRAINT use_case_business_functions_business_function_id_fkey FOREIGN KEY (business_function_id) REFERENCES public.business_functions (id);
ALTER TABLE public.use_case_business_functions ADD CONSTRAINT use_case_business_functions_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_business_objectives ADD CONSTRAINT use_case_business_objectives_objective_id_fkey FOREIGN KEY (objective_id) REFERENCES public.business_objectives (id);
ALTER TABLE public.use_case_business_objectives ADD CONSTRAINT use_case_business_objectives_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_capabilities ADD CONSTRAINT use_case_capabilities_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES public.ai_capabilities (id);
ALTER TABLE public.use_case_capabilities ADD CONSTRAINT use_case_capabilities_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_countries ADD CONSTRAINT use_case_countries_country_id_fkey FOREIGN KEY (country_id) REFERENCES public.countries (id);
ALTER TABLE public.use_case_countries ADD CONSTRAINT use_case_countries_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_gov_functions ADD CONSTRAINT use_case_gov_functions_gov_function_id_fkey FOREIGN KEY (gov_function_id) REFERENCES public.gov_functions (id);
ALTER TABLE public.use_case_gov_functions ADD CONSTRAINT use_case_gov_functions_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_industries ADD CONSTRAINT use_case_industries_industry_id_fkey FOREIGN KEY (industry_id) REFERENCES public.industries (id);
ALTER TABLE public.use_case_industries ADD CONSTRAINT use_case_industries_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_links ADD CONSTRAINT use_case_links_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_metrics ADD CONSTRAINT use_case_metrics_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_processes ADD CONSTRAINT use_case_processes_process_id_fkey FOREIGN KEY (process_id) REFERENCES public.taxonomy_processes (id);
ALTER TABLE public.use_case_processes ADD CONSTRAINT use_case_processes_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.use_case_strategic_themes ADD CONSTRAINT use_case_strategic_themes_theme_id_fkey FOREIGN KEY (theme_id) REFERENCES public.taxonomy_strategic_themes (id);
ALTER TABLE public.use_case_strategic_themes ADD CONSTRAINT use_case_strategic_themes_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.workspaces ADD CONSTRAINT workspaces_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.collab_assignments ADD CONSTRAINT collab_assignments_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.collab_comments ADD CONSTRAINT collab_comments_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.collab_review_states ADD CONSTRAINT collab_review_states_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.demo_sample_copies ADD CONSTRAINT demo_sample_copies_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.scorecards ADD CONSTRAINT scorecards_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.scorecards ADD CONSTRAINT scorecards_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.suite_handoff_requests ADD CONSTRAINT suite_handoff_requests_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.use_case_boards ADD CONSTRAINT use_case_boards_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.workshops ADD CONSTRAINT workshops_outcome_report_id_fkey FOREIGN KEY (outcome_report_id) REFERENCES public.generated_reports (id);
ALTER TABLE public.workshops ADD CONSTRAINT workshops_portfolio_id_fkey FOREIGN KEY (portfolio_id) REFERENCES public.portfolios (id);
ALTER TABLE public.workshops ADD CONSTRAINT workshops_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.workshop_canvas_documents ADD CONSTRAINT workshop_canvas_documents_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_canvas_versions ADD CONSTRAINT workshop_canvas_versions_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_invitations ADD CONSTRAINT workshop_invitations_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_items ADD CONSTRAINT workshop_items_merged_into_id_fkey FOREIGN KEY (merged_into_id) REFERENCES public.workshop_items (id);
ALTER TABLE public.workshop_items ADD CONSTRAINT workshop_items_source_item_id_fkey FOREIGN KEY (source_item_id) REFERENCES public.workshop_items (id);
ALTER TABLE public.workshop_items ADD CONSTRAINT workshop_items_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_outcomes ADD CONSTRAINT workshop_outcomes_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_participants ADD CONSTRAINT workshop_participants_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_public_value_canvas ADD CONSTRAINT workshop_public_value_canvas_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workshop_votes ADD CONSTRAINT workshop_votes_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.workshop_items (id);
ALTER TABLE public.workshop_votes ADD CONSTRAINT workshop_votes_workshop_id_fkey FOREIGN KEY (workshop_id) REFERENCES public.workshops (id);
ALTER TABLE public.workspace_ai_engines ADD CONSTRAINT workspace_ai_engines_engine_slug_fkey FOREIGN KEY (engine_slug) REFERENCES public.ai_engines (slug);
ALTER TABLE public.workspace_ai_engines ADD CONSTRAINT workspace_ai_engines_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.workspace_export_preferences ADD CONSTRAINT workspace_export_preferences_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.workspace_invitations ADD CONSTRAINT workspace_invitations_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.workspace_members ADD CONSTRAINT workspace_members_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.ai_use_case_org_units ADD CONSTRAINT ai_use_case_org_units_org_unit_id_fkey FOREIGN KEY (org_unit_id) REFERENCES public.organization_units (id);
ALTER TABLE public.ai_use_case_org_units ADD CONSTRAINT ai_use_case_org_units_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.ai_use_case_processes ADD CONSTRAINT ai_use_case_processes_process_id_fkey FOREIGN KEY (process_id) REFERENCES public.taxonomy_processes (id);
ALTER TABLE public.ai_use_case_processes ADD CONSTRAINT ai_use_case_processes_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.ai_use_case_strategic_themes ADD CONSTRAINT ai_use_case_strategic_themes_theme_id_fkey FOREIGN KEY (theme_id) REFERENCES public.taxonomy_strategic_themes (id);
ALTER TABLE public.ai_use_case_strategic_themes ADD CONSTRAINT ai_use_case_strategic_themes_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.ai_use_case_value_themes ADD CONSTRAINT ai_use_case_value_themes_theme_id_fkey FOREIGN KEY (theme_id) REFERENCES public.taxonomy_value_themes (id);
ALTER TABLE public.ai_use_case_value_themes ADD CONSTRAINT ai_use_case_value_themes_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.ai_use_cases ADD CONSTRAINT ai_use_cases_board_id_fkey FOREIGN KEY (board_id) REFERENCES public.use_case_boards (id);
ALTER TABLE public.ai_use_cases ADD CONSTRAINT ai_use_cases_pattern_id_fkey FOREIGN KEY (pattern_id) REFERENCES public.use_case_patterns (id);
ALTER TABLE public.ai_use_cases ADD CONSTRAINT ai_use_cases_source_opportunity_id_fkey FOREIGN KEY (source_opportunity_id) REFERENCES public.opportunities (id);
ALTER TABLE public.ai_use_cases ADD CONSTRAINT ai_use_cases_source_use_case_id_fkey FOREIGN KEY (source_use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.blueprints ADD CONSTRAINT blueprints_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.data_readiness_assessments ADD CONSTRAINT data_readiness_assessments_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.feasibility_scores ADD CONSTRAINT feasibility_scores_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.integration_links ADD CONSTRAINT integration_links_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_converted_use_case_id_fkey FOREIGN KEY (converted_use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_org_unit_id_fkey FOREIGN KEY (org_unit_id) REFERENCES public.organization_units (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_process_id_fkey FOREIGN KEY (process_id) REFERENCES public.taxonomy_processes (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_source_use_case_id_fkey FOREIGN KEY (source_use_case_id) REFERENCES public.use_cases (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_strategic_theme_id_fkey FOREIGN KEY (strategic_theme_id) REFERENCES public.taxonomy_strategic_themes (id);
ALTER TABLE public.opportunities ADD CONSTRAINT opportunities_workspace_id_fkey FOREIGN KEY (workspace_id) REFERENCES public.workspaces (id);
ALTER TABLE public.scorecard_results ADD CONSTRAINT scorecard_results_scorecard_id_fkey FOREIGN KEY (scorecard_id) REFERENCES public.scorecards (id);
ALTER TABLE public.scorecard_results ADD CONSTRAINT scorecard_results_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.use_case_benefits ADD CONSTRAINT use_case_benefits_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.use_case_deliverable_versions ADD CONSTRAINT use_case_deliverable_versions_deliverable_id_fkey FOREIGN KEY (deliverable_id) REFERENCES public.use_case_deliverables (id);
ALTER TABLE public.use_case_deliverables ADD CONSTRAINT use_case_deliverables_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);
ALTER TABLE public.use_case_versions ADD CONSTRAINT use_case_versions_use_case_id_fkey FOREIGN KEY (use_case_id) REFERENCES public.ai_use_cases (id);

-- ---------------------------------------------------------------------------
-- Phase 4b: UNIQUE constraints (idempotent; mirrors add-missing-unique-constraints.sql)
-- ---------------------------------------------------------------------------

-- Column-level UNIQUE (19)

-- public.ai_capabilities.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.ai_capabilities'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'ai_capabilities_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.ai_capabilities
      ADD CONSTRAINT ai_capabilities_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.ai_engine_credentials.engine_slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.ai_engine_credentials'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'ai_engine_credentials_engine_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (engine_slug)'
      )
  ) THEN
    ALTER TABLE public.ai_engine_credentials
      ADD CONSTRAINT ai_engine_credentials_engine_slug_key UNIQUE (engine_slug);
  END IF;
END $$;

-- public.business_functions.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.business_functions'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'business_functions_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.business_functions
      ADD CONSTRAINT business_functions_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.business_objectives.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.business_objectives'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'business_objectives_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.business_objectives
      ADD CONSTRAINT business_objectives_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.countries.code
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.countries'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'countries_code_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (code)'
      )
  ) THEN
    ALTER TABLE public.countries
      ADD CONSTRAINT countries_code_key UNIQUE (code);
  END IF;
END $$;

-- public.gov_functions.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.gov_functions'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'gov_functions_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.gov_functions
      ADD CONSTRAINT gov_functions_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.industries.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.industries'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'industries_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.industries
      ADD CONSTRAINT industries_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.pilot_invitations.invite_token
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.pilot_invitations'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'pilot_invitations_invite_token_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (invite_token)'
      )
  ) THEN
    ALTER TABLE public.pilot_invitations
      ADD CONSTRAINT pilot_invitations_invite_token_key UNIQUE (invite_token);
  END IF;
END $$;

-- public.platform_modules.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.platform_modules'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'platform_modules_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.platform_modules
      ADD CONSTRAINT platform_modules_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.profiles.user_id
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.profiles'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'profiles_user_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id)'
      )
  ) THEN
    ALTER TABLE public.profiles
      ADD CONSTRAINT profiles_user_id_key UNIQUE (user_id);
  END IF;
END $$;

-- public.taxonomy_maturity_levels.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.taxonomy_maturity_levels'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'taxonomy_maturity_levels_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.taxonomy_maturity_levels
      ADD CONSTRAINT taxonomy_maturity_levels_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.taxonomy_sectors.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.taxonomy_sectors'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'taxonomy_sectors_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.taxonomy_sectors
      ADD CONSTRAINT taxonomy_sectors_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.taxonomy_tags.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.taxonomy_tags'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'taxonomy_tags_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.taxonomy_tags
      ADD CONSTRAINT taxonomy_tags_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.use_cases.slug
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_cases'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_cases_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (slug)'
      )
  ) THEN
    ALTER TABLE public.use_cases
      ADD CONSTRAINT use_cases_slug_key UNIQUE (slug);
  END IF;
END $$;

-- public.workshop_canvas_documents.storage_path
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_canvas_documents'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_canvas_documents_storage_path_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (storage_path)'
      )
  ) THEN
    ALTER TABLE public.workshop_canvas_documents
      ADD CONSTRAINT workshop_canvas_documents_storage_path_key UNIQUE (storage_path);
  END IF;
END $$;

-- public.workshop_invitations.token
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_invitations'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_invitations_token_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (token)'
      )
  ) THEN
    ALTER TABLE public.workshop_invitations
      ADD CONSTRAINT workshop_invitations_token_key UNIQUE (token);
  END IF;
END $$;

-- public.workshop_outcomes.workshop_id
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_outcomes'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_outcomes_workshop_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workshop_id)'
      )
  ) THEN
    ALTER TABLE public.workshop_outcomes
      ADD CONSTRAINT workshop_outcomes_workshop_id_key UNIQUE (workshop_id);
  END IF;
END $$;

-- public.workshop_public_value_canvas.workshop_id
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_public_value_canvas'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_public_value_canvas_workshop_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workshop_id)'
      )
  ) THEN
    ALTER TABLE public.workshop_public_value_canvas
      ADD CONSTRAINT workshop_public_value_canvas_workshop_id_key UNIQUE (workshop_id);
  END IF;
END $$;

-- public.workspace_invitations.token
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workspace_invitations'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workspace_invitations_token_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (token)'
      )
  ) THEN
    ALTER TABLE public.workspace_invitations
      ADD CONSTRAINT workspace_invitations_token_key UNIQUE (token);
  END IF;
END $$;

-- Composite UNIQUE (19)

-- public.collab_assignments(entity_type, entity_id, user_id, assignment_role)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.collab_assignments'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'collab_assignments_entity_user_role_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (entity_type, entity_id, user_id, assignment_role)'
      )
  ) THEN
    ALTER TABLE public.collab_assignments
      ADD CONSTRAINT collab_assignments_entity_user_role_key UNIQUE (entity_type, entity_id, user_id, assignment_role);
  END IF;
END $$;

-- public.collab_review_states(entity_type, entity_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.collab_review_states'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'collab_review_states_entity_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (entity_type, entity_id)'
      )
  ) THEN
    ALTER TABLE public.collab_review_states
      ADD CONSTRAINT collab_review_states_entity_key UNIQUE (entity_type, entity_id);
  END IF;
END $$;

-- public.collection_items(collection_id, use_case_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.collection_items'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'collection_items_collection_id_use_case_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (collection_id, use_case_id)'
      )
  ) THEN
    ALTER TABLE public.collection_items
      ADD CONSTRAINT collection_items_collection_id_use_case_id_key UNIQUE (collection_id, use_case_id);
  END IF;
END $$;

-- public.organization_members(organization_id, user_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.organization_members'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'organization_members_organization_id_user_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (organization_id, user_id)'
      )
  ) THEN
    ALTER TABLE public.organization_members
      ADD CONSTRAINT organization_members_organization_id_user_id_key UNIQUE (organization_id, user_id);
  END IF;
END $$;

-- public.organization_units(organization_id, slug)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.organization_units'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'organization_units_organization_id_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (organization_id, slug)'
      )
  ) THEN
    ALTER TABLE public.organization_units
      ADD CONSTRAINT organization_units_organization_id_slug_key UNIQUE (organization_id, slug);
  END IF;
END $$;

-- public.pilot_milestone_approvals(user_id, cohort, milestone_key)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.pilot_milestone_approvals'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'pilot_milestone_approvals_user_cohort_milestone_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id, cohort, milestone_key)'
      )
  ) THEN
    ALTER TABLE public.pilot_milestone_approvals
      ADD CONSTRAINT pilot_milestone_approvals_user_cohort_milestone_key UNIQUE (user_id, cohort, milestone_key);
  END IF;
END $$;

-- public.pilot_onboarding_profiles(user_id, cohort)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.pilot_onboarding_profiles'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'pilot_onboarding_profiles_user_id_cohort_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id, cohort)'
      )
  ) THEN
    ALTER TABLE public.pilot_onboarding_profiles
      ADD CONSTRAINT pilot_onboarding_profiles_user_id_cohort_key UNIQUE (user_id, cohort);
  END IF;
END $$;

-- public.saved_use_cases(user_id, use_case_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.saved_use_cases'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'saved_use_cases_user_id_use_case_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id, use_case_id)'
      )
  ) THEN
    ALTER TABLE public.saved_use_cases
      ADD CONSTRAINT saved_use_cases_user_id_use_case_id_key UNIQUE (user_id, use_case_id);
  END IF;
END $$;

-- public.use_case_deliverable_versions(deliverable_id, version)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_case_deliverable_versions'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_case_deliverable_versions_deliverable_id_version_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (deliverable_id, version)'
      )
  ) THEN
    ALTER TABLE public.use_case_deliverable_versions
      ADD CONSTRAINT use_case_deliverable_versions_deliverable_id_version_key UNIQUE (deliverable_id, version);
  END IF;
END $$;

-- public.use_case_deliverables(use_case_id, deliverable_type)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_case_deliverables'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_case_deliverables_use_case_id_deliverable_type_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (use_case_id, deliverable_type)'
      )
  ) THEN
    ALTER TABLE public.use_case_deliverables
      ADD CONSTRAINT use_case_deliverables_use_case_id_deliverable_type_key UNIQUE (use_case_id, deliverable_type);
  END IF;
END $$;

-- public.use_case_ratings(use_case_slug, user_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_case_ratings'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_case_ratings_use_case_slug_user_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (use_case_slug, user_id)'
      )
  ) THEN
    ALTER TABLE public.use_case_ratings
      ADD CONSTRAINT use_case_ratings_use_case_slug_user_id_key UNIQUE (use_case_slug, user_id);
  END IF;
END $$;

-- public.use_case_scores(user_id, use_case_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_case_scores'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_case_scores_user_id_use_case_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id, use_case_id)'
      )
  ) THEN
    ALTER TABLE public.use_case_scores
      ADD CONSTRAINT use_case_scores_user_id_use_case_id_key UNIQUE (user_id, use_case_id);
  END IF;
END $$;

-- public.use_case_versions(use_case_id, version)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.use_case_versions'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'use_case_versions_use_case_id_version_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (use_case_id, version)'
      )
  ) THEN
    ALTER TABLE public.use_case_versions
      ADD CONSTRAINT use_case_versions_use_case_id_version_key UNIQUE (use_case_id, version);
  END IF;
END $$;

-- public.user_roles(user_id, role)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.user_roles'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'user_roles_user_id_role_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (user_id, role)'
      )
  ) THEN
    ALTER TABLE public.user_roles
      ADD CONSTRAINT user_roles_user_id_role_key UNIQUE (user_id, role);
  END IF;
END $$;

-- public.workshop_canvas_versions(workshop_id, version)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_canvas_versions'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_canvas_versions_workshop_id_version_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workshop_id, version)'
      )
  ) THEN
    ALTER TABLE public.workshop_canvas_versions
      ADD CONSTRAINT workshop_canvas_versions_workshop_id_version_key UNIQUE (workshop_id, version);
  END IF;
END $$;

-- public.workshop_votes(item_id, voter_id, criterion)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workshop_votes'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workshop_votes_item_id_voter_id_criterion_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (item_id, voter_id, criterion)'
      )
  ) THEN
    ALTER TABLE public.workshop_votes
      ADD CONSTRAINT workshop_votes_item_id_voter_id_criterion_key UNIQUE (item_id, voter_id, criterion);
  END IF;
END $$;

-- public.workspace_ai_engines(workspace_id, engine_slug)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workspace_ai_engines'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workspace_ai_engines_workspace_id_engine_slug_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workspace_id, engine_slug)'
      )
  ) THEN
    ALTER TABLE public.workspace_ai_engines
      ADD CONSTRAINT workspace_ai_engines_workspace_id_engine_slug_key UNIQUE (workspace_id, engine_slug);
  END IF;
END $$;

-- public.workspace_export_preferences(workspace_id, export_key)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workspace_export_preferences'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workspace_export_preferences_workspace_id_export_key_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workspace_id, export_key)'
      )
  ) THEN
    ALTER TABLE public.workspace_export_preferences
      ADD CONSTRAINT workspace_export_preferences_workspace_id_export_key_key UNIQUE (workspace_id, export_key);
  END IF;
END $$;

-- public.workspace_members(workspace_id, user_id)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.workspace_members'::regclass
      AND c.contype = 'u'
      AND (
        c.conname = 'workspace_members_workspace_id_user_id_key'
        OR pg_get_constraintdef(c.oid) = 'UNIQUE (workspace_id, user_id)'
      )
  ) THEN
    ALTER TABLE public.workspace_members
      ADD CONSTRAINT workspace_members_workspace_id_user_id_key UNIQUE (workspace_id, user_id);
  END IF;
END $$;

-- Phase 5: CREATE INDEX
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS use_cases_status_idx ON public.use_cases(status);
CREATE INDEX IF NOT EXISTS use_cases_slug_idx ON public.use_cases(slug);
CREATE INDEX IF NOT EXISTS idx_ratings_slug ON public.use_case_ratings (use_case_slug);
CREATE INDEX IF NOT EXISTS idx_feedback_slug ON public.use_case_feedback (use_case_slug);
CREATE INDEX IF NOT EXISTS idx_saved_user ON public.saved_use_cases(user_id);
CREATE INDEX IF NOT EXISTS idx_scores_user ON public.use_case_scores(user_id);
CREATE INDEX IF NOT EXISTS idx_portfolios_user ON public.portfolios(user_id);
CREATE INDEX IF NOT EXISTS idx_views_uc ON public.use_case_views(use_case_id);
CREATE INDEX IF NOT EXISTS idx_downloads_uc ON public.use_case_downloads(use_case_id);
CREATE INDEX IF NOT EXISTS idx_integration_user ON public.integration_events(user_id);
CREATE INDEX IF NOT EXISTS idx_extlinks_uc ON public.external_module_links(use_case_id);
CREATE INDEX IF NOT EXISTS idx_use_case_audit_log_use_case ON public.use_case_audit_log(use_case_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_use_cases_visibility_status ON public.use_cases(status, visibility);
CREATE INDEX IF NOT EXISTS idx_workspaces_org ON public.workspaces(organization_id);
CREATE INDEX IF NOT EXISTS idx_boards_workspace ON public.use_case_boards(workspace_id);
CREATE INDEX IF NOT EXISTS idx_ai_use_cases_board ON public.ai_use_cases(board_id);
CREATE INDEX IF NOT EXISTS idx_feasibility_uc ON public.feasibility_scores(use_case_id);
CREATE INDEX IF NOT EXISTS idx_data_readiness_uc ON public.data_readiness_assessments(use_case_id);
CREATE INDEX IF NOT EXISTS idx_blueprints_uc ON public.blueprints(use_case_id);
CREATE INDEX IF NOT EXISTS idx_integration_links_uc ON public.integration_links(use_case_id);
CREATE INDEX IF NOT EXISTS idx_audit_entity ON public.audit_events(entity_type, entity_id);
CREATE UNIQUE INDEX IF NOT EXISTS ai_use_cases_board_source_unique
  ON public.ai_use_cases (board_id, source_use_case_id)
  WHERE source_use_case_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS collections_share_token_idx ON public.collections(share_token);
CREATE INDEX IF NOT EXISTS module_events_module_idx ON public.module_events(module_key);
CREATE INDEX IF NOT EXISTS module_events_user_idx ON public.module_events(user_id);
CREATE INDEX IF NOT EXISTS idx_org_members_user ON public.organization_members(user_id);
CREATE INDEX IF NOT EXISTS idx_org_members_org ON public.organization_members(organization_id);
CREATE INDEX IF NOT EXISTS idx_ws_members_user ON public.workspace_members(user_id);
CREATE INDEX IF NOT EXISTS idx_ws_members_ws ON public.workspace_members(workspace_id);
CREATE INDEX IF NOT EXISTS idx_org_units_org ON public.organization_units(organization_id);
CREATE INDEX IF NOT EXISTS idx_entitlements_org ON public.entitlements(organization_id);
CREATE INDEX IF NOT EXISTS idx_ai_use_cases_ws ON public.ai_use_cases(workspace_id);
CREATE INDEX IF NOT EXISTS idx_ai_use_cases_org ON public.ai_use_cases(organization_id);
CREATE INDEX IF NOT EXISTS idx_blueprints_ws ON public.blueprints(workspace_id);
CREATE INDEX IF NOT EXISTS idx_feasibility_scores_ws ON public.feasibility_scores(workspace_id);
CREATE INDEX IF NOT EXISTS idx_dra_ws ON public.data_readiness_assessments(workspace_id);
CREATE INDEX IF NOT EXISTS idx_integration_links_ws ON public.integration_links(workspace_id);
CREATE INDEX IF NOT EXISTS idx_deliverables_ws ON public.use_case_deliverables(workspace_id);
CREATE INDEX IF NOT EXISTS idx_submissions_ws ON public.use_case_submissions(workspace_id);
CREATE INDEX IF NOT EXISTS idx_uc_scores_ws ON public.use_case_scores(workspace_id);
CREATE INDEX IF NOT EXISTS idx_generated_reports_ws ON public.generated_reports(workspace_id);
CREATE INDEX IF NOT EXISTS idx_portfolios_ws ON public.portfolios(workspace_id);
CREATE INDEX IF NOT EXISTS idx_collections_ws ON public.collections(workspace_id);
CREATE INDEX IF NOT EXISTS idx_saved_use_cases_ws ON public.saved_use_cases(workspace_id);
CREATE INDEX IF NOT EXISTS idx_shortlists_ws ON public.shortlists(workspace_id);
CREATE INDEX IF NOT EXISTS idx_use_case_boards_org ON public.use_case_boards(organization_id);
CREATE INDEX IF NOT EXISTS ai_usage_events_user_created_idx
  ON public.ai_usage_events (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS ai_usage_events_workspace_created_idx
  ON public.ai_usage_events (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS audit_events_workspace_created_idx
  ON public.audit_events (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS audit_events_request_idx
  ON public.audit_events (request_id);
CREATE INDEX IF NOT EXISTS product_events_name_time_idx
  ON public.product_events (event_name, occurred_at DESC);
CREATE INDEX IF NOT EXISTS product_events_workspace_time_idx
  ON public.product_events (workspace_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS product_events_user_time_idx
  ON public.product_events (user_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS opportunities_workspace_status_idx
  ON public.opportunities (workspace_id, status, updated_at DESC);
CREATE INDEX IF NOT EXISTS opportunities_created_by_idx
  ON public.opportunities (created_by);
CREATE INDEX IF NOT EXISTS ai_use_cases_source_opportunity_idx
  ON public.ai_use_cases (source_opportunity_id);
CREATE INDEX IF NOT EXISTS use_case_versions_use_case_idx
  ON public.use_case_versions (use_case_id, version DESC);
CREATE UNIQUE INDEX IF NOT EXISTS scorecards_global_slug_version_key
  ON public.scorecards (slug, version) WHERE workspace_id IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS scorecards_workspace_slug_version_key
  ON public.scorecards (workspace_id, slug, version) WHERE workspace_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS scorecards_workspace_idx ON public.scorecards (workspace_id);
CREATE INDEX IF NOT EXISTS scorecard_results_use_case_idx
  ON public.scorecard_results (use_case_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_portfolios_org ON public.portfolios (organization_id);
CREATE INDEX IF NOT EXISTS idx_portfolios_parent ON public.portfolios (parent_portfolio_id);
CREATE INDEX IF NOT EXISTS idx_portfolios_org_unit ON public.portfolios (organization_unit_id);
CREATE INDEX IF NOT EXISTS idx_portfolio_items_use_case ON public.portfolio_items (use_case_id);
CREATE INDEX IF NOT EXISTS idx_portfolio_items_rank ON public.portfolio_items (portfolio_id, rank);
CREATE UNIQUE INDEX IF NOT EXISTS portfolio_shares_token_key ON public.portfolio_shares(token);
CREATE INDEX IF NOT EXISTS portfolio_shares_portfolio_idx ON public.portfolio_shares(portfolio_id);
CREATE INDEX IF NOT EXISTS portfolio_items_delivery_stage_idx
  ON public.portfolio_items (portfolio_id, delivery_stage);
CREATE INDEX IF NOT EXISTS idx_deliverable_versions_lookup
  ON public.use_case_deliverable_versions (use_case_id, deliverable_type, version DESC);
CREATE INDEX IF NOT EXISTS idx_use_case_benefits_use_case ON public.use_case_benefits(use_case_id);
CREATE INDEX IF NOT EXISTS idx_use_case_benefits_workspace ON public.use_case_benefits(workspace_id);
CREATE UNIQUE INDEX IF NOT EXISTS workshop_participants_user_uniq
  ON public.workshop_participants (workshop_id, user_id) WHERE user_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS workshop_participants_workshop_idx ON public.workshop_participants (workshop_id);
CREATE INDEX IF NOT EXISTS workshop_items_workshop_idx ON public.workshop_items (workshop_id, kind);
CREATE INDEX IF NOT EXISTS workshop_votes_workshop_idx ON public.workshop_votes (workshop_id);
CREATE INDEX IF NOT EXISTS workshop_invitations_workshop_idx
  ON public.workshop_invitations(workshop_id);
CREATE INDEX IF NOT EXISTS workspace_invitations_ws_idx ON public.workspace_invitations(workspace_id);
CREATE INDEX IF NOT EXISTS collab_comments_entity_idx
  ON public.collab_comments(entity_type, entity_id, created_at DESC);
CREATE INDEX IF NOT EXISTS collab_assignments_entity_idx
  ON public.collab_assignments(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_suite_handoffs_ws ON public.suite_handoff_requests (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_suite_handoffs_status ON public.suite_handoff_requests (status, target);
CREATE INDEX IF NOT EXISTS idx_suite_handoffs_requester ON public.suite_handoff_requests (requested_by);
CREATE INDEX IF NOT EXISTS idx_use_cases_quality_status ON public.use_cases (quality_status);
CREATE INDEX IF NOT EXISTS idx_use_cases_provenance ON public.use_cases (provenance);
CREATE INDEX IF NOT EXISTS idx_workspaces_demo ON public.workspaces (is_demo) WHERE is_demo;
CREATE INDEX IF NOT EXISTS demo_reset_log_created_idx ON public.demo_reset_log (created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS collections_slug_key ON public.collections (slug) WHERE slug IS NOT NULL;
CREATE INDEX IF NOT EXISTS cta_events_created_at_idx ON public.cta_events (created_at DESC);
CREATE INDEX IF NOT EXISTS cta_events_campaign_idx
  ON public.cta_events (utm_source, created_at DESC);
CREATE INDEX IF NOT EXISTS cta_events_cta_created_idx
  ON public.cta_events (cta, created_at DESC);
CREATE INDEX IF NOT EXISTS product_feedback_status_idx
  ON public.product_feedback (status, created_at DESC);
CREATE INDEX IF NOT EXISTS product_feedback_user_idx
  ON public.product_feedback (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_opportunities_updated_at
  ON public.opportunities USING btree (updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_use_case_boards_ws_created
  ON public.use_case_boards USING btree (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_saved_use_cases_user_saved_at
  ON public.saved_use_cases USING btree (user_id, saved_at DESC);
CREATE INDEX IF NOT EXISTS idx_portfolios_user_created
  ON public.portfolios USING btree (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_portfolios_ws_created
  ON public.portfolios USING btree (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS product_feedback_assigned_to_idx ON public.product_feedback (assigned_to);
CREATE INDEX IF NOT EXISTS product_feedback_due_at_idx ON public.product_feedback (due_at);
CREATE INDEX IF NOT EXISTS request_status_alerts_user_idx
  ON public.request_status_alerts (user_id, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS pilot_invitations_cohort_email_key
  ON public.pilot_invitations (cohort, lower(email));
CREATE INDEX IF NOT EXISTS pilot_invitations_user_idx ON public.pilot_invitations (user_id);
CREATE INDEX IF NOT EXISTS pilot_invitations_status_idx ON public.pilot_invitations (cohort, status);
CREATE INDEX IF NOT EXISTS pilot_checkpoints_user_idx
  ON public.pilot_checkpoint_responses (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_checkpoints_checkpoint_idx
  ON public.pilot_checkpoint_responses (checkpoint, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_audit_events_cohort_idx
  ON public.pilot_audit_events (cohort, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_audit_events_invitation_idx
  ON public.pilot_audit_events (invitation_id, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_reminders_user_idx
  ON public.pilot_reminders (user_id, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS pilot_reminders_unique_open_idx
  ON public.pilot_reminders (user_id, kind, coalesce(mission_step, checkpoint, ''))
  WHERE dismissed_at IS NULL;
CREATE INDEX IF NOT EXISTS data_export_requests_user_idx
  ON public.data_export_requests (user_id, requested_at DESC);
CREATE INDEX IF NOT EXISTS data_deletion_requests_user_idx
  ON public.data_deletion_requests (user_id, requested_at DESC);
CREATE INDEX IF NOT EXISTS consent_records_user_idx
  ON public.consent_records (user_id, decided_at DESC);
CREATE INDEX IF NOT EXISTS pilot_rc_waivers_cohort_idx ON public.pilot_rc_waivers (cohort, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS pilot_rc_waivers_active_idx
  ON public.pilot_rc_waivers (cohort, scope)
  WHERE revoked_at IS NULL;
CREATE INDEX IF NOT EXISTS pilot_verdict_snapshots_cohort_idx
  ON public.pilot_verdict_snapshots (cohort, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS pilot_reminder_dispatches_idem_idx
  ON public.pilot_reminder_dispatches (idempotency_key);
CREATE INDEX IF NOT EXISTS pilot_reminder_dispatches_cohort_idx
  ON public.pilot_reminder_dispatches (cohort, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_launch_check_runs_cohort_created_idx
ON public.pilot_launch_check_runs (cohort, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_canvas_documents_workshop ON public.workshop_canvas_documents (workshop_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_canvas_versions_workshop ON public.workshop_canvas_versions (workshop_id, version DESC);
CREATE UNIQUE INDEX IF NOT EXISTS lead_captures_reference_id_key
  ON public.lead_captures (reference_id);
CREATE INDEX IF NOT EXISTS lead_captures_email_lower_idx
  ON public.lead_captures (lower(email));
CREATE INDEX IF NOT EXISTS lead_captures_confirmation_retry_idx
  ON public.lead_captures (confirmation_next_retry_at)
  WHERE confirmation_status IN ('pending','failed');
CREATE INDEX IF NOT EXISTS lead_events_lead_idx ON public.lead_events (lead_id, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_onboarding_profiles_cohort_idx ON public.pilot_onboarding_profiles (cohort);
CREATE INDEX IF NOT EXISTS pilot_browser_suite_runs_cohort_created_idx
  ON public.pilot_browser_suite_runs (cohort, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS use_case_metrics_uc_label_sort_uidx
  ON public.use_case_metrics (use_case_id, label, sort_order);
CREATE UNIQUE INDEX IF NOT EXISTS pilot_applications_open_email_uidx
  ON public.pilot_applications (cohort, lower(email))
  WHERE status = 'requested';
CREATE INDEX IF NOT EXISTS pilot_applications_status_idx ON public.pilot_applications (status, created_at DESC);
CREATE INDEX IF NOT EXISTS pilot_milestone_approvals_status_idx
  ON public.pilot_milestone_approvals (status, submitted_at DESC);

-- ---------------------------------------------------------------------------
-- Phase 6: CREATE OR REPLACE FUNCTION
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_workspace_invitation(_token text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  uid uuid := auth.uid();
  inv public.workspace_invitations%ROWTYPE;
  ws public.workspaces%ROWTYPE;
  user_email text;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'You must be signed in to join a workspace.';
  END IF;

  SELECT * INTO inv FROM public.workspace_invitations WHERE token = _token;
  IF NOT FOUND THEN RAISE EXCEPTION 'This invitation link is not valid.'; END IF;
  IF inv.revoked_at IS NOT NULL THEN RAISE EXCEPTION 'This invitation has been revoked.'; END IF;
  IF inv.expires_at < now() THEN RAISE EXCEPTION 'This invitation has expired.'; END IF;
  IF inv.use_count >= inv.max_uses THEN RAISE EXCEPTION 'This invitation has already been used.'; END IF;

  SELECT * INTO ws FROM public.workspaces WHERE id = inv.workspace_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'That workspace is no longer available.'; END IF;

  SELECT email INTO user_email FROM public.profiles WHERE user_id = uid;
  IF inv.email IS NOT NULL
     AND (user_email IS NULL OR lower(inv.email) <> lower(user_email)) THEN
    RAISE EXCEPTION 'This invitation was issued to a different email address.';
  END IF;

  INSERT INTO public.workspace_members(workspace_id, user_id, role, added_by)
  VALUES (ws.id, uid, inv.role, inv.invited_by)
  ON CONFLICT (workspace_id, user_id) DO UPDATE SET role = EXCLUDED.role;

  UPDATE public.workspace_invitations
     SET use_count = use_count + 1,
         accepted_at = COALESCE(accepted_at, now()),
         accepted_by = COALESCE(accepted_by, uid)
   WHERE id = inv.id;

  INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type,
                                  organization_id, workspace_id, new_value)
  VALUES (uid, 'workspace', ws.id, 'membership.added', ws.organization_id, ws.id,
          jsonb_build_object('invitation_id', inv.id, 'role', inv.role, 'via', 'invitation'));

  RETURN ws.id;
END;
$$;

CREATE OR REPLACE FUNCTION public.audit_portfolio_items()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE uid uuid := auth.uid();
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
    VALUES (uid, 'portfolio_item', NEW.portfolio_id, 'portfolio_item.added',
            jsonb_build_object('use_case_id', NEW.use_case_id, 'decision', NEW.decision, 'rank', NEW.rank,
                               'delivery_stage', NEW.delivery_stage, 'delivery_owner', NEW.delivery_owner));
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value, new_value)
    VALUES (uid, 'portfolio_item', NEW.portfolio_id, 'portfolio_item.updated',
            jsonb_build_object('decision', OLD.decision, 'rank', OLD.rank, 'funding_state', OLD.funding_state,
                               'target_period', OLD.target_period, 'delivery_stage', OLD.delivery_stage,
                               'planned_start_date', OLD.planned_start_date, 'planned_end_date', OLD.planned_end_date,
                               'milestone', OLD.milestone, 'delivery_owner', OLD.delivery_owner,
                               'blocked_reason', OLD.blocked_reason, 'depends_on', to_jsonb(OLD.depends_on)),
            jsonb_build_object('use_case_id', NEW.use_case_id, 'decision', NEW.decision, 'rank', NEW.rank,
                               'funding_state', NEW.funding_state, 'target_period', NEW.target_period,
                               'delivery_stage', NEW.delivery_stage,
                               'planned_start_date', NEW.planned_start_date, 'planned_end_date', NEW.planned_end_date,
                               'milestone', NEW.milestone, 'delivery_owner', NEW.delivery_owner,
                               'blocked_reason', NEW.blocked_reason, 'depends_on', to_jsonb(NEW.depends_on)));
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value)
    VALUES (uid, 'portfolio_item', OLD.portfolio_id, 'portfolio_item.removed',
            jsonb_build_object('use_case_id', OLD.use_case_id, 'decision', OLD.decision,
                               'delivery_stage', OLD.delivery_stage));
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.audit_use_case_benefits()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE uid uuid := auth.uid();
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
    VALUES (uid, 'use_case_benefit', NEW.use_case_id, 'benefit.created',
            jsonb_build_object('benefit_id', NEW.id, 'name', NEW.name, 'category', NEW.category,
                               'unit_type', NEW.unit_type, 'currency', NEW.currency, 'period', NEW.period,
                               'baseline_value', NEW.baseline_value, 'target_value', NEW.target_value,
                               'expected_value', NEW.expected_value, 'confidence', NEW.confidence,
                               'state', NEW.state, 'benefit_owner', NEW.benefit_owner,
                               'measurement_frequency', NEW.measurement_frequency,
                               'evidence_source', NEW.evidence_source,
                               'evidence_links', NEW.evidence_links,
                               'erp_verification_status', NEW.erp_verification_status,
                               'erp_system', NEW.erp_system,
                               'erp_reference', NEW.erp_reference,
                               'erp_last_verified_at', NEW.erp_last_verified_at,
                               'verification_method', NEW.verification_method));
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value, new_value)
    VALUES (uid, 'use_case_benefit', NEW.use_case_id,
            CASE
              WHEN NEW.erp_verification_status IS DISTINCT FROM OLD.erp_verification_status
                THEN 'benefit.verification_changed'
              WHEN NEW.evidence_links IS DISTINCT FROM OLD.evidence_links
                THEN 'benefit.evidence_changed'
              ELSE 'benefit.updated'
            END,
            jsonb_build_object('benefit_id', OLD.id, 'name', OLD.name, 'category', OLD.category,
                               'unit_type', OLD.unit_type, 'currency', OLD.currency, 'period', OLD.period,
                               'baseline_value', OLD.baseline_value, 'target_value', OLD.target_value,
                               'expected_value', OLD.expected_value, 'confidence', OLD.confidence,
                               'state', OLD.state, 'benefit_owner', OLD.benefit_owner,
                               'measurement_frequency', OLD.measurement_frequency,
                               'evidence_source', OLD.evidence_source,
                               'evidence_links', OLD.evidence_links,
                               'erp_verification_status', OLD.erp_verification_status,
                               'erp_system', OLD.erp_system,
                               'erp_reference', OLD.erp_reference,
                               'erp_last_verified_at', OLD.erp_last_verified_at,
                               'verification_method', OLD.verification_method),
            jsonb_build_object('benefit_id', NEW.id, 'name', NEW.name, 'category', NEW.category,
                               'unit_type', NEW.unit_type, 'currency', NEW.currency, 'period', NEW.period,
                               'baseline_value', NEW.baseline_value, 'target_value', NEW.target_value,
                               'expected_value', NEW.expected_value, 'confidence', NEW.confidence,
                               'state', NEW.state, 'benefit_owner', NEW.benefit_owner,
                               'measurement_frequency', NEW.measurement_frequency,
                               'evidence_source', NEW.evidence_source,
                               'evidence_links', NEW.evidence_links,
                               'erp_verification_status', NEW.erp_verification_status,
                               'erp_system', NEW.erp_system,
                               'erp_reference', NEW.erp_reference,
                               'erp_last_verified_at', NEW.erp_last_verified_at,
                               'verification_method', NEW.verification_method));
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value)
    VALUES (uid, 'use_case_benefit', OLD.use_case_id, 'benefit.removed',
            jsonb_build_object('benefit_id', OLD.id, 'name', OLD.name, 'expected_value', OLD.expected_value,
                               'unit_type', OLD.unit_type, 'currency', OLD.currency, 'state', OLD.state));
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.audit_use_case_boards()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid uuid := auth.uid();
BEGIN
  IF TG_OP = 'INSERT' THEN
    RAISE NOTICE '[audit] use_case_boards INSERT board=% workspace=% user=%', NEW.id, NEW.workspace_id, uid;
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
    VALUES (uid, 'use_case_board', NEW.id, 'board.created',
            jsonb_build_object('title', NEW.title, 'workspace_id', NEW.workspace_id, 'board_type', NEW.board_type));
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    RAISE NOTICE '[audit] use_case_boards DELETE board=% workspace=% user=%', OLD.id, OLD.workspace_id, uid;
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value)
    VALUES (uid, 'use_case_board', OLD.id, 'board.deleted',
            jsonb_build_object('title', OLD.title, 'workspace_id', OLD.workspace_id));
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION public.audit_use_cases()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid uuid := auth.uid();
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
    VALUES (uid, 'use_case', NEW.id, 'use_case.created',
            jsonb_build_object('title', NEW.title, 'slug', NEW.slug, 'status', NEW.status));
    RETURN NEW;

  ELSIF TG_OP = 'UPDATE' THEN
    -- Status transitions we care about
    IF NEW.status IS DISTINCT FROM OLD.status THEN
      INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value, new_value)
      VALUES (
        uid, 'use_case', NEW.id,
        CASE
          WHEN NEW.status::text = 'published' THEN 'use_case.published'
          WHEN NEW.status::text = 'archived'  THEN 'use_case.archived'
          WHEN NEW.status::text = 'draft'     THEN 'use_case.unpublished'
          ELSE 'use_case.status_changed'
        END,
        jsonb_build_object('status', OLD.status),
        jsonb_build_object('status', NEW.status, 'title', NEW.title, 'slug', NEW.slug)
      );
    END IF;
    RETURN NEW;

  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, previous_value)
    VALUES (uid, 'use_case', OLD.id, 'use_case.deleted',
            jsonb_build_object('title', OLD.title, 'slug', OLD.slug, 'status', OLD.status));
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION public.collab_entity_workspace(_entity_type text, _entity_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE ws uuid;
BEGIN
  IF _entity_type = 'opportunity' THEN
    SELECT workspace_id INTO ws FROM public.opportunities WHERE id = _entity_id;
  ELSIF _entity_type = 'use_case' THEN
    SELECT workspace_id INTO ws FROM public.ai_use_cases WHERE id = _entity_id;
  ELSIF _entity_type = 'portfolio' THEN
    SELECT workspace_id INTO ws FROM public.portfolios WHERE id = _entity_id;
  END IF;
  RETURN ws;
END;
$$;

CREATE OR REPLACE FUNCTION public.collection_is_accessible(_collection_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.collections c
    WHERE c.id = _collection_id
      AND (c.user_id = _user_id OR c.is_public = true)
  )
$$;

CREATE OR REPLACE FUNCTION public.collection_is_owned(_collection_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.collections c
    WHERE c.id = _collection_id AND c.user_id = _user_id
  )
$$;

CREATE OR REPLACE FUNCTION public.ensure_user_workspace(_user_id uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  uid uuid := _user_id;
  prof_org uuid;
  prof_name text;
  prof_email text;
  prof_company text;
  new_org uuid;
  ws uuid;
  created_org boolean := false;
  created_ws boolean := false;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Missing user id';
  END IF;

  SELECT organization_id, full_name, email, organization
    INTO prof_org, prof_name, prof_email, prof_company
  FROM public.profiles WHERE user_id = uid LIMIT 1;

  IF prof_org IS NULL THEN
    INSERT INTO public.organizations(name, plan)
    VALUES (COALESCE(NULLIF(prof_company,''), NULLIF(prof_name,''), prof_email, 'My Organization'), 'lite')
    RETURNING id INTO new_org;
    created_org := true;

    INSERT INTO public.profiles(user_id, email, organization_id)
    VALUES (uid, prof_email, new_org)
    ON CONFLICT (user_id) DO UPDATE SET organization_id = EXCLUDED.organization_id;

    prof_org := new_org;
  END IF;

  -- Deterministic: always the oldest workspace of the organization.
  SELECT id INTO ws
  FROM public.workspaces
  WHERE organization_id = prof_org
  ORDER BY created_at, id
  LIMIT 1;

  IF ws IS NULL THEN
    INSERT INTO public.workspaces(organization_id, name, created_by)
    VALUES (prof_org, 'Default Workspace', uid)
    RETURNING id INTO ws;
    created_ws := true;
  END IF;

  INSERT INTO public.organization_members(organization_id, user_id, role, status)
  VALUES (prof_org, uid, 'owner', 'active')
  ON CONFLICT (organization_id, user_id) DO NOTHING;

  -- Guarantee membership of the workspace we are about to hand back, so
  -- workspace-scoped INSERT policies (workshops, boards, ...) always pass.
  INSERT INTO public.workspace_members(workspace_id, user_id, role)
  VALUES (ws, uid, COALESCE(public.org_role(uid, prof_org), 'owner'))
  ON CONFLICT (workspace_id, user_id) DO NOTHING;

  INSERT INTO public.entitlements(organization_id, plan_code, source)
  SELECT prof_org, 'lite', 'auto_provision'
  WHERE NOT EXISTS (SELECT 1 FROM public.entitlements e WHERE e.organization_id = prof_org);

  IF created_org OR created_ws THEN
    INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
    VALUES (uid, 'workspace', ws, 'workspace.provisioned',
            jsonb_build_object('organization_id', prof_org, 'workspace_id', ws,
                               'created_org', created_org, 'created_workspace', created_ws));
  END IF;

  RETURN ws;
END;
$function$;

CREATE OR REPLACE FUNCTION public.ensure_user_workspace()
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
  SELECT public.ensure_user_workspace(auth.uid())
$function$;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (user_id, email)
  VALUES (NEW.id, NEW.email)
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role public.app_role)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles WHERE user_id = _user_id AND role = _role
  )
$$;

CREATE OR REPLACE FUNCTION public.get_use_case_integration_package(use_case_uuid uuid)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uc public.use_cases%ROWTYPE;
  is_admin boolean;
  is_authed boolean;
  industry_name text;
  function_name text;
  ai_type_name text;
  tag_names text[];
  allowed_vis public.use_case_visibility[];
  result jsonb;
BEGIN
  SELECT * INTO uc FROM public.use_cases WHERE id = use_case_uuid;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  is_authed := auth.uid() IS NOT NULL;
  is_admin := is_authed AND (
    public.has_role(auth.uid(), 'admin'::public.app_role)
    OR public.has_role(auth.uid(), 'moderator'::public.app_role)
    OR public.has_role(auth.uid(), 'super_admin'::public.app_role)
    OR public.has_role(auth.uid(), 'ai_hub_admin'::public.app_role)
    OR public.has_role(auth.uid(), 'usecasex_admin'::public.app_role)
    OR public.has_role(auth.uid(), 'content_manager'::public.app_role)
    OR public.has_role(auth.uid(), 'reviewer'::public.app_role)
  );

  IF NOT is_admin THEN
    IF uc.status <> 'published'::public.use_case_status THEN
      RETURN NULL;
    END IF;
    IF is_authed THEN
      allowed_vis := ARRAY['free_lite','pro','both']::public.use_case_visibility[];
    ELSE
      allowed_vis := ARRAY['free_lite','both']::public.use_case_visibility[];
    END IF;
    IF NOT (uc.visibility = ANY(allowed_vis)) THEN
      RETURN NULL;
    END IF;
  END IF;

  SELECT i.name INTO industry_name
  FROM public.use_case_industries uci
  JOIN public.industries i ON i.id = uci.industry_id
  WHERE uci.use_case_id = uc.id
  ORDER BY i.name
  LIMIT 1;

  SELECT bf.name INTO function_name
  FROM public.use_case_business_functions ucbf
  JOIN public.business_functions bf ON bf.id = ucbf.business_function_id
  WHERE ucbf.use_case_id = uc.id
  ORDER BY bf.name
  LIMIT 1;

  SELECT ac.name INTO ai_type_name
  FROM public.use_case_capabilities ucc
  JOIN public.ai_capabilities ac ON ac.id = ucc.capability_id
  WHERE ucc.use_case_id = uc.id
  ORDER BY ac.name
  LIMIT 1;

  SELECT COALESCE(array_agg(DISTINCT bo.name ORDER BY bo.name), '{}')
  INTO tag_names
  FROM public.use_case_business_objectives ucbo
  JOIN public.business_objectives bo ON bo.id = ucbo.objective_id
  WHERE ucbo.use_case_id = uc.id;

  result := jsonb_build_object(
    'use_case_id', uc.id,
    'title', uc.title,
    'slug', uc.slug,
    'short_description', uc.summary,
    'full_description', uc.business_problem,
    'industry_name', industry_name,
    'function_name', function_name,
    'ai_type_name', ai_type_name,
    'value_potential', uc.value_potential,
    'complexity_level', uc.complexity,
    'risk_level', uc.risk_level,
    'maturity_level', COALESCE(uc.maturity_level, uc.maturity::text),
    'time_to_value', uc.time_to_value,
    'business_problem', uc.business_problem,
    'ai_solution', uc.ai_solution_concept,
    'data_required', uc.data_required,
    'kpis', COALESCE(to_jsonb(uc.kpis), '[]'::jsonb),
    'roi_areas', COALESCE(to_jsonb(uc.roi_areas), '[]'::jsonb),
    'implementation_steps', COALESCE(to_jsonb(uc.outcomes), '[]'::jsonb),
    'governance_notes', uc.governance_notes,
    'cybersecurity_notes', uc.cybersecurity_notes,
    'privacy_notes', uc.privacy_notes,
    'recommended_platforms', COALESCE(to_jsonb(uc.recommended_platforms), '[]'::jsonb),
    'tags', COALESCE(to_jsonb(tag_names), '[]'::jsonb),
    'governance_required', COALESCE(uc.governance_required, false),
    'privacy_review_required', COALESCE(uc.privacy_review_required, false),
    'cyber_review_required', COALESCE(uc.cyber_review_required, false),
    'assurance_review_required', COALESCE(uc.assurance_review_required, false),
    'roi_calculation_ready', (
      COALESCE(array_length(uc.kpis, 1), 0) > 0
      OR COALESCE(array_length(uc.roi_areas, 1), 0) > 0
    ),
    'readiness_assessment_ready', (
      uc.maturity_level IS NOT NULL OR uc.maturity IS NOT NULL
    ),
    'workflow_design_ready', (uc.ai_solution_concept IS NOT NULL),
    'advisor_recommendation_ready', (uc.value_potential IS NOT NULL)
  );

  RETURN result;
END;
$$;

CREATE OR REPLACE FUNCTION public.is_admin_tier(_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    public.has_role(_user_id, 'admin'::public.app_role)
    OR public.has_role(_user_id, 'moderator'::public.app_role)
    OR public.has_role(_user_id, 'super_admin'::public.app_role)
    OR public.has_role(_user_id, 'ai_hub_admin'::public.app_role)
    OR public.has_role(_user_id, 'usecasex_admin'::public.app_role)
    OR public.has_role(_user_id, 'content_manager'::public.app_role)
    OR public.has_role(_user_id, 'reviewer'::public.app_role)
$$;

CREATE OR REPLACE FUNCTION public.has_pro_entitlement(_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.user_id = _user_id
      AND (
        p.entitlement_tier IN ('pro','enterprise')
        OR p.plan_type IN ('pro','enterprise')
      )
      AND (p.entitlement_expires_at IS NULL OR p.entitlement_expires_at > now())
  ) OR public.is_admin_tier(_user_id);
$$;

CREATE OR REPLACE FUNCTION public.is_demo_activity(_workspace_id uuid, _organization_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    COALESCE((SELECT w.is_demo FROM public.workspaces w WHERE w.id = _workspace_id), false)
    OR COALESCE((SELECT o.is_demo FROM public.organizations o WHERE o.id = _organization_id), false)
    OR COALESCE((
      SELECT lower(p.email) LIKE '%@demo.usecasex.app'
             OR COALESCE((SELECT o2.is_demo FROM public.organizations o2 WHERE o2.id = p.organization_id), false)
      FROM public.profiles p WHERE p.user_id = _user_id
    ), false)
$$;

CREATE OR REPLACE FUNCTION public.is_editor_tier(_user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT
    public.has_role(_user_id, 'admin'::public.app_role)
    OR public.has_role(_user_id, 'super_admin'::public.app_role)
    OR public.has_role(_user_id, 'ai_hub_admin'::public.app_role)
    OR public.has_role(_user_id, 'usecasex_admin'::public.app_role)
    OR public.has_role(_user_id, 'editor'::public.app_role)
    OR public.has_role(_user_id, 'moderator'::public.app_role)
    OR public.has_role(_user_id, 'content_manager'::public.app_role)
    OR public.has_role(_user_id, 'reviewer'::public.app_role)
    OR public.has_role(_user_id, 'contributor'::public.app_role)
$$;

CREATE OR REPLACE FUNCTION public.is_org_member(_user_id uuid, _org_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.organization_members m
    WHERE m.user_id = _user_id AND m.organization_id = _org_id AND m.status = 'active'
  )
$$;

CREATE OR REPLACE FUNCTION public.is_workspace_member(_user_id uuid, _workspace_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.workspace_members m
    WHERE m.user_id = _user_id AND m.workspace_id = _workspace_id
  )
$$;

CREATE OR REPLACE FUNCTION public.org_role(_user_id uuid, _org_id uuid)
RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT m.role FROM public.organization_members m
  WHERE m.user_id = _user_id AND m.organization_id = _org_id AND m.status = 'active'
  LIMIT 1
$$;

CREATE OR REPLACE FUNCTION public.portfolio_is_readable(_portfolio_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.portfolios p
    WHERE p.id = _portfolio_id
      AND (
        p.user_id = _user_id
        OR (p.visibility <> 'private' AND p.workspace_id IS NOT NULL
            AND public.is_workspace_member(_user_id, p.workspace_id))
        OR (p.visibility = 'organization' AND p.organization_id IS NOT NULL
            AND public.is_org_member(_user_id, p.organization_id))
      )
  )
$$;

CREATE OR REPLACE FUNCTION public.portfolio_is_writable(_portfolio_id uuid, _user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.portfolios p
    WHERE p.id = _portfolio_id
      AND (
        p.user_id = _user_id
        OR public.org_role(_user_id, p.organization_id) IN ('owner','admin')
      )
  )
$$;

CREATE OR REPLACE FUNCTION public.prevent_profile_org_self_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.organization_id IS DISTINCT FROM OLD.organization_id THEN
    -- Service role / SECURITY DEFINER membership flows have no auth.uid().
    IF auth.uid() IS NULL THEN
      RETURN NEW;
    END IF;
    -- Platform admins may reassign; a member may only be moved into an org
    -- they already hold an accepted membership row for.
    IF public.is_admin_tier(auth.uid()) THEN
      RETURN NEW;
    END IF;
    IF NEW.organization_id IS NOT NULL
       AND public.is_org_member(NEW.user_id, NEW.organization_id) THEN
      RETURN NEW;
    END IF;
    RAISE EXCEPTION 'organization_id cannot be changed on your own profile';
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.publish_use_case_submission(_submission_id uuid, _review_notes text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid uuid := auth.uid();
  sub public.use_case_submissions%ROWTYPE;
  base_slug text;
  final_slug text;
  attempt int := 1;
  new_id uuid;
  ind_id uuid;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'You must be signed in to publish a submission.';
  END IF;
  IF NOT public.is_admin_tier(uid) THEN
    RAISE EXCEPTION 'Only reviewers or administrators can publish submissions.';
  END IF;

  SELECT * INTO sub FROM public.use_case_submissions WHERE id = _submission_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Submission not found.';
  END IF;
  IF sub.status <> 'approved'::public.submission_status THEN
    RAISE EXCEPTION 'Only approved submissions can be published (current status: %).', sub.status;
  END IF;

  base_slug := NULLIF(regexp_replace(lower(trim(sub.title)), '[^a-z0-9]+', '-', 'g'), '');
  base_slug := trim(both '-' from COALESCE(base_slug, 'use-case'));
  IF base_slug = '' THEN base_slug := 'use-case'; END IF;
  base_slug := left(base_slug, 80);
  final_slug := base_slug;
  WHILE EXISTS (SELECT 1 FROM public.use_cases WHERE slug = final_slug) LOOP
    attempt := attempt + 1;
    final_slug := base_slug || '-' || attempt;
    IF attempt > 50 THEN
      final_slug := base_slug || '-' || replace(gen_random_uuid()::text, '-', '');
      EXIT;
    END IF;
  END LOOP;

  INSERT INTO public.use_cases (
    slug, title, summary, business_problem, ai_solution_concept, problem, solution,
    evidence_urls, submitted_by, status, content_status, visibility,
    provenance, provenance_note, quality_status, quality_checked_at, published_at
  ) VALUES (
    final_slug,
    sub.title,
    COALESCE(NULLIF(sub.summary, ''), sub.title),
    sub.business_problem,
    sub.ai_solution,
    sub.business_problem,
    sub.ai_solution,
    COALESCE(sub.sources, '{}'::text[]),
    sub.user_id,
    'published'::public.use_case_status,
    'published',
    'both'::public.use_case_visibility,
    'community_contribution',
    COALESCE(_review_notes, 'Community submission reviewed and published.'),
    'quality_passed',
    now(),
    now()
  )
  RETURNING id INTO new_id;

  IF sub.industry IS NOT NULL AND sub.industry <> '' THEN
    SELECT id INTO ind_id FROM public.industries
     WHERE lower(name) = lower(sub.industry)
        OR slug = regexp_replace(lower(trim(sub.industry)), '[^a-z0-9]+', '-', 'g')
     LIMIT 1;
    IF ind_id IS NOT NULL THEN
      INSERT INTO public.use_case_industries(use_case_id, industry_id)
      VALUES (new_id, ind_id) ON CONFLICT DO NOTHING;
    END IF;
  END IF;

  INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type, new_value)
  VALUES (uid, 'use_case', new_id, 'use_case.published_from_submission',
          jsonb_build_object('submission_id', sub.id, 'slug', final_slug, 'author', sub.user_id));

  RETURN jsonb_build_object('id', new_id, 'slug', final_slug);
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_sector_published()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.is_published := (NEW.status = 'published' OR NEW.status = 'featured');
  IF NEW.status IN ('published','featured') AND NEW.reviewed_at IS NULL THEN
    NEW.reviewed_at := now();
    NEW.reviewed_by := auth.uid();
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_tenancy_from_profile()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  org uuid;
BEGIN
  IF NEW.organization_id IS NULL THEN
    SELECT p.organization_id INTO org FROM public.profiles p WHERE p.user_id = NEW.user_id;
    NEW.organization_id := org;
  END IF;
  IF NEW.workspace_id IS NULL AND NEW.organization_id IS NOT NULL THEN
    SELECT w.id INTO NEW.workspace_id FROM public.workspaces w
    WHERE w.organization_id = NEW.organization_id ORDER BY w.created_at LIMIT 1;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER LANGUAGE plpgsql SET search_path = public AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$;

CREATE OR REPLACE FUNCTION public.user_org_id(_user_id uuid)
RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT organization_id FROM public.profiles WHERE user_id = _user_id LIMIT 1
$$;

CREATE OR REPLACE FUNCTION public.user_can_access_use_case(_user_id uuid, _use_case_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.ai_use_cases uc
    JOIN public.use_case_boards b ON b.id = uc.board_id
    JOIN public.workspaces w ON w.id = b.workspace_id
    WHERE uc.id = _use_case_id
      AND w.organization_id = public.user_org_id(_user_id)
  )
$$;

CREATE OR REPLACE FUNCTION public.user_in_workspace(_user_id uuid, _workspace_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.is_workspace_member(_user_id, _workspace_id)
     OR EXISTS (
       SELECT 1 FROM public.workspaces w
       WHERE w.id = _workspace_id
         AND w.organization_id = public.user_org_id(_user_id)
     )
$$;

CREATE OR REPLACE FUNCTION public.accept_workshop_invitation(_token text)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid uuid := auth.uid();
  inv public.workshop_invitations%ROWTYPE;
  ws public.workshops%ROWTYPE;
  user_email text;
  in_workspace boolean;
  invited_by_email boolean;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'You must be signed in to join a workshop.';
  END IF;

  SELECT * INTO inv FROM public.workshop_invitations WHERE token = _token;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'This invitation link is not valid.';
  END IF;
  IF inv.revoked_at IS NOT NULL THEN
    RAISE EXCEPTION 'This invitation has been revoked.';
  END IF;
  IF inv.expires_at < now() THEN
    RAISE EXCEPTION 'This invitation has expired.';
  END IF;
  IF inv.use_count >= inv.max_uses THEN
    RAISE EXCEPTION 'This invitation has already been used.';
  END IF;

  SELECT * INTO ws FROM public.workshops WHERE id = inv.workshop_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'This workshop is no longer available.';
  END IF;

  SELECT email INTO user_email FROM public.profiles WHERE user_id = uid;
  in_workspace := public.user_in_workspace(uid, ws.workspace_id);
  invited_by_email := inv.email IS NOT NULL
    AND user_email IS NOT NULL
    AND lower(inv.email) = lower(user_email);

  IF NOT in_workspace AND NOT invited_by_email THEN
    RAISE EXCEPTION 'This invitation is scoped to the host workspace. Ask the facilitator to invite your email address.';
  END IF;

  -- Email invitees get scoped access to this one workspace only.
  IF NOT in_workspace THEN
    INSERT INTO public.workspace_members(workspace_id, user_id, role)
    VALUES (ws.workspace_id, uid, 'viewer')
    ON CONFLICT (workspace_id, user_id) DO NOTHING;
  END IF;

  INSERT INTO public.workshop_participants(workshop_id, user_id, display_name, email, role)
  VALUES (inv.workshop_id, uid,
          COALESCE(NULLIF(inv.display_name,''), NULLIF(user_email,''), 'Participant'),
          COALESCE(inv.email, user_email),
          inv.role)
  ON CONFLICT DO NOTHING;

  UPDATE public.workshop_participants
     SET user_id = uid,
         role = inv.role
   WHERE workshop_id = inv.workshop_id
     AND user_id IS NULL
     AND inv.email IS NOT NULL
     AND lower(email) = lower(inv.email);

  UPDATE public.workshop_invitations
     SET use_count = use_count + 1,
         accepted_at = COALESCE(accepted_at, now()),
         accepted_by = COALESCE(accepted_by, uid)
   WHERE id = inv.id;

  INSERT INTO public.audit_events(actor_id, entity_type, entity_id, event_type,
                                  organization_id, workspace_id, new_value)
  VALUES (uid, 'workshop', inv.workshop_id, 'workshop.participant_joined',
          ws.organization_id, ws.workspace_id,
          jsonb_build_object('invitation_id', inv.id, 'role', inv.role,
                             'via', CASE WHEN invited_by_email THEN 'email' ELSE 'workspace_link' END));

  RETURN inv.workshop_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_use_case_provenance()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  IF NEW.provenance NOT IN ('unspecified','aigilityx_editorial','community_contribution','partner_contribution','external_sourced','workspace_authored') THEN
    RAISE EXCEPTION 'Unknown provenance label: %', NEW.provenance;
  END IF;
  IF NEW.quality_status NOT IN ('unverified','needs_review','quality_passed','rejected') THEN
    RAISE EXCEPTION 'Unknown quality status: %', NEW.quality_status;
  END IF;
  -- Published global content must always carry provenance and a passed quality check.
  IF NEW.status = 'published'::public.use_case_status THEN
    IF NEW.provenance = 'unspecified' THEN
      RAISE EXCEPTION 'Published use cases require a provenance label (slug=%)', NEW.slug;
    END IF;
    IF NEW.quality_status <> 'quality_passed' THEN
      RAISE EXCEPTION 'Published use cases must pass quality review (slug=%)', NEW.slug;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.workshop_is_facilitator(_workshop_id uuid, _user_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.workshops w
    WHERE w.id = _workshop_id
      AND (
        w.created_by = _user_id
        OR public.org_role(_user_id, w.organization_id) IN ('owner','admin')
        OR EXISTS (
          SELECT 1 FROM public.workshop_participants p
          WHERE p.workshop_id = w.id AND p.user_id = _user_id AND p.role = 'facilitator'
        )
      )
  )
$$;

CREATE OR REPLACE FUNCTION public.workshop_is_member(_workshop_id uuid, _user_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.workshop_is_facilitator(_workshop_id, _user_id)
    OR EXISTS (
      SELECT 1 FROM public.workshop_participants p
      WHERE p.workshop_id = _workshop_id AND p.user_id = _user_id
    )
$$;

CREATE OR REPLACE FUNCTION public.workspace_display_names(_workspace_id uuid, _user_ids uuid[])
RETURNS TABLE (user_id uuid, full_name text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT p.user_id,
         COALESCE(p.full_name, split_part(COALESCE(p.email, ''), '@', 1), 'Teammate') AS full_name
    FROM public.profiles p
   WHERE p.user_id = ANY(_user_ids)
     AND public.user_in_workspace(auth.uid(), _workspace_id);
$$;

CREATE OR REPLACE FUNCTION public.workspace_member_directory(_workspace_id uuid)
RETURNS TABLE (
  user_id uuid,
  full_name text,
  email text,
  role text,
  joined_at timestamptz
)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT m.user_id,
         COALESCE(p.full_name, split_part(COALESCE(p.email, ''), '@', 1), 'Teammate') AS full_name,
         p.email,
         m.role,
         m.joined_at
    FROM public.workspace_members m
    LEFT JOIN public.profiles p ON p.user_id = m.user_id
   WHERE m.workspace_id = _workspace_id
     AND public.user_in_workspace(auth.uid(), _workspace_id)
   ORDER BY m.joined_at NULLS LAST;
$$;

CREATE OR REPLACE FUNCTION public.workspace_org(_workspace_id uuid)
RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT w.organization_id FROM public.workspaces w WHERE w.id = _workspace_id
$$;

CREATE OR REPLACE FUNCTION public.sync_board_org()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.organization_id IS NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_handoff_tenancy()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_opportunity_org()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_tenancy_from_ai_use_case()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.workspace_id IS NULL THEN
    SELECT u.workspace_id, u.organization_id INTO NEW.workspace_id, NEW.organization_id
    FROM public.ai_use_cases u WHERE u.id = NEW.use_case_id;
  END IF;
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.sync_tenancy_from_board()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NEW.workspace_id IS NULL THEN
    SELECT b.workspace_id INTO NEW.workspace_id FROM public.use_case_boards b WHERE b.id = NEW.board_id;
  END IF;
  IF NEW.organization_id IS NULL AND NEW.workspace_id IS NOT NULL THEN
    NEW.organization_id := public.workspace_org(NEW.workspace_id);
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.workspace_role(_user_id uuid, _workspace_id uuid)
RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT m.role FROM public.workspace_members m
  WHERE m.user_id = _user_id AND m.workspace_id = _workspace_id
  LIMIT 1
$$;

CREATE OR REPLACE FUNCTION public.workspace_can_edit(_user_id uuid, _workspace_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.user_in_workspace(_user_id, _workspace_id)
     AND COALESCE(
           public.workspace_role(_user_id, _workspace_id),
           public.org_role(_user_id, public.workspace_org(_workspace_id)),
           ''
         ) IN ('owner','admin','manager','contributor','editor','member','facilitator','workshop_facilitator','org_owner','workspace_owner','workspace_admin')
$$;

CREATE OR REPLACE FUNCTION public.workspace_can_manage(_user_id uuid, _workspace_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.user_in_workspace(_user_id, _workspace_id)
     AND COALESCE(
           public.workspace_role(_user_id, _workspace_id),
           public.org_role(_user_id, public.workspace_org(_workspace_id)),
           ''
         ) IN ('owner','admin','manager','org_owner','workspace_owner','workspace_admin')
$$;

-- Phase 6b: CREATE VIEW
-- ---------------------------------------------------------------------------
DROP VIEW IF EXISTS public.activation_funnel_daily CASCADE;
CREATE OR REPLACE VIEW public.activation_funnel_daily
WITH (security_invoker = on) AS
  SELECT (e.occurred_at AT TIME ZONE 'UTC')::date AS day,
         e.workspace_id,
         e.organization_id,
         e.event_name,
         count(*) AS event_count,
         count(DISTINCT e.user_id) AS user_count
  FROM public.product_events e
  WHERE NOT public.is_demo_activity(e.workspace_id, e.organization_id, e.user_id)
  GROUP BY 1, 2, 3, 4;
DROP VIEW IF EXISTS public.ai_usage_events_reportable CASCADE;
CREATE OR REPLACE VIEW public.ai_usage_events_reportable
WITH (security_invoker = on) AS
  SELECT e.* FROM public.ai_usage_events e
  WHERE NOT public.is_demo_activity(e.workspace_id, e.organization_id, e.user_id);
DROP VIEW IF EXISTS public.cta_events_reportable CASCADE;
CREATE OR REPLACE VIEW public.cta_events_reportable
WITH (security_invoker = on) AS
  SELECT e.* FROM public.cta_events e
  WHERE NOT public.is_demo_activity(NULL::uuid, NULL::uuid, e.user_id);
DROP VIEW IF EXISTS public.module_events_reportable CASCADE;
CREATE OR REPLACE VIEW public.module_events_reportable
WITH (security_invoker = on) AS
  SELECT e.* FROM public.module_events e
  WHERE NOT public.is_demo_activity(NULL::uuid, NULL::uuid, e.user_id);
DROP VIEW IF EXISTS public.product_events_reportable CASCADE;
CREATE OR REPLACE VIEW public.product_events_reportable
WITH (security_invoker = on) AS
  SELECT e.* FROM public.product_events e
  WHERE NOT public.is_demo_activity(e.workspace_id, e.organization_id, e.user_id);
DROP VIEW IF EXISTS public.use_case_rating_aggregates CASCADE;
CREATE OR REPLACE VIEW public.use_case_rating_aggregates AS
SELECT
  use_case_slug,
  ROUND(AVG(rating)::numeric, 2) AS avg_rating,
  COUNT(*)::INTEGER AS rating_count
FROM public.use_case_ratings
GROUP BY use_case_slug;
DROP VIEW IF EXISTS public.v_activation_funnel_weekly CASCADE;
CREATE OR REPLACE VIEW public.v_activation_funnel_weekly
WITH (security_invoker = on) AS
WITH staged AS (
  SELECT date_trunc('week', p.occurred_at)::date AS week,
         p.user_id,
         CASE p.event_name
           WHEN 'user.registered' THEN 'signup'
           WHEN 'onboarding.completed' THEN 'onboarding'
           WHEN 'opportunity.captured' THEN 'opportunity'
           WHEN 'use_case.completed' THEN 'completed_case'
           WHEN 'use_case.scored' THEN 'score'
           WHEN 'shortlist.added' THEN 'shortlist'
           WHEN 'portfolio.created' THEN 'portfolio'
           WHEN 'report.exported' THEN 'report'
           WHEN 'workshop.started' THEN 'workshop_advisory'
           WHEN 'advisory.requested' THEN 'workshop_advisory'
           WHEN 'handoff.requested' THEN 'workshop_advisory'
           ELSE NULL
         END AS stage
  FROM public.product_events p
  WHERE NOT public.is_demo_activity(p.workspace_id, p.organization_id, p.user_id)
)
SELECT week,
       stage,
       CASE stage
         WHEN 'signup' THEN 1 WHEN 'onboarding' THEN 2 WHEN 'opportunity' THEN 3
         WHEN 'completed_case' THEN 4 WHEN 'score' THEN 5 WHEN 'shortlist' THEN 6
         WHEN 'portfolio' THEN 7 WHEN 'report' THEN 8 ELSE 9 END AS stage_order,
       count(DISTINCT user_id) AS users,
       count(*) AS events
FROM staged
WHERE stage IS NOT NULL
GROUP BY 1, 2, 3;
DROP VIEW IF EXISTS public.v_ai_usage_weekly CASCADE;
CREATE OR REPLACE VIEW public.v_ai_usage_weekly
WITH (security_invoker = on) AS
SELECT date_trunc('week', a.created_at)::date AS week,
       a.task,
       a.status,
       a.error_kind,
       count(*) AS calls,
       count(DISTINCT a.user_id) AS users,
       round(avg(a.duration_ms)) AS avg_duration_ms,
       sum(coalesce(a.total_tokens, 0)) AS total_tokens
FROM public.ai_usage_events a
WHERE NOT public.is_demo_activity(a.workspace_id, a.organization_id, a.user_id)
GROUP BY 1, 2, 3, 4;
DROP VIEW IF EXISTS public.v_enterprise_interest_weekly CASCADE;
CREATE OR REPLACE VIEW public.v_enterprise_interest_weekly
WITH (security_invoker = on) AS
SELECT date_trunc('week', l.created_at)::date AS week,
       coalesce(l.interest_area, 'unspecified') AS interest_area,
       coalesce(l.cta, 'unspecified') AS cta,
       count(*) AS leads
FROM public.lead_captures l
GROUP BY 1, 2, 3;
DROP VIEW IF EXISTS public.v_feedback_queue CASCADE;
CREATE OR REPLACE VIEW public.v_feedback_queue AS
SELECT id,
    created_at,
    updated_at,
    status,
    category,
    severity,
    context_route,
    entity_type,
    entity_id,
    message,
    evidence_url,
    allow_contact,
    user_id,
    workspace_id,
    organization_id,
    resolution_note,
    resolved_at,
    assigned_to,
    assigned_by,
    assigned_at,
    priority,
    due_at,
    first_response_at,
    NOT public.is_demo_activity(workspace_id, organization_id, user_id) AS is_real_activity
   FROM public.product_feedback f;
DROP VIEW IF EXISTS public.v_launch_visitors_weekly CASCADE;
CREATE OR REPLACE VIEW public.v_launch_visitors_weekly
WITH (security_invoker = on) AS
SELECT date_trunc('week', c.created_at)::date AS week,
       count(DISTINCT coalesce(c.session_id, c.id::text)) AS visitor_sessions,
       count(DISTINCT c.user_id) FILTER (WHERE c.user_id IS NOT NULL) AS signed_in_users,
       count(*) AS events
FROM public.cta_events c
WHERE NOT public.is_demo_activity(NULL, NULL, c.user_id)
GROUP BY 1;
DROP VIEW IF EXISTS public.v_search_insights_weekly CASCADE;
CREATE OR REPLACE VIEW public.v_search_insights_weekly
WITH (security_invoker = on) AS
SELECT date_trunc('week', c.created_at)::date AS week,
       lower(btrim(c.search_query)) AS search_query,
       count(*) AS searches,
       count(*) FILTER (WHERE coalesce(c.result_count, 0) = 0) AS zero_result_searches
FROM public.cta_events c
WHERE c.cta = 'search_used'
  AND c.search_query IS NOT NULL
  AND btrim(c.search_query) <> ''
  AND NOT public.is_demo_activity(NULL, NULL, c.user_id)
GROUP BY 1, 2;

-- ---------------------------------------------------------------------------
