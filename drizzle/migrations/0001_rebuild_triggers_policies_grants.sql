-- Phase 7: CREATE TRIGGER
-- ---------------------------------------------------------------------------
DROP TRIGGER IF EXISTS audit_portfolio_items_trg ON public.portfolio_items;
CREATE TRIGGER audit_portfolio_items_trg
  AFTER INSERT OR UPDATE OR DELETE ON public.portfolio_items
  FOR EACH ROW EXECUTE FUNCTION public.audit_portfolio_items();
DROP TRIGGER IF EXISTS audit_use_case_benefits_trg ON public.use_case_benefits;
CREATE TRIGGER audit_use_case_benefits_trg
AFTER INSERT OR UPDATE OR DELETE ON public.use_case_benefits
FOR EACH ROW EXECUTE FUNCTION public.audit_use_case_benefits();
DROP TRIGGER IF EXISTS collab_assignments_updated_at ON public.collab_assignments;
CREATE TRIGGER collab_assignments_updated_at
  BEFORE UPDATE ON public.collab_assignments
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS collab_comments_updated_at ON public.collab_comments;
CREATE TRIGGER collab_comments_updated_at
  BEFORE UPDATE ON public.collab_comments
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS collab_review_states_updated_at ON public.collab_review_states;
CREATE TRIGGER collab_review_states_updated_at
  BEFORE UPDATE ON public.collab_review_states
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
DROP TRIGGER IF EXISTS opportunities_set_updated_at ON public.opportunities;
CREATE TRIGGER opportunities_set_updated_at
  BEFORE UPDATE ON public.opportunities
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS opportunities_sync_org ON public.opportunities;
CREATE TRIGGER opportunities_sync_org
  BEFORE INSERT OR UPDATE ON public.opportunities
  FOR EACH ROW EXECUTE FUNCTION public.sync_opportunity_org();
DROP TRIGGER IF EXISTS pilot_invitations_updated_at ON public.pilot_invitations;
CREATE TRIGGER pilot_invitations_updated_at
  BEFORE UPDATE ON public.pilot_invitations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS pilot_milestone_approvals_updated_at ON public.pilot_milestone_approvals;
CREATE TRIGGER pilot_milestone_approvals_updated_at
  BEFORE UPDATE ON public.pilot_milestone_approvals
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS product_feedback_set_updated_at ON public.product_feedback;
CREATE TRIGGER product_feedback_set_updated_at
  BEFORE UPDATE ON public.product_feedback
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS profiles_guard_org_change ON public.profiles;
CREATE TRIGGER profiles_guard_org_change
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.prevent_profile_org_self_change();
DROP TRIGGER IF EXISTS set_portfolio_items_updated_at ON public.portfolio_items;
CREATE TRIGGER set_portfolio_items_updated_at
  BEFORE UPDATE ON public.portfolio_items
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS set_portfolios_updated_at ON public.portfolios;
CREATE TRIGGER set_portfolios_updated_at
  BEFORE UPDATE ON public.portfolios
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS sync_portfolio_tenancy ON public.portfolios;
CREATE TRIGGER sync_portfolio_tenancy
  BEFORE INSERT ON public.portfolios
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS sync_scorecard_results_tenancy ON public.scorecard_results;
CREATE TRIGGER sync_scorecard_results_tenancy
  BEFORE INSERT ON public.scorecard_results
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS sync_use_case_versions_tenancy ON public.use_case_versions;
CREATE TRIGGER sync_use_case_versions_tenancy
  BEFORE INSERT ON public.use_case_versions
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_ai_use_cases_tenancy ON public.ai_use_cases;
CREATE TRIGGER trg_ai_use_cases_tenancy BEFORE INSERT ON public.ai_use_cases
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_board();
DROP TRIGGER IF EXISTS trg_aiusecases_updated ON public.ai_use_cases;
CREATE TRIGGER trg_aiusecases_updated BEFORE UPDATE ON public.ai_use_cases
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_audit_use_case_boards_del ON public.use_case_boards;
CREATE TRIGGER trg_audit_use_case_boards_del
AFTER DELETE ON public.use_case_boards
FOR EACH ROW EXECUTE FUNCTION public.audit_use_case_boards();
DROP TRIGGER IF EXISTS trg_audit_use_case_boards_ins ON public.use_case_boards;
CREATE TRIGGER trg_audit_use_case_boards_ins
AFTER INSERT ON public.use_case_boards
FOR EACH ROW EXECUTE FUNCTION public.audit_use_case_boards();
DROP TRIGGER IF EXISTS trg_audit_use_cases_del ON public.use_cases;
CREATE TRIGGER trg_audit_use_cases_del
AFTER DELETE ON public.use_cases
FOR EACH ROW EXECUTE FUNCTION public.audit_use_cases();
DROP TRIGGER IF EXISTS trg_audit_use_cases_ins ON public.use_cases;
CREATE TRIGGER trg_audit_use_cases_ins
AFTER INSERT ON public.use_cases
FOR EACH ROW EXECUTE FUNCTION public.audit_use_cases();
DROP TRIGGER IF EXISTS trg_audit_use_cases_upd ON public.use_cases;
CREATE TRIGGER trg_audit_use_cases_upd
AFTER UPDATE ON public.use_cases
FOR EACH ROW EXECUTE FUNCTION public.audit_use_cases();
DROP TRIGGER IF EXISTS trg_blueprints_tenancy ON public.blueprints;
CREATE TRIGGER trg_blueprints_tenancy BEFORE INSERT ON public.blueprints
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_blueprints_updated ON public.blueprints;
CREATE TRIGGER trg_blueprints_updated BEFORE UPDATE ON public.blueprints
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_boards_tenancy ON public.use_case_boards;
CREATE TRIGGER trg_boards_tenancy BEFORE INSERT ON public.use_case_boards
  FOR EACH ROW EXECUTE FUNCTION public.sync_board_org();
DROP TRIGGER IF EXISTS trg_boards_updated ON public.use_case_boards;
CREATE TRIGGER trg_boards_updated BEFORE UPDATE ON public.use_case_boards
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_collections_tenancy ON public.collections;
CREATE TRIGGER trg_collections_tenancy BEFORE INSERT ON public.collections
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_collections_updated ON public.collections;
CREATE TRIGGER trg_collections_updated
  BEFORE UPDATE ON public.collections
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_data_readiness_updated ON public.data_readiness_assessments;
CREATE TRIGGER trg_data_readiness_updated BEFORE UPDATE ON public.data_readiness_assessments
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_deliverables_tenancy ON public.use_case_deliverables;
CREATE TRIGGER trg_deliverables_tenancy BEFORE INSERT ON public.use_case_deliverables
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_dra_tenancy ON public.data_readiness_assessments;
CREATE TRIGGER trg_dra_tenancy BEFORE INSERT ON public.data_readiness_assessments
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_entitlements_updated ON public.entitlements;
CREATE TRIGGER trg_entitlements_updated BEFORE UPDATE ON public.entitlements
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_feasibility_tenancy ON public.feasibility_scores;
CREATE TRIGGER trg_feasibility_tenancy BEFORE INSERT ON public.feasibility_scores
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_feasibility_updated ON public.feasibility_scores;
CREATE TRIGGER trg_feasibility_updated BEFORE UPDATE ON public.feasibility_scores
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_feedback_updated ON public.use_case_feedback;
CREATE TRIGGER trg_feedback_updated BEFORE UPDATE ON public.use_case_feedback FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_generated_reports_tenancy ON public.generated_reports;
CREATE TRIGGER trg_generated_reports_tenancy BEFORE INSERT ON public.generated_reports
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_integration_links_tenancy ON public.integration_links;
CREATE TRIGGER trg_integration_links_tenancy BEFORE INSERT ON public.integration_links
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_integration_links_updated ON public.integration_links;
CREATE TRIGGER trg_integration_links_updated BEFORE UPDATE ON public.integration_links
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_maturity_updated ON public.taxonomy_maturity_levels;
CREATE TRIGGER trg_maturity_updated BEFORE UPDATE ON public.taxonomy_maturity_levels FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_org_members_updated ON public.organization_members;
CREATE TRIGGER trg_org_members_updated BEFORE UPDATE ON public.organization_members
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_org_units_updated ON public.organization_units;
CREATE TRIGGER trg_org_units_updated BEFORE UPDATE ON public.organization_units
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_orgs_updated ON public.organizations;
CREATE TRIGGER trg_orgs_updated BEFORE UPDATE ON public.organizations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_patterns_updated ON public.use_case_patterns;
CREATE TRIGGER trg_patterns_updated BEFORE UPDATE ON public.use_case_patterns
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_plans_updated ON public.plans;
CREATE TRIGGER trg_plans_updated BEFORE UPDATE ON public.plans
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_platform_modules_updated ON public.platform_modules;
CREATE TRIGGER trg_platform_modules_updated BEFORE UPDATE ON public.platform_modules
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_portfolios_tenancy ON public.portfolios;
CREATE TRIGGER trg_portfolios_tenancy BEFORE INSERT ON public.portfolios
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_portfolios_updated ON public.portfolios;
CREATE TRIGGER trg_portfolios_updated BEFORE UPDATE ON public.portfolios
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_ratings_updated ON public.use_case_ratings;
CREATE TRIGGER trg_ratings_updated BEFORE UPDATE ON public.use_case_ratings FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_saved_use_cases_tenancy ON public.saved_use_cases;
CREATE TRIGGER trg_saved_use_cases_tenancy BEFORE INSERT ON public.saved_use_cases
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_scores_updated ON public.use_case_scores;
CREATE TRIGGER trg_scores_updated BEFORE UPDATE ON public.use_case_scores
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_sectors_updated ON public.taxonomy_sectors;
CREATE TRIGGER trg_sectors_updated BEFORE UPDATE ON public.taxonomy_sectors FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_shortlists_tenancy ON public.shortlists;
CREATE TRIGGER trg_shortlists_tenancy BEFORE INSERT ON public.shortlists
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_submissions_tenancy ON public.use_case_submissions;
CREATE TRIGGER trg_submissions_tenancy BEFORE INSERT ON public.use_case_submissions
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_submissions_updated ON public.use_case_submissions;
CREATE TRIGGER trg_submissions_updated
  BEFORE UPDATE ON public.use_case_submissions
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_suite_handoffs_tenancy ON public.suite_handoff_requests;
CREATE TRIGGER trg_suite_handoffs_tenancy
  BEFORE INSERT ON public.suite_handoff_requests
  FOR EACH ROW EXECUTE FUNCTION public.sync_handoff_tenancy();
DROP TRIGGER IF EXISTS trg_suite_handoffs_updated ON public.suite_handoff_requests;
CREATE TRIGGER trg_suite_handoffs_updated
  BEFORE UPDATE ON public.suite_handoff_requests
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_sync_sector_published ON public.taxonomy_sectors;
CREATE TRIGGER trg_sync_sector_published
BEFORE INSERT OR UPDATE ON public.taxonomy_sectors
FOR EACH ROW EXECUTE FUNCTION public.sync_sector_published();
DROP TRIGGER IF EXISTS trg_tags_updated ON public.taxonomy_tags;
CREATE TRIGGER trg_tags_updated BEFORE UPDATE ON public.taxonomy_tags FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_uc_scores_tenancy ON public.use_case_scores;
CREATE TRIGGER trg_uc_scores_tenancy BEFORE INSERT ON public.use_case_scores
  FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_profile();
DROP TRIGGER IF EXISTS trg_use_case_benefits_tenancy ON public.use_case_benefits;
CREATE TRIGGER trg_use_case_benefits_tenancy
BEFORE INSERT ON public.use_case_benefits
FOR EACH ROW EXECUTE FUNCTION public.sync_tenancy_from_ai_use_case();
DROP TRIGGER IF EXISTS trg_use_case_benefits_updated ON public.use_case_benefits;
CREATE TRIGGER trg_use_case_benefits_updated
BEFORE UPDATE ON public.use_case_benefits
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_use_cases_provenance ON public.use_cases;
CREATE TRIGGER trg_use_cases_provenance
BEFORE INSERT OR UPDATE ON public.use_cases
FOR EACH ROW EXECUTE FUNCTION public.validate_use_case_provenance();
DROP TRIGGER IF EXISTS trg_use_cases_updated ON public.use_cases;
CREATE TRIGGER trg_use_cases_updated BEFORE UPDATE ON public.use_cases
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workshop_invitations_updated ON public.workshop_invitations;
CREATE TRIGGER trg_workshop_invitations_updated
  BEFORE UPDATE ON public.workshop_invitations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workshop_items_updated ON public.workshop_items;
CREATE TRIGGER trg_workshop_items_updated BEFORE UPDATE ON public.workshop_items
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workshop_outcomes_updated ON public.workshop_outcomes;
CREATE TRIGGER trg_workshop_outcomes_updated BEFORE UPDATE ON public.workshop_outcomes
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workshop_votes_updated ON public.workshop_votes;
CREATE TRIGGER trg_workshop_votes_updated BEFORE UPDATE ON public.workshop_votes
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workshops_org ON public.workshops;
CREATE TRIGGER trg_workshops_org BEFORE INSERT ON public.workshops
  FOR EACH ROW EXECUTE FUNCTION public.sync_board_org();
DROP TRIGGER IF EXISTS trg_workshops_updated ON public.workshops;
CREATE TRIGGER trg_workshops_updated BEFORE UPDATE ON public.workshops
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workspace_export_preferences_updated ON public.workspace_export_preferences;
CREATE TRIGGER trg_workspace_export_preferences_updated
  BEFORE UPDATE ON public.workspace_export_preferences
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_workspaces_updated ON public.workspaces;
CREATE TRIGGER trg_workspaces_updated BEFORE UPDATE ON public.workspaces
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS trg_ws_members_updated ON public.workspace_members;
CREATE TRIGGER trg_ws_members_updated BEFORE UPDATE ON public.workspace_members
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_ai_engine_credentials_updated_at ON public.ai_engine_credentials;
CREATE TRIGGER update_ai_engine_credentials_updated_at BEFORE UPDATE ON public.ai_engine_credentials
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_ai_engines_updated_at ON public.ai_engines;
CREATE TRIGGER update_ai_engines_updated_at BEFORE UPDATE ON public.ai_engines
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_consent_records_updated_at ON public.consent_records;
CREATE TRIGGER update_consent_records_updated_at
  BEFORE UPDATE ON public.consent_records
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_data_deletion_requests_updated_at ON public.data_deletion_requests;
CREATE TRIGGER update_data_deletion_requests_updated_at
  BEFORE UPDATE ON public.data_deletion_requests
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_data_export_requests_updated_at ON public.data_export_requests;
CREATE TRIGGER update_data_export_requests_updated_at
  BEFORE UPDATE ON public.data_export_requests
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_demo_reset_log_updated_at ON public.demo_reset_log;
CREATE TRIGGER update_demo_reset_log_updated_at
  BEFORE UPDATE ON public.demo_reset_log
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_pilot_applications_updated_at ON public.pilot_applications;
CREATE TRIGGER update_pilot_applications_updated_at
  BEFORE UPDATE ON public.pilot_applications
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_pilot_launch_check_runs_updated_at ON public.pilot_launch_check_runs;
CREATE TRIGGER update_pilot_launch_check_runs_updated_at
BEFORE UPDATE ON public.pilot_launch_check_runs
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_pilot_onboarding_profiles_updated_at ON public.pilot_onboarding_profiles;
CREATE TRIGGER update_pilot_onboarding_profiles_updated_at
BEFORE UPDATE ON public.pilot_onboarding_profiles
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_pilot_rc_waivers_updated_at ON public.pilot_rc_waivers;
CREATE TRIGGER update_pilot_rc_waivers_updated_at
  BEFORE UPDATE ON public.pilot_rc_waivers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_pilot_reminder_dispatches_updated_at ON public.pilot_reminder_dispatches;
CREATE TRIGGER update_pilot_reminder_dispatches_updated_at
  BEFORE UPDATE ON public.pilot_reminder_dispatches
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_portfolio_shares_updated_at ON public.portfolio_shares;
CREATE TRIGGER update_portfolio_shares_updated_at
BEFORE UPDATE ON public.portfolio_shares
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_scorecards_updated_at ON public.scorecards;
CREATE TRIGGER update_scorecards_updated_at
  BEFORE UPDATE ON public.scorecards
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_use_case_deliverables_updated_at ON public.use_case_deliverables;
CREATE TRIGGER update_use_case_deliverables_updated_at
BEFORE UPDATE ON public.use_case_deliverables
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_workshop_canvas_documents_updated_at ON public.workshop_canvas_documents;
CREATE TRIGGER update_workshop_canvas_documents_updated_at
BEFORE UPDATE ON public.workshop_canvas_documents
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_workshop_public_value_canvas_updated_at ON public.workshop_public_value_canvas;
CREATE TRIGGER update_workshop_public_value_canvas_updated_at
BEFORE UPDATE ON public.workshop_public_value_canvas
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS update_workspace_ai_engines_updated_at ON public.workspace_ai_engines;
CREATE TRIGGER update_workspace_ai_engines_updated_at BEFORE UPDATE ON public.workspace_ai_engines
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
DROP TRIGGER IF EXISTS workspace_invitations_updated_at ON public.workspace_invitations;
CREATE TRIGGER workspace_invitations_updated_at
  BEFORE UPDATE ON public.workspace_invitations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ---------------------------------------------------------------------------
-- Phase 8: ALTER TABLE ENABLE ROW LEVEL SECURITY
-- ---------------------------------------------------------------------------
ALTER TABLE public.ai_capabilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_engine_credentials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_engines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_usage_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_use_cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blueprints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_functions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_objectives ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collab_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collab_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collab_review_states ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collection_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.consent_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.countries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cron_hook_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cta_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_deletion_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_export_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.data_readiness_assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.demo_reset_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.demo_sample_copies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.entitlements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.external_module_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feasibility_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.generated_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gov_functions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.industries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.integration_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.integration_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lead_captures ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lead_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.module_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.opportunities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organization_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_audit_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_browser_suite_runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_checkpoint_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_launch_check_runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_milestone_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_onboarding_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_rc_waivers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_reminder_dispatches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pilot_verdict_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.platform_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_shares ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.request_status_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_use_cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scorecard_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scorecards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shortlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suite_handoff_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_maturity_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_meta ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_sectors ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_benefits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_boards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_business_objectives ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_deliverable_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_deliverables ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_downloads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_patterns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_canvas_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_canvas_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_outcomes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_public_value_canvas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshop_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workshops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_ai_engines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_export_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspaces ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_use_case_org_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_use_case_processes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_use_case_strategic_themes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_use_case_value_themes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_lifecycle_stages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_processes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_risk_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_strategic_themes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.taxonomy_value_themes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_business_functions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_capabilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_countries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_gov_functions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_industries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_processes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.use_case_strategic_themes ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------------------------------------
-- Phase 9: CREATE POLICY
-- ---------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users view their own roles" ON public.user_roles;
DROP POLICY IF EXISTS "Admins manage roles" ON public.user_roles;
DROP POLICY IF EXISTS "Industries public read" ON public.industries;
DROP POLICY IF EXISTS "Admins manage industries" ON public.industries;
DROP POLICY IF EXISTS "Business fns public read" ON public.business_functions;
DROP POLICY IF EXISTS "Admins manage business fns" ON public.business_functions;
DROP POLICY IF EXISTS "Gov fns public read" ON public.gov_functions;
DROP POLICY IF EXISTS "Admins manage gov fns" ON public.gov_functions;
DROP POLICY IF EXISTS "Capabilities public read" ON public.ai_capabilities;
DROP POLICY IF EXISTS "Admins manage capabilities" ON public.ai_capabilities;
DROP POLICY IF EXISTS "Countries public read" ON public.countries;
DROP POLICY IF EXISTS "Anyone reads published" ON public.use_cases;
DROP POLICY IF EXISTS "Authors read own" ON public.use_cases;
DROP POLICY IF EXISTS "Moderators read all" ON public.use_cases;
DROP POLICY IF EXISTS "Auth users insert drafts" ON public.use_cases;
DROP POLICY IF EXISTS "Authors update own drafts" ON public.use_cases;
DROP POLICY IF EXISTS "Moderators update any" ON public.use_cases;
DROP POLICY IF EXISTS "Admins delete" ON public.use_cases;
DROP POLICY IF EXISTS "Public read metrics" ON public.use_case_metrics;
DROP POLICY IF EXISTS "Authors metrics" ON public.use_case_metrics;
DROP POLICY IF EXISTS "Mods metrics" ON public.use_case_metrics;
DROP POLICY IF EXISTS "Public read links" ON public.use_case_links;
DROP POLICY IF EXISTS "Authors links" ON public.use_case_links;
DROP POLICY IF EXISTS "Mods links" ON public.use_case_links;
DROP POLICY IF EXISTS "Own shortlist" ON public.shortlists;
DROP POLICY IF EXISTS "Objectives public read" ON public.business_objectives;
DROP POLICY IF EXISTS "Admins manage objectives" ON public.business_objectives;
DROP POLICY IF EXISTS "Public read uc_objectives" ON public.use_case_business_objectives;
DROP POLICY IF EXISTS "Authors manage uc_objectives" ON public.use_case_business_objectives;
DROP POLICY IF EXISTS "Mods manage uc_objectives" ON public.use_case_business_objectives;
DROP POLICY IF EXISTS "Anyone can submit lead" ON public.lead_captures;
DROP POLICY IF EXISTS "Admins read leads" ON public.lead_captures;
DROP POLICY IF EXISTS "Admins update leads" ON public.lead_captures;
DROP POLICY IF EXISTS "Anyone log cta" ON public.cta_events;
DROP POLICY IF EXISTS "Admins read cta" ON public.cta_events;
DROP POLICY IF EXISTS "Users view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users insert own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Public read published sectors" ON public.taxonomy_sectors;
DROP POLICY IF EXISTS "Admins read all sectors" ON public.taxonomy_sectors;
DROP POLICY IF EXISTS "Admins manage sectors" ON public.taxonomy_sectors;
DROP POLICY IF EXISTS "Public read published tags" ON public.taxonomy_tags;
DROP POLICY IF EXISTS "Admins read all tags" ON public.taxonomy_tags;
DROP POLICY IF EXISTS "Admins manage tags" ON public.taxonomy_tags;
DROP POLICY IF EXISTS "Public read published maturity" ON public.taxonomy_maturity_levels;
DROP POLICY IF EXISTS "Admins read all maturity" ON public.taxonomy_maturity_levels;
DROP POLICY IF EXISTS "Admins manage maturity" ON public.taxonomy_maturity_levels;
DROP POLICY IF EXISTS "Public read taxonomy meta" ON public.taxonomy_meta;
DROP POLICY IF EXISTS "Admins update taxonomy meta" ON public.taxonomy_meta;
DROP POLICY IF EXISTS "Users manage own rating" ON public.use_case_ratings;
DROP POLICY IF EXISTS "Admins read ratings" ON public.use_case_ratings;
DROP POLICY IF EXISTS "Users manage own feedback" ON public.use_case_feedback;
DROP POLICY IF EXISTS "Admins manage all feedback" ON public.use_case_feedback;
DROP POLICY IF EXISTS "Public read platform modules" ON public.platform_modules;
DROP POLICY IF EXISTS "Admins manage platform modules" ON public.platform_modules;
DROP POLICY IF EXISTS "Own saved use cases" ON public.saved_use_cases;
DROP POLICY IF EXISTS "Own scores" ON public.use_case_scores;
DROP POLICY IF EXISTS "Own portfolios" ON public.portfolios;
DROP POLICY IF EXISTS "Own portfolio items" ON public.portfolio_items;
DROP POLICY IF EXISTS "Own reports" ON public.generated_reports;
DROP POLICY IF EXISTS "Anyone log view" ON public.use_case_views;
DROP POLICY IF EXISTS "Admins read views" ON public.use_case_views;
DROP POLICY IF EXISTS "Anyone log download" ON public.use_case_downloads;
DROP POLICY IF EXISTS "Admins read downloads" ON public.use_case_downloads;
DROP POLICY IF EXISTS "Anyone log integration event" ON public.integration_events;
DROP POLICY IF EXISTS "Users read own integration events" ON public.integration_events;
DROP POLICY IF EXISTS "Public read external module links" ON public.external_module_links;
DROP POLICY IF EXISTS "Admins manage external module links" ON public.external_module_links;
DROP POLICY IF EXISTS "Admins read audit log" ON public.use_case_audit_log;
DROP POLICY IF EXISTS "Admins insert audit log" ON public.use_case_audit_log;
DROP POLICY IF EXISTS "Public reads published free_lite" ON public.use_cases;
DROP POLICY IF EXISTS "Authenticated reads pro" ON public.use_cases;
DROP POLICY IF EXISTS "Admin-tier reads all use cases" ON public.use_cases;
DROP POLICY IF EXISTS "Admin-tier inserts use cases" ON public.use_cases;
DROP POLICY IF EXISTS "Admin-tier updates use cases" ON public.use_cases;
DROP POLICY IF EXISTS "Admin-tier deletes use cases" ON public.use_cases;
DROP POLICY IF EXISTS "Members read own org" ON public.organizations;
DROP POLICY IF EXISTS "Admin tier manages orgs" ON public.organizations;
DROP POLICY IF EXISTS "Org members read workspaces" ON public.workspaces;
DROP POLICY IF EXISTS "Org members create workspaces" ON public.workspaces;
DROP POLICY IF EXISTS "Org members update workspaces" ON public.workspaces;
DROP POLICY IF EXISTS "Org members delete workspaces" ON public.workspaces;
DROP POLICY IF EXISTS "Public read published patterns" ON public.use_case_patterns;
DROP POLICY IF EXISTS "Admin tier reads all patterns" ON public.use_case_patterns;
DROP POLICY IF EXISTS "Admin tier manages patterns" ON public.use_case_patterns;
DROP POLICY IF EXISTS "Workspace members read boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Workspace members write boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Workspace members update boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Workspace members delete boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Members read board use cases" ON public.ai_use_cases;
DROP POLICY IF EXISTS "Members create board use cases" ON public.ai_use_cases;
DROP POLICY IF EXISTS "Members update board use cases" ON public.ai_use_cases;
DROP POLICY IF EXISTS "Members delete board use cases" ON public.ai_use_cases;
DROP POLICY IF EXISTS "Members access feasibility" ON public.feasibility_scores;
DROP POLICY IF EXISTS "Members access data readiness" ON public.data_readiness_assessments;
DROP POLICY IF EXISTS "Members access blueprints" ON public.blueprints;
DROP POLICY IF EXISTS "Members access integration links" ON public.integration_links;
DROP POLICY IF EXISTS "Authed users log audit" ON public.audit_events;
DROP POLICY IF EXISTS "Admin tier reads audit" ON public.audit_events;
DROP POLICY IF EXISTS "Editors or creators update boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Editors or creators delete boards" ON public.use_case_boards;
DROP POLICY IF EXISTS "Users view own submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "Users create own submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "Users edit own draft submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "Admins update submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "Users delete own draft submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "Owners manage collections" ON public.collections;
DROP POLICY IF EXISTS "Public collections readable by authenticated" ON public.collections;
DROP POLICY IF EXISTS "Public collections readable by anon" ON public.collections;
DROP POLICY IF EXISTS "Read items of accessible collections" ON public.collection_items;
DROP POLICY IF EXISTS "Read items of public collections anon" ON public.collection_items;
DROP POLICY IF EXISTS "Owners insert items" ON public.collection_items;
DROP POLICY IF EXISTS "Owners update items" ON public.collection_items;
DROP POLICY IF EXISTS "Owners delete items" ON public.collection_items;
DROP POLICY IF EXISTS "Anyone can record module events" ON public.module_events;
DROP POLICY IF EXISTS "Users read own module events" ON public.module_events;
DROP POLICY IF EXISTS "Members access deliverables" ON public.use_case_deliverables;
DROP POLICY IF EXISTS "Org members read org sectors" ON public.taxonomy_sectors;
DROP POLICY IF EXISTS "Editors submit org sectors" ON public.taxonomy_sectors;
DROP POLICY IF EXISTS "Users can view their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own avatar" ON storage.objects;
DROP POLICY IF EXISTS "Entitled reads pro" ON public.use_cases;
DROP POLICY IF EXISTS "Log own download" ON public.use_case_downloads;
DROP POLICY IF EXISTS "Log own integration event" ON public.integration_events;
DROP POLICY IF EXISTS "Log own view" ON public.use_case_views;
DROP POLICY IF EXISTS "Users read own downloads" ON public.use_case_downloads;
DROP POLICY IF EXISTS "Users read own views" ON public.use_case_views;
DROP POLICY IF EXISTS "Members read their org membership rows" ON public.organization_members;
DROP POLICY IF EXISTS "Org owners and admins add members" ON public.organization_members;
DROP POLICY IF EXISTS "Org owners and admins update members" ON public.organization_members;
DROP POLICY IF EXISTS "Org admins remove members or member leaves" ON public.organization_members;
DROP POLICY IF EXISTS "Members read workspace membership rows" ON public.workspace_members;
DROP POLICY IF EXISTS "Org admins add workspace members" ON public.workspace_members;
DROP POLICY IF EXISTS "Org admins update workspace members" ON public.workspace_members;
DROP POLICY IF EXISTS "Org admins remove workspace members or member leaves" ON public.workspace_members;
DROP POLICY IF EXISTS "Org members read units" ON public.organization_units;
DROP POLICY IF EXISTS "Org admins insert units" ON public.organization_units;
DROP POLICY IF EXISTS "Org admins update units" ON public.organization_units;
DROP POLICY IF EXISTS "Org admins delete units" ON public.organization_units;
DROP POLICY IF EXISTS "Plans are publicly readable" ON public.plans;
DROP POLICY IF EXISTS "Platform admins insert plans" ON public.plans;
DROP POLICY IF EXISTS "Platform admins update plans" ON public.plans;
DROP POLICY IF EXISTS "Platform admins delete plans" ON public.plans;
DROP POLICY IF EXISTS "Org members read entitlements" ON public.entitlements;
DROP POLICY IF EXISTS "Workspace members read collections" ON public.collections;
DROP POLICY IF EXISTS "Owners insert collections" ON public.collections;
DROP POLICY IF EXISTS "Owners update collections" ON public.collections;
DROP POLICY IF EXISTS "Owners or org admins delete collections" ON public.collections;
DROP POLICY IF EXISTS "Workspace members read portfolios" ON public.portfolios;
DROP POLICY IF EXISTS "Owners insert portfolios" ON public.portfolios;
DROP POLICY IF EXISTS "Owners update portfolios" ON public.portfolios;
DROP POLICY IF EXISTS "Owners or org admins delete portfolios" ON public.portfolios;
DROP POLICY IF EXISTS "Workspace members read reports" ON public.generated_reports;
DROP POLICY IF EXISTS "Owners insert reports" ON public.generated_reports;
DROP POLICY IF EXISTS "Owners update reports" ON public.generated_reports;
DROP POLICY IF EXISTS "Owners or org admins delete reports" ON public.generated_reports;
DROP POLICY IF EXISTS "Workspace members read saved use cases" ON public.saved_use_cases;
DROP POLICY IF EXISTS "Owners insert saved use cases" ON public.saved_use_cases;
DROP POLICY IF EXISTS "Owners update saved use cases" ON public.saved_use_cases;
DROP POLICY IF EXISTS "Owners delete saved use cases" ON public.saved_use_cases;
DROP POLICY IF EXISTS "Workspace members read shortlists" ON public.shortlists;
DROP POLICY IF EXISTS "Owners insert shortlists" ON public.shortlists;
DROP POLICY IF EXISTS "Owners update shortlists" ON public.shortlists;
DROP POLICY IF EXISTS "Owners delete shortlists" ON public.shortlists;
DROP POLICY IF EXISTS "Workspace members read scores" ON public.use_case_scores;
DROP POLICY IF EXISTS "Owners insert scores" ON public.use_case_scores;
DROP POLICY IF EXISTS "Owners update scores" ON public.use_case_scores;
DROP POLICY IF EXISTS "Owners delete scores" ON public.use_case_scores;
DROP POLICY IF EXISTS "Workspace members read submissions" ON public.use_case_submissions;
DROP POLICY IF EXISTS "ai_usage_events_select_own" ON public.ai_usage_events;
DROP POLICY IF EXISTS "ai_usage_events_select_workspace_admin" ON public.ai_usage_events;
DROP POLICY IF EXISTS "ai_usage_events_insert_own" ON public.ai_usage_events;
DROP POLICY IF EXISTS "Workspace admins read workspace audit" ON public.audit_events;
DROP POLICY IF EXISTS "Users record their own product events" ON public.product_events;
DROP POLICY IF EXISTS "Users read their own product events" ON public.product_events;
DROP POLICY IF EXISTS "Workspace admins read workspace product events" ON public.product_events;
DROP POLICY IF EXISTS "Platform admins read product events" ON public.product_events;
DROP POLICY IF EXISTS "Workspace members can read opportunities" ON public.opportunities;
DROP POLICY IF EXISTS "Workspace members can create opportunities" ON public.opportunities;
DROP POLICY IF EXISTS "Workspace members can update opportunities" ON public.opportunities;
DROP POLICY IF EXISTS "Creators and workspace owners can delete opportunities" ON public.opportunities;
DROP POLICY IF EXISTS "Workspace members can read use case versions" ON public.use_case_versions;
DROP POLICY IF EXISTS "Workspace members can create use case versions" ON public.use_case_versions;
DROP POLICY IF EXISTS "Global scorecards are readable" ON public.scorecards;
DROP POLICY IF EXISTS "Workspace members read their scorecards" ON public.scorecards;
DROP POLICY IF EXISTS "Workspace members create workspace scorecards" ON public.scorecards;
DROP POLICY IF EXISTS "Workspace members update workspace scorecards" ON public.scorecards;
DROP POLICY IF EXISTS "Workspace members delete workspace scorecards" ON public.scorecards;
DROP POLICY IF EXISTS "Admins manage global scorecards" ON public.scorecards;
DROP POLICY IF EXISTS "Workspace members read scorecard results" ON public.scorecard_results;
DROP POLICY IF EXISTS "Workspace members record scorecard results" ON public.scorecard_results;
DROP POLICY IF EXISTS "Readers view portfolio items" ON public.portfolio_items;
DROP POLICY IF EXISTS "Writers insert portfolio items" ON public.portfolio_items;
DROP POLICY IF EXISTS "Writers update portfolio items" ON public.portfolio_items;
DROP POLICY IF EXISTS "Writers delete portfolio items" ON public.portfolio_items;
DROP POLICY IF EXISTS "Readable by portfolio readers" ON public.portfolio_shares;
DROP POLICY IF EXISTS "Writable by portfolio writers" ON public.portfolio_shares;
DROP POLICY IF EXISTS "Updatable by portfolio writers" ON public.portfolio_shares;
DROP POLICY IF EXISTS "Deletable by portfolio writers" ON public.portfolio_shares;
DROP POLICY IF EXISTS "Workspace members read export preferences" ON public.workspace_export_preferences;
DROP POLICY IF EXISTS "Workspace members create export preferences" ON public.workspace_export_preferences;
DROP POLICY IF EXISTS "Workspace members update export preferences" ON public.workspace_export_preferences;
DROP POLICY IF EXISTS "Workspace members delete export preferences" ON public.workspace_export_preferences;
DROP POLICY IF EXISTS "Members read deliverable versions" ON public.use_case_deliverable_versions;
DROP POLICY IF EXISTS "Members create deliverable versions" ON public.use_case_deliverable_versions;
DROP POLICY IF EXISTS "Members access use case benefits" ON public.use_case_benefits;
DROP POLICY IF EXISTS "benefit evidence read own" ON storage.objects;
DROP POLICY IF EXISTS "benefit evidence insert own" ON storage.objects;
DROP POLICY IF EXISTS "benefit evidence update own" ON storage.objects;
DROP POLICY IF EXISTS "benefit evidence delete own" ON storage.objects;
DROP POLICY IF EXISTS "Workshop members read workshops" ON public.workshops;
DROP POLICY IF EXISTS "Workspace members create workshops" ON public.workshops;
DROP POLICY IF EXISTS "Facilitators update workshops" ON public.workshops;
DROP POLICY IF EXISTS "Facilitators delete workshops" ON public.workshops;
DROP POLICY IF EXISTS "Workshop members read participants" ON public.workshop_participants;
DROP POLICY IF EXISTS "Facilitators manage participants" ON public.workshop_participants;
DROP POLICY IF EXISTS "Workshop members read items" ON public.workshop_items;
DROP POLICY IF EXISTS "Workshop members submit items" ON public.workshop_items;
DROP POLICY IF EXISTS "Authors edit unreviewed items" ON public.workshop_items;
DROP POLICY IF EXISTS "Facilitators curate items" ON public.workshop_items;
DROP POLICY IF EXISTS "Facilitators delete items" ON public.workshop_items;
DROP POLICY IF EXISTS "Workshop members read votes" ON public.workshop_votes;
DROP POLICY IF EXISTS "Members cast own votes" ON public.workshop_votes;
DROP POLICY IF EXISTS "Members change own votes" ON public.workshop_votes;
DROP POLICY IF EXISTS "Members withdraw own votes" ON public.workshop_votes;
DROP POLICY IF EXISTS "Workshop members read outcomes" ON public.workshop_outcomes;
DROP POLICY IF EXISTS "Facilitators write outcomes" ON public.workshop_outcomes;
DROP POLICY IF EXISTS "Facilitators read workshop invitations" ON public.workshop_invitations;
DROP POLICY IF EXISTS "Facilitators create workshop invitations" ON public.workshop_invitations;
DROP POLICY IF EXISTS "Facilitators update workshop invitations" ON public.workshop_invitations;
DROP POLICY IF EXISTS "Facilitators delete workshop invitations" ON public.workshop_invitations;
DROP POLICY IF EXISTS "Managers read workspace invitations" ON public.workspace_invitations;
DROP POLICY IF EXISTS "Managers create workspace invitations" ON public.workspace_invitations;
DROP POLICY IF EXISTS "Managers revoke workspace invitations" ON public.workspace_invitations;
DROP POLICY IF EXISTS "Workspace members read review notes" ON public.collab_comments;
DROP POLICY IF EXISTS "Editors add review notes" ON public.collab_comments;
DROP POLICY IF EXISTS "Authors and managers update review notes" ON public.collab_comments;
DROP POLICY IF EXISTS "Authors and managers delete review notes" ON public.collab_comments;
DROP POLICY IF EXISTS "Workspace members read assignments" ON public.collab_assignments;
DROP POLICY IF EXISTS "Editors create assignments" ON public.collab_assignments;
DROP POLICY IF EXISTS "Editors update assignments" ON public.collab_assignments;
DROP POLICY IF EXISTS "Editors remove assignments" ON public.collab_assignments;
DROP POLICY IF EXISTS "Workspace members read review status" ON public.collab_review_states;
DROP POLICY IF EXISTS "Editors set review status" ON public.collab_review_states;
DROP POLICY IF EXISTS "Editors change review status" ON public.collab_review_states;
DROP POLICY IF EXISTS "Workspace members read handoff requests" ON public.suite_handoff_requests;
DROP POLICY IF EXISTS "Workspace editors raise handoff requests" ON public.suite_handoff_requests;
DROP POLICY IF EXISTS "Managers and owners update handoff requests" ON public.suite_handoff_requests;
DROP POLICY IF EXISTS "Users read their own sample copies" ON public.demo_sample_copies;
DROP POLICY IF EXISTS "Users record their own sample copies" ON public.demo_sample_copies;
DROP POLICY IF EXISTS "Users remove their own sample copies" ON public.demo_sample_copies;
DROP POLICY IF EXISTS "Platform admins read demo reset log" ON public.demo_reset_log;
DROP POLICY IF EXISTS "Users submit their own feedback" ON public.product_feedback;
DROP POLICY IF EXISTS "Users read their own feedback" ON public.product_feedback;
DROP POLICY IF EXISTS "Platform admins read all feedback" ON public.product_feedback;
DROP POLICY IF EXISTS "Platform admins triage feedback" ON public.product_feedback;
DROP POLICY IF EXISTS "Public read public visible feedback" ON public.use_case_feedback;
DROP POLICY IF EXISTS "Reporters read their own request alerts" ON public.request_status_alerts;
DROP POLICY IF EXISTS "Reporters mark their own alerts read" ON public.request_status_alerts;
DROP POLICY IF EXISTS "Admins create request alerts" ON public.request_status_alerts;
DROP POLICY IF EXISTS "Participants read their own pilot invitation" ON public.pilot_invitations;
DROP POLICY IF EXISTS "Platform admins read pilot invitations" ON public.pilot_invitations;
DROP POLICY IF EXISTS "Platform admins create pilot invitations" ON public.pilot_invitations;
DROP POLICY IF EXISTS "Platform admins update pilot invitations" ON public.pilot_invitations;
DROP POLICY IF EXISTS "Platform admins read pilot settings" ON public.pilot_settings;
DROP POLICY IF EXISTS "Platform admins insert pilot settings" ON public.pilot_settings;
DROP POLICY IF EXISTS "Platform admins update pilot settings" ON public.pilot_settings;
DROP POLICY IF EXISTS "Participants read their own checkpoint responses" ON public.pilot_checkpoint_responses;
DROP POLICY IF EXISTS "Participants record their own checkpoint responses" ON public.pilot_checkpoint_responses;
DROP POLICY IF EXISTS "Platform admins read checkpoint responses" ON public.pilot_checkpoint_responses;
DROP POLICY IF EXISTS "Platform admins read the pilot audit trail" ON public.pilot_audit_events;
DROP POLICY IF EXISTS "Participants read their own pilot reminders" ON public.pilot_reminders;
DROP POLICY IF EXISTS "Participants dismiss their own pilot reminders" ON public.pilot_reminders;
DROP POLICY IF EXISTS "Users read own export requests" ON public.data_export_requests;
DROP POLICY IF EXISTS "Users create own export requests" ON public.data_export_requests;
DROP POLICY IF EXISTS "Users update own export requests" ON public.data_export_requests;
DROP POLICY IF EXISTS "Users read own deletion requests" ON public.data_deletion_requests;
DROP POLICY IF EXISTS "Users create own deletion requests" ON public.data_deletion_requests;
DROP POLICY IF EXISTS "Users update own deletion requests" ON public.data_deletion_requests;
DROP POLICY IF EXISTS "Users read own consent records" ON public.consent_records;
DROP POLICY IF EXISTS "Users record own consent" ON public.consent_records;
DROP POLICY IF EXISTS "Platform admins read launch waivers" ON public.pilot_rc_waivers;
DROP POLICY IF EXISTS "Platform admins grant launch waivers" ON public.pilot_rc_waivers;
DROP POLICY IF EXISTS "Platform admins revoke launch waivers" ON public.pilot_rc_waivers;
DROP POLICY IF EXISTS "Platform admins read verdict snapshots" ON public.pilot_verdict_snapshots;
DROP POLICY IF EXISTS "Platform admins record verdict snapshots" ON public.pilot_verdict_snapshots;
DROP POLICY IF EXISTS "Platform admins read reminder dispatches" ON public.pilot_reminder_dispatches;
DROP POLICY IF EXISTS "Workshop members read the public value canvas" ON public.workshop_public_value_canvas;
DROP POLICY IF EXISTS "Facilitators write the public value canvas" ON public.workshop_public_value_canvas;
DROP POLICY IF EXISTS "Platform admins read launch check runs" ON public.pilot_launch_check_runs;
DROP POLICY IF EXISTS "Platform admins record launch check runs" ON public.pilot_launch_check_runs;
DROP POLICY IF EXISTS "Workshop members read canvas documents" ON public.workshop_canvas_documents;
DROP POLICY IF EXISTS "Facilitators attach canvas documents" ON public.workshop_canvas_documents;
DROP POLICY IF EXISTS "Facilitators update canvas documents" ON public.workshop_canvas_documents;
DROP POLICY IF EXISTS "Facilitators remove canvas documents" ON public.workshop_canvas_documents;
DROP POLICY IF EXISTS "Workshop members read canvas versions" ON public.workshop_canvas_versions;
DROP POLICY IF EXISTS "Facilitators record canvas versions" ON public.workshop_canvas_versions;
DROP POLICY IF EXISTS "Workshop members read canvas files" ON storage.objects;
DROP POLICY IF EXISTS "Facilitators upload canvas files" ON storage.objects;
DROP POLICY IF EXISTS "Facilitators delete canvas files" ON storage.objects;
DROP POLICY IF EXISTS "Admins read lead events" ON public.lead_events;
DROP POLICY IF EXISTS "Admins write lead events" ON public.lead_events;
DROP POLICY IF EXISTS "Participants read own pilot onboarding" ON public.pilot_onboarding_profiles;
DROP POLICY IF EXISTS "Participants create own pilot onboarding" ON public.pilot_onboarding_profiles;
DROP POLICY IF EXISTS "Participants update own pilot onboarding" ON public.pilot_onboarding_profiles;
DROP POLICY IF EXISTS "Platform admins read browser suite runs" ON public.pilot_browser_suite_runs;
DROP POLICY IF EXISTS "Platform admins record browser suite runs" ON public.pilot_browser_suite_runs;
DROP POLICY IF EXISTS "Platform admins can read pilot applications" ON public.pilot_applications;
DROP POLICY IF EXISTS "Platform admins can update pilot applications" ON public.pilot_applications;
DROP POLICY IF EXISTS "Signed-in users can read engines" ON public.ai_engines;
DROP POLICY IF EXISTS "Platform admins manage engines" ON public.ai_engines;
DROP POLICY IF EXISTS "Workspace managers read their engine keys" ON public.workspace_ai_engines;
DROP POLICY IF EXISTS "Workspace managers add engine keys" ON public.workspace_ai_engines;
DROP POLICY IF EXISTS "Workspace managers update engine keys" ON public.workspace_ai_engines;
DROP POLICY IF EXISTS "Workspace managers delete engine keys" ON public.workspace_ai_engines;
DROP POLICY IF EXISTS "Participants read own milestone approvals" ON public.pilot_milestone_approvals;
DROP POLICY IF EXISTS "Participants submit own milestones" ON public.pilot_milestone_approvals;
DROP POLICY IF EXISTS "Participants resubmit own milestones" ON public.pilot_milestone_approvals;
DROP POLICY IF EXISTS "Admins decide milestone approvals" ON public.pilot_milestone_approvals;
DROP POLICY IF EXISTS "Allow anonymous read access to published use cases" ON public.use_cases;
CREATE POLICY "Users view their own roles" ON public.user_roles
  FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Admins manage roles" ON public.user_roles
  FOR ALL TO authenticated
  USING (public.has_role(auth.uid(), 'admin'))
  WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Industries public read" ON public.industries FOR SELECT USING (true);
CREATE POLICY "Admins manage industries" ON public.industries FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Business fns public read" ON public.business_functions FOR SELECT USING (true);
CREATE POLICY "Admins manage business fns" ON public.business_functions FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Gov fns public read" ON public.gov_functions FOR SELECT USING (true);
CREATE POLICY "Admins manage gov fns" ON public.gov_functions FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Capabilities public read" ON public.ai_capabilities FOR SELECT USING (true);
CREATE POLICY "Admins manage capabilities" ON public.ai_capabilities FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Countries public read" ON public.countries FOR SELECT USING (true);
CREATE POLICY "Anyone reads published" ON public.use_cases FOR SELECT
  USING (status = 'published');
CREATE POLICY "Authors read own" ON public.use_cases FOR SELECT TO authenticated
  USING (submitted_by = auth.uid());
CREATE POLICY "Moderators read all" ON public.use_cases FOR SELECT TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Auth users insert drafts" ON public.use_cases FOR INSERT TO authenticated
  WITH CHECK (submitted_by = auth.uid() AND status IN ('draft','review'));
CREATE POLICY "Authors update own drafts" ON public.use_cases FOR UPDATE TO authenticated
  USING (submitted_by = auth.uid() AND status IN ('draft','review'))
  WITH CHECK (submitted_by = auth.uid() AND status IN ('draft','review'));
CREATE POLICY "Moderators update any" ON public.use_cases FOR UPDATE TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Admins delete" ON public.use_cases FOR DELETE TO authenticated
  USING (public.has_role(auth.uid(),'admin'));
CREATE POLICY "Public read metrics" ON public.use_case_metrics FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.status = 'published')
);
CREATE POLICY "Authors metrics" ON public.use_case_metrics FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()))
  WITH CHECK (EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()));
CREATE POLICY "Mods metrics" ON public.use_case_metrics FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Public read links" ON public.use_case_links FOR SELECT USING (
  EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.status = 'published')
);
CREATE POLICY "Authors links" ON public.use_case_links FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()))
  WITH CHECK (EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()));
CREATE POLICY "Mods links" ON public.use_case_links FOR ALL TO authenticated
  USING (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'))
  WITH CHECK (public.has_role(auth.uid(),'admin') OR public.has_role(auth.uid(),'moderator'));
CREATE POLICY "Own shortlist" ON public.shortlists FOR ALL TO authenticated
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Objectives public read" ON public.business_objectives FOR SELECT USING (true);
CREATE POLICY "Admins manage objectives" ON public.business_objectives FOR ALL TO authenticated
  USING (has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator'))
  WITH CHECK (has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator'));
CREATE POLICY "Public read uc_objectives" ON public.use_case_business_objectives FOR SELECT
  USING (EXISTS (SELECT 1 FROM use_cases u WHERE u.id = use_case_id AND u.status = 'published'));
CREATE POLICY "Authors manage uc_objectives" ON public.use_case_business_objectives FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()))
  WITH CHECK (EXISTS (SELECT 1 FROM use_cases u WHERE u.id = use_case_id AND u.submitted_by = auth.uid()));
CREATE POLICY "Mods manage uc_objectives" ON public.use_case_business_objectives FOR ALL TO authenticated
  USING (has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator'))
  WITH CHECK (has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator'));
CREATE POLICY "Anyone can submit lead"
ON public.lead_captures
AS PERMISSIVE
FOR INSERT
TO anon, authenticated
WITH CHECK (
  email IS NOT NULL
  AND length(email) BETWEEN 3 AND 320
  AND email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
);
CREATE POLICY "Admins read leads"
  ON public.lead_captures FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Admins update leads"
  ON public.lead_captures FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Anyone log cta"
ON public.cta_events
FOR INSERT
WITH CHECK (
  (length(COALESCE(cta, ''::text)) >= 1)
  AND (length(COALESCE(cta, ''::text)) <= 100)
  AND (length(COALESCE(target_platform, ''::text)) <= 100)
  AND (user_id IS NULL OR user_id = auth.uid())
);
CREATE POLICY "Admins read cta"
  ON public.cta_events FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Users view own profile" ON public.profiles
  FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Users insert own profile" ON public.profiles
  FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users update own profile" ON public.profiles
  FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Public read published sectors" ON public.taxonomy_sectors FOR SELECT USING (is_published = true);
CREATE POLICY "Admins read all sectors" ON public.taxonomy_sectors FOR SELECT TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Admins manage sectors" ON public.taxonomy_sectors FOR ALL TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Public read published tags" ON public.taxonomy_tags FOR SELECT USING (is_published = true);
CREATE POLICY "Admins read all tags" ON public.taxonomy_tags FOR SELECT TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Admins manage tags" ON public.taxonomy_tags FOR ALL TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Public read published maturity" ON public.taxonomy_maturity_levels FOR SELECT USING (is_published = true);
CREATE POLICY "Admins read all maturity" ON public.taxonomy_maturity_levels FOR SELECT TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Admins manage maturity" ON public.taxonomy_maturity_levels FOR ALL TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Public read taxonomy meta" ON public.taxonomy_meta FOR SELECT USING (true);
CREATE POLICY "Admins update taxonomy meta" ON public.taxonomy_meta FOR ALL TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Users manage own rating" ON public.use_case_ratings FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Admins read ratings"
  ON public.use_case_ratings FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Users manage own feedback" ON public.use_case_feedback FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Admins manage all feedback" ON public.use_case_feedback FOR ALL TO authenticated USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Public read platform modules" ON public.platform_modules
  FOR SELECT TO public USING (is_published = true);
CREATE POLICY "Admins manage platform modules" ON public.platform_modules
  FOR ALL TO authenticated
  USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role))
  WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Own saved use cases" ON public.saved_use_cases
  FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Own scores" ON public.use_case_scores
  FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Own portfolios" ON public.portfolios
  FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Own portfolio items" ON public.portfolio_items
  FOR ALL TO authenticated
  USING (EXISTS (SELECT 1 FROM public.portfolios p WHERE p.id = portfolio_items.portfolio_id AND p.user_id = auth.uid()))
  WITH CHECK (EXISTS (SELECT 1 FROM public.portfolios p WHERE p.id = portfolio_items.portfolio_id AND p.user_id = auth.uid()));
CREATE POLICY "Own reports" ON public.generated_reports
  FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Anyone log view" ON public.use_case_views
  FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Admins read views"
  ON public.use_case_views FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Anyone log download" ON public.use_case_downloads
  FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Admins read downloads"
  ON public.use_case_downloads FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Anyone log integration event" ON public.integration_events
  FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Users read own integration events" ON public.integration_events
  FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Public read external module links" ON public.external_module_links
  FOR SELECT TO public
  USING (EXISTS (SELECT 1 FROM public.use_cases u WHERE u.id = external_module_links.use_case_id AND u.status = 'published'));
CREATE POLICY "Admins manage external module links" ON public.external_module_links
  FOR ALL TO authenticated
  USING (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role))
  WITH CHECK (has_role(auth.uid(), 'admin'::app_role) OR has_role(auth.uid(), 'moderator'::app_role));
CREATE POLICY "Admins read audit log" ON public.use_case_audit_log
  FOR SELECT TO authenticated
  USING (
    has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator')
    OR has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
    OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
    OR has_role(auth.uid(),'reviewer')
  );
CREATE POLICY "Admins insert audit log" ON public.use_case_audit_log
  FOR INSERT TO authenticated
  WITH CHECK (
    actor_id = auth.uid() AND (
      has_role(auth.uid(),'admin') OR has_role(auth.uid(),'moderator')
      OR has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
      OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
      OR has_role(auth.uid(),'reviewer')
    )
  );
CREATE POLICY "Public reads published free_lite"
  ON public.use_cases FOR SELECT TO anon, authenticated
  USING (status = 'published'::use_case_status AND visibility IN ('free_lite','both'));
CREATE POLICY "Authenticated reads pro"
  ON public.use_cases FOR SELECT TO authenticated
  USING (status = 'published'::use_case_status AND visibility = 'pro');
CREATE POLICY "Admin-tier reads all use cases"
  ON public.use_cases FOR SELECT TO authenticated
  USING (
    has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
    OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
    OR has_role(auth.uid(),'reviewer')
  );
CREATE POLICY "Admin-tier inserts use cases"
  ON public.use_cases FOR INSERT TO authenticated
  WITH CHECK (
    submitted_by = auth.uid() AND (
      has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
      OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
    )
  );
CREATE POLICY "Admin-tier updates use cases"
  ON public.use_cases FOR UPDATE TO authenticated
  USING (
    has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
    OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
    OR has_role(auth.uid(),'reviewer')
  )
  WITH CHECK (
    has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin')
    OR has_role(auth.uid(),'usecasex_admin') OR has_role(auth.uid(),'content_manager')
    OR has_role(auth.uid(),'reviewer')
  );
CREATE POLICY "Admin-tier deletes use cases"
  ON public.use_cases FOR DELETE TO authenticated
  USING (has_role(auth.uid(),'super_admin') OR has_role(auth.uid(),'ai_hub_admin'));
CREATE POLICY "Members read own org"
  ON public.organizations FOR SELECT TO authenticated
  USING (id = public.user_org_id(auth.uid()) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Admin tier manages orgs"
  ON public.organizations FOR ALL TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Org members read workspaces"
  ON public.workspaces FOR SELECT TO authenticated
  USING (organization_id = public.user_org_id(auth.uid()) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Org members create workspaces"
  ON public.workspaces FOR INSERT TO authenticated
  WITH CHECK (organization_id = public.user_org_id(auth.uid()) AND created_by = auth.uid());
CREATE POLICY "Org members update workspaces"
  ON public.workspaces FOR UPDATE TO authenticated
  USING (organization_id = public.user_org_id(auth.uid()))
  WITH CHECK (organization_id = public.user_org_id(auth.uid()));
CREATE POLICY "Org members delete workspaces"
  ON public.workspaces FOR DELETE TO authenticated
  USING (organization_id = public.user_org_id(auth.uid()) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Public read published patterns"
  ON public.use_case_patterns FOR SELECT TO anon, authenticated
  USING (status = 'published');
CREATE POLICY "Admin tier reads all patterns"
  ON public.use_case_patterns FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Admin tier manages patterns"
  ON public.use_case_patterns FOR ALL TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace members read boards"
  ON public.use_case_boards FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace members write boards"
  ON public.use_case_boards FOR INSERT TO authenticated
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id) AND created_by = auth.uid());
CREATE POLICY "Workspace members update boards"
  ON public.use_case_boards FOR UPDATE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id))
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members delete boards"
  ON public.use_case_boards FOR DELETE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Members read board use cases"
  ON public.ai_use_cases FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.use_case_boards b
                 WHERE b.id = ai_use_cases.board_id
                   AND public.user_in_workspace(auth.uid(), b.workspace_id))
         OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members create board use cases"
  ON public.ai_use_cases FOR INSERT TO authenticated
  WITH CHECK (created_by = auth.uid()
              AND EXISTS (SELECT 1 FROM public.use_case_boards b
                          WHERE b.id = board_id
                            AND public.user_in_workspace(auth.uid(), b.workspace_id)));
CREATE POLICY "Members update board use cases"
  ON public.ai_use_cases FOR UPDATE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.use_case_boards b
                 WHERE b.id = ai_use_cases.board_id
                   AND public.user_in_workspace(auth.uid(), b.workspace_id)))
  WITH CHECK (EXISTS (SELECT 1 FROM public.use_case_boards b
                      WHERE b.id = ai_use_cases.board_id
                        AND public.user_in_workspace(auth.uid(), b.workspace_id)));
CREATE POLICY "Members delete board use cases"
  ON public.ai_use_cases FOR DELETE TO authenticated
  USING (EXISTS (SELECT 1 FROM public.use_case_boards b
                 WHERE b.id = ai_use_cases.board_id
                   AND public.user_in_workspace(auth.uid(), b.workspace_id)));
CREATE POLICY "Members access feasibility"
  ON public.feasibility_scores FOR ALL TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id));
CREATE POLICY "Members access data readiness"
  ON public.data_readiness_assessments FOR ALL TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id));
CREATE POLICY "Members access blueprints"
  ON public.blueprints FOR ALL TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id));
CREATE POLICY "Members access integration links"
  ON public.integration_links FOR ALL TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()))
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id));
CREATE POLICY "Authed users log audit"
  ON public.audit_events FOR INSERT TO authenticated
  WITH CHECK (actor_id = auth.uid());
CREATE POLICY "Admin tier reads audit"
  ON public.audit_events FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()) OR actor_id = auth.uid());
CREATE POLICY "Editors or creators update boards"
ON public.use_case_boards FOR UPDATE TO authenticated
USING (
  user_in_workspace(auth.uid(), workspace_id)
  AND (public.is_editor_tier(auth.uid()) OR created_by = auth.uid())
)
WITH CHECK (
  user_in_workspace(auth.uid(), workspace_id)
  AND (public.is_editor_tier(auth.uid()) OR created_by = auth.uid())
);
CREATE POLICY "Editors or creators delete boards"
ON public.use_case_boards FOR DELETE TO authenticated
USING (
  user_in_workspace(auth.uid(), workspace_id)
  AND (public.is_editor_tier(auth.uid()) OR created_by = auth.uid())
);
CREATE POLICY "Users view own submissions" ON public.use_case_submissions
  FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Users create own submissions" ON public.use_case_submissions
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users edit own draft submissions" ON public.use_case_submissions
  FOR UPDATE TO authenticated
  USING (
    auth.uid() = user_id
    AND status = ANY (ARRAY['draft'::submission_status, 'submitted'::submission_status])
  )
  WITH CHECK (
    auth.uid() = user_id
    AND status = ANY (ARRAY['draft'::submission_status, 'submitted'::submission_status])
  );
CREATE POLICY "Admins update submissions" ON public.use_case_submissions
  FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Users delete own draft submissions" ON public.use_case_submissions
  FOR DELETE TO authenticated
  USING (auth.uid() = user_id AND status = 'draft');
CREATE POLICY "Owners manage collections" ON public.collections
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Public collections readable by authenticated" ON public.collections
  FOR SELECT TO authenticated
  USING (is_public = true);
CREATE POLICY "Public collections readable by anon" ON public.collections
  FOR SELECT TO anon
  USING (is_public = true);
CREATE POLICY "Read items of accessible collections" ON public.collection_items
  FOR SELECT TO authenticated
  USING (public.collection_is_accessible(collection_id, auth.uid()));
CREATE POLICY "Read items of public collections anon" ON public.collection_items
  FOR SELECT TO anon
  USING (EXISTS (SELECT 1 FROM public.collections c WHERE c.id = collection_id AND c.is_public = true));
CREATE POLICY "Owners insert items" ON public.collection_items
  FOR INSERT TO authenticated
  WITH CHECK (public.collection_is_owned(collection_id, auth.uid()));
CREATE POLICY "Owners update items" ON public.collection_items
  FOR UPDATE TO authenticated
  USING (public.collection_is_owned(collection_id, auth.uid()))
  WITH CHECK (public.collection_is_owned(collection_id, auth.uid()));
CREATE POLICY "Owners delete items" ON public.collection_items
  FOR DELETE TO authenticated
  USING (public.collection_is_owned(collection_id, auth.uid()));
CREATE POLICY "Anyone can record module events"
ON public.module_events
FOR INSERT
WITH CHECK (
  (event_type = ANY (ARRAY['view'::text, 'click'::text, 'lock_attempt'::text, 'unlock_attempt'::text]))
  AND (length(module_key) >= 1 AND length(module_key) <= 120)
  AND (user_id IS NULL OR user_id = auth.uid())
);
CREATE POLICY "Users read own module events" ON public.module_events
  FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members access deliverables"
ON public.use_case_deliverables
AS PERMISSIVE
FOR ALL
TO authenticated
USING (
  public.user_can_access_use_case(auth.uid(), use_case_id)
  OR public.is_admin_tier(auth.uid())
)
WITH CHECK (
  public.user_can_access_use_case(auth.uid(), use_case_id)
  OR public.is_admin_tier(auth.uid())
);
CREATE POLICY "Org members read org sectors"
ON public.taxonomy_sectors
FOR SELECT
TO authenticated
USING (organization_id IS NOT NULL AND organization_id = public.user_org_id(auth.uid()));
CREATE POLICY "Editors submit org sectors"
ON public.taxonomy_sectors
FOR INSERT
TO authenticated
WITH CHECK (
  public.is_editor_tier(auth.uid())
  AND organization_id = public.user_org_id(auth.uid())
  AND submitted_by = auth.uid()
);
CREATE POLICY "Users can view their own avatar"
ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can upload their own avatar"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can update their own avatar"
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can delete their own avatar"
ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Entitled reads pro" ON public.use_cases
  FOR SELECT TO authenticated
  USING (
    status = 'published'::use_case_status
    AND visibility = 'pro'::use_case_visibility
    AND public.has_pro_entitlement(auth.uid())
  );
CREATE POLICY "Log own download" ON public.use_case_downloads
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    (auth.uid() IS NULL AND user_id IS NULL)
    OR user_id = auth.uid()
  );
CREATE POLICY "Log own integration event" ON public.integration_events
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Log own view" ON public.use_case_views
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    (auth.uid() IS NULL AND user_id IS NULL)
    OR user_id = auth.uid()
  );
CREATE POLICY "Users read own downloads"
  ON public.use_case_downloads
  FOR SELECT
  TO authenticated
  USING (user_id IS NOT NULL AND user_id = auth.uid());
CREATE POLICY "Users read own views"
  ON public.use_case_views
  FOR SELECT
  TO authenticated
  USING (user_id IS NOT NULL AND user_id = auth.uid());
CREATE POLICY "Members read their org membership rows" ON public.organization_members
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_org_member(auth.uid(), organization_id));
CREATE POLICY "Org owners and admins add members" ON public.organization_members
  FOR INSERT TO authenticated
  WITH CHECK (public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Org owners and admins update members" ON public.organization_members
  FOR UPDATE TO authenticated
  USING (public.org_role(auth.uid(), organization_id) IN ('owner','admin'))
  WITH CHECK (public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Org admins remove members or member leaves" ON public.organization_members
  FOR DELETE TO authenticated
  USING (public.org_role(auth.uid(), organization_id) IN ('owner','admin') OR user_id = auth.uid());
CREATE POLICY "Members read workspace membership rows" ON public.workspace_members
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Org admins add workspace members" ON public.workspace_members
  FOR INSERT TO authenticated
  WITH CHECK (public.org_role(auth.uid(), public.workspace_org(workspace_id)) IN ('owner','admin'));
CREATE POLICY "Org admins update workspace members" ON public.workspace_members
  FOR UPDATE TO authenticated
  USING (public.org_role(auth.uid(), public.workspace_org(workspace_id)) IN ('owner','admin'))
  WITH CHECK (public.org_role(auth.uid(), public.workspace_org(workspace_id)) IN ('owner','admin'));
CREATE POLICY "Org admins remove workspace members or member leaves" ON public.workspace_members
  FOR DELETE TO authenticated
  USING (public.org_role(auth.uid(), public.workspace_org(workspace_id)) IN ('owner','admin') OR user_id = auth.uid());
CREATE POLICY "Org members read units" ON public.organization_units
  FOR SELECT TO authenticated USING (public.is_org_member(auth.uid(), organization_id));
CREATE POLICY "Org admins insert units" ON public.organization_units
  FOR INSERT TO authenticated WITH CHECK (public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Org admins update units" ON public.organization_units
  FOR UPDATE TO authenticated
  USING (public.org_role(auth.uid(), organization_id) IN ('owner','admin'))
  WITH CHECK (public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Org admins delete units" ON public.organization_units
  FOR DELETE TO authenticated USING (public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Plans are publicly readable" ON public.plans
  FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Platform admins insert plans" ON public.plans
  FOR INSERT TO authenticated WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins update plans" ON public.plans
  FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid())) WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins delete plans" ON public.plans
  FOR DELETE TO authenticated USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Org members read entitlements" ON public.entitlements
  FOR SELECT TO authenticated USING (public.is_org_member(auth.uid(), organization_id));
CREATE POLICY "Workspace members read collections" ON public.collections
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Owners insert collections" ON public.collections
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update collections" ON public.collections
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners or org admins delete collections" ON public.collections
  FOR DELETE TO authenticated
  USING (user_id = auth.uid()
    OR public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Workspace members read portfolios"
  ON public.portfolios FOR SELECT TO authenticated
  USING (
    user_id = auth.uid()
    OR (visibility <> 'private' AND workspace_id IS NOT NULL AND public.is_workspace_member(auth.uid(), workspace_id))
    OR (visibility = 'organization' AND organization_id IS NOT NULL AND public.is_org_member(auth.uid(), organization_id))
  );
CREATE POLICY "Owners insert portfolios" ON public.portfolios
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update portfolios" ON public.portfolios
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners or org admins delete portfolios" ON public.portfolios
  FOR DELETE TO authenticated
  USING (user_id = auth.uid()
    OR public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Workspace members read reports" ON public.generated_reports
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Owners insert reports" ON public.generated_reports
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update reports" ON public.generated_reports
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Owners or org admins delete reports" ON public.generated_reports
  FOR DELETE TO authenticated
  USING (user_id = auth.uid()
    OR public.org_role(auth.uid(), organization_id) IN ('owner','admin'));
CREATE POLICY "Workspace members read saved use cases" ON public.saved_use_cases
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Owners insert saved use cases" ON public.saved_use_cases
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update saved use cases" ON public.saved_use_cases
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Owners delete saved use cases" ON public.saved_use_cases
  FOR DELETE TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Workspace members read shortlists" ON public.shortlists
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Owners insert shortlists" ON public.shortlists
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update shortlists" ON public.shortlists
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Owners delete shortlists" ON public.shortlists
  FOR DELETE TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Workspace members read scores" ON public.use_case_scores
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "Owners insert scores" ON public.use_case_scores
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid()
    AND (workspace_id IS NULL OR public.is_workspace_member(auth.uid(), workspace_id)));
CREATE POLICY "Owners update scores" ON public.use_case_scores
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Owners delete scores" ON public.use_case_scores
  FOR DELETE TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Workspace members read submissions" ON public.use_case_submissions
  FOR SELECT TO authenticated
  USING (public.is_workspace_member(auth.uid(), workspace_id));
CREATE POLICY "ai_usage_events_select_own"
  ON public.ai_usage_events FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "ai_usage_events_select_workspace_admin"
  ON public.ai_usage_events FOR SELECT TO authenticated
  USING (
    workspace_id IS NOT NULL
    AND public.workspace_role(auth.uid(), workspace_id) IN ('owner','admin')
  );
CREATE POLICY "ai_usage_events_insert_own"
  ON public.ai_usage_events FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Workspace admins read workspace audit"
  ON public.audit_events FOR SELECT TO authenticated
  USING (
    workspace_id IS NOT NULL
    AND public.workspace_role(auth.uid(), workspace_id) = ANY (ARRAY['owner','admin'])
  );
CREATE POLICY "Users record their own product events"
  ON public.product_events FOR INSERT TO authenticated
  WITH CHECK (
    user_id = auth.uid()
    AND length(event_name) BETWEEN 1 AND 120
  );
CREATE POLICY "Users read their own product events"
  ON public.product_events FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Workspace admins read workspace product events"
  ON public.product_events FOR SELECT TO authenticated
  USING (
    workspace_id IS NOT NULL
    AND public.workspace_role(auth.uid(), workspace_id) = ANY (ARRAY['owner','admin'])
  );
CREATE POLICY "Platform admins read product events"
  ON public.product_events FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace members can read opportunities"
  ON public.opportunities FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id) OR created_by = auth.uid());
CREATE POLICY "Workspace members can create opportunities"
  ON public.opportunities FOR INSERT TO authenticated
  WITH CHECK (created_by = auth.uid() AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members can update opportunities"
  ON public.opportunities FOR UPDATE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id) OR created_by = auth.uid())
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id) OR created_by = auth.uid());
CREATE POLICY "Creators and workspace owners can delete opportunities"
  ON public.opportunities FOR DELETE TO authenticated
  USING (
    created_by = auth.uid()
    OR public.workspace_role(auth.uid(), workspace_id) IN ('owner','admin')
  );
CREATE POLICY "Workspace members can read use case versions"
  ON public.use_case_versions FOR SELECT TO authenticated
  USING (
    workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id)
  );
CREATE POLICY "Workspace members can create use case versions"
  ON public.use_case_versions FOR INSERT TO authenticated
  WITH CHECK (
    created_by = auth.uid()
    AND workspace_id IS NOT NULL
    AND public.user_in_workspace(auth.uid(), workspace_id)
  );
CREATE POLICY "Global scorecards are readable"
  ON public.scorecards FOR SELECT
  USING (workspace_id IS NULL AND status = 'published');
CREATE POLICY "Workspace members read their scorecards"
  ON public.scorecards FOR SELECT TO authenticated
  USING (workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members create workspace scorecards"
  ON public.scorecards FOR INSERT TO authenticated
  WITH CHECK (workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members update workspace scorecards"
  ON public.scorecards FOR UPDATE TO authenticated
  USING (workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id))
  WITH CHECK (workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members delete workspace scorecards"
  ON public.scorecards FOR DELETE TO authenticated
  USING (workspace_id IS NOT NULL AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Admins manage global scorecards"
  ON public.scorecards FOR ALL TO authenticated
  USING (workspace_id IS NULL AND public.is_admin_tier(auth.uid()))
  WITH CHECK (workspace_id IS NULL AND public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace members read scorecard results"
  ON public.scorecard_results FOR SELECT TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id));
CREATE POLICY "Workspace members record scorecard results"
  ON public.scorecard_results FOR INSERT TO authenticated
  WITH CHECK (
    created_by = auth.uid()
    AND public.user_can_access_use_case(auth.uid(), use_case_id)
  );
CREATE POLICY "Readers view portfolio items"
  ON public.portfolio_items FOR SELECT TO authenticated
  USING (public.portfolio_is_readable(portfolio_id, auth.uid()));
CREATE POLICY "Writers insert portfolio items"
  ON public.portfolio_items FOR INSERT TO authenticated
  WITH CHECK (public.portfolio_is_writable(portfolio_id, auth.uid()));
CREATE POLICY "Writers update portfolio items"
  ON public.portfolio_items FOR UPDATE TO authenticated
  USING (public.portfolio_is_writable(portfolio_id, auth.uid()))
  WITH CHECK (public.portfolio_is_writable(portfolio_id, auth.uid()));
CREATE POLICY "Writers delete portfolio items"
  ON public.portfolio_items FOR DELETE TO authenticated
  USING (public.portfolio_is_writable(portfolio_id, auth.uid()));
CREATE POLICY "Readable by portfolio readers"
ON public.portfolio_shares FOR SELECT TO authenticated
USING (public.portfolio_is_readable(portfolio_id, auth.uid()));
CREATE POLICY "Writable by portfolio writers"
ON public.portfolio_shares FOR INSERT TO authenticated
WITH CHECK (public.portfolio_is_writable(portfolio_id, auth.uid()) AND created_by = auth.uid());
CREATE POLICY "Updatable by portfolio writers"
ON public.portfolio_shares FOR UPDATE TO authenticated
USING (public.portfolio_is_writable(portfolio_id, auth.uid()))
WITH CHECK (public.portfolio_is_writable(portfolio_id, auth.uid()));
CREATE POLICY "Deletable by portfolio writers"
ON public.portfolio_shares FOR DELETE TO authenticated
USING (public.portfolio_is_writable(portfolio_id, auth.uid()));
CREATE POLICY "Workspace members read export preferences"
  ON public.workspace_export_preferences FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members create export preferences"
  ON public.workspace_export_preferences FOR INSERT TO authenticated
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members update export preferences"
  ON public.workspace_export_preferences FOR UPDATE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id))
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Workspace members delete export preferences"
  ON public.workspace_export_preferences FOR DELETE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Members read deliverable versions"
  ON public.use_case_deliverable_versions
  FOR SELECT TO authenticated
  USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members create deliverable versions"
  ON public.use_case_deliverable_versions
  FOR INSERT TO authenticated
  WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Members access use case benefits"
ON public.use_case_benefits
FOR ALL
TO authenticated
USING (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()))
WITH CHECK (public.user_can_access_use_case(auth.uid(), use_case_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "benefit evidence read own"
ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'benefit-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "benefit evidence insert own"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'benefit-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "benefit evidence update own"
ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'benefit-evidence' AND (storage.foldername(name))[1] = auth.uid()::text)
WITH CHECK (bucket_id = 'benefit-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "benefit evidence delete own"
ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'benefit-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Workshop members read workshops"
ON public.workshops
FOR SELECT
TO authenticated
USING (created_by = auth.uid() OR public.workshop_is_member(id, auth.uid()));
CREATE POLICY "Workspace members create workshops" ON public.workshops
  FOR INSERT TO authenticated
  WITH CHECK (created_by = auth.uid() AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Facilitators update workshops" ON public.workshops
  FOR UPDATE TO authenticated USING (public.workshop_is_facilitator(id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(id, auth.uid()));
CREATE POLICY "Facilitators delete workshops" ON public.workshops
  FOR DELETE TO authenticated USING (public.workshop_is_facilitator(id, auth.uid()));
CREATE POLICY "Workshop members read participants" ON public.workshop_participants
  FOR SELECT TO authenticated USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Facilitators manage participants" ON public.workshop_participants
  FOR ALL TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Workshop members read items" ON public.workshop_items
  FOR SELECT TO authenticated USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Workshop members submit items" ON public.workshop_items
  FOR INSERT TO authenticated
  WITH CHECK (public.workshop_is_member(workshop_id, auth.uid()) AND submitted_by = auth.uid());
CREATE POLICY "Authors edit unreviewed items"
ON public.workshop_items
FOR UPDATE
TO authenticated
USING (submitted_by = auth.uid() AND status = 'submitted'::text)
WITH CHECK (submitted_by = auth.uid() AND status = 'submitted'::text);
CREATE POLICY "Facilitators curate items" ON public.workshop_items
  FOR UPDATE TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Facilitators delete items" ON public.workshop_items
  FOR DELETE TO authenticated USING (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Workshop members read votes" ON public.workshop_votes
  FOR SELECT TO authenticated USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Members cast own votes" ON public.workshop_votes
  FOR INSERT TO authenticated
  WITH CHECK (voter_id = auth.uid() AND public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Members change own votes" ON public.workshop_votes
  FOR UPDATE TO authenticated USING (voter_id = auth.uid()) WITH CHECK (voter_id = auth.uid());
CREATE POLICY "Members withdraw own votes" ON public.workshop_votes
  FOR DELETE TO authenticated USING (voter_id = auth.uid());
CREATE POLICY "Workshop members read outcomes" ON public.workshop_outcomes
  FOR SELECT TO authenticated USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Facilitators write outcomes" ON public.workshop_outcomes
  FOR ALL TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Facilitators read workshop invitations"
  ON public.workshop_invitations FOR SELECT TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Facilitators create workshop invitations"
  ON public.workshop_invitations FOR INSERT TO authenticated
  WITH CHECK (
    public.workshop_is_facilitator(workshop_id, auth.uid())
    AND created_by = auth.uid()
  );
CREATE POLICY "Facilitators update workshop invitations"
  ON public.workshop_invitations FOR UPDATE TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
  WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Facilitators delete workshop invitations"
  ON public.workshop_invitations FOR DELETE TO authenticated
  USING (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Managers read workspace invitations"
  ON public.workspace_invitations FOR SELECT TO authenticated
  USING (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Managers create workspace invitations"
  ON public.workspace_invitations FOR INSERT TO authenticated
  WITH CHECK (invited_by = auth.uid() AND public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Managers revoke workspace invitations"
  ON public.workspace_invitations FOR UPDATE TO authenticated
  USING (public.workspace_can_manage(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Workspace members read review notes"
  ON public.collab_comments FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Editors add review notes"
  ON public.collab_comments FOR INSERT TO authenticated
  WITH CHECK (author_id = auth.uid() AND public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Authors and managers update review notes"
  ON public.collab_comments FOR UPDATE TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id)
         AND (author_id = auth.uid() OR public.workspace_can_edit(auth.uid(), workspace_id)))
  WITH CHECK (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Authors and managers delete review notes"
  ON public.collab_comments FOR DELETE TO authenticated
  USING (author_id = auth.uid() OR public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Workspace members read assignments"
  ON public.collab_assignments FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Editors create assignments"
  ON public.collab_assignments FOR INSERT TO authenticated
  WITH CHECK (assigned_by = auth.uid() AND public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Editors update assignments"
  ON public.collab_assignments FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Editors remove assignments"
  ON public.collab_assignments FOR DELETE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Workspace members read review status"
  ON public.collab_review_states FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Editors set review status"
  ON public.collab_review_states FOR INSERT TO authenticated
  WITH CHECK (updated_by = auth.uid() AND public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Editors change review status"
  ON public.collab_review_states FOR UPDATE TO authenticated
  USING (public.workspace_can_edit(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_edit(auth.uid(), workspace_id));
CREATE POLICY "Workspace members read handoff requests"
  ON public.suite_handoff_requests FOR SELECT TO authenticated
  USING (public.user_in_workspace(auth.uid(), workspace_id) OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace editors raise handoff requests"
  ON public.suite_handoff_requests FOR INSERT TO authenticated
  WITH CHECK (
    requested_by = auth.uid()
    AND public.workspace_can_edit(auth.uid(), workspace_id)
  );
CREATE POLICY "Managers and owners update handoff requests"
  ON public.suite_handoff_requests FOR UPDATE TO authenticated
  USING (
    public.workspace_can_manage(auth.uid(), workspace_id)
    OR requested_by = auth.uid()
    OR owner_user_id = auth.uid()
    OR public.is_admin_tier(auth.uid())
  )
  WITH CHECK (
    public.workspace_can_manage(auth.uid(), workspace_id)
    OR requested_by = auth.uid()
    OR owner_user_id = auth.uid()
    OR public.is_admin_tier(auth.uid())
  );
CREATE POLICY "Users read their own sample copies"
  ON public.demo_sample_copies FOR SELECT TO authenticated
  USING (auth.uid() = user_id);
CREATE POLICY "Users record their own sample copies"
  ON public.demo_sample_copies FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id AND public.user_in_workspace(auth.uid(), workspace_id));
CREATE POLICY "Users remove their own sample copies"
  ON public.demo_sample_copies FOR DELETE TO authenticated
  USING (auth.uid() = user_id);
CREATE POLICY "Platform admins read demo reset log"
  ON public.demo_reset_log FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Users submit their own feedback"
  ON public.product_feedback FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users read their own feedback"
  ON public.product_feedback FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Platform admins read all feedback"
  ON public.product_feedback FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins triage feedback"
  ON public.product_feedback FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Public read public visible feedback"
ON public.use_case_feedback
FOR SELECT
TO anon, authenticated
USING (is_public = true AND is_hidden = false);
CREATE POLICY "Reporters read their own request alerts"
ON public.request_status_alerts FOR SELECT TO authenticated
USING (user_id = auth.uid() OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Reporters mark their own alerts read"
ON public.request_status_alerts FOR UPDATE TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());
CREATE POLICY "Admins create request alerts"
ON public.request_status_alerts FOR INSERT TO authenticated
WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants read their own pilot invitation"
  ON public.pilot_invitations FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Platform admins read pilot invitations"
  ON public.pilot_invitations FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins create pilot invitations"
  ON public.pilot_invitations FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins update pilot invitations"
  ON public.pilot_invitations FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins read pilot settings"
  ON public.pilot_settings FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins insert pilot settings"
  ON public.pilot_settings FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins update pilot settings"
  ON public.pilot_settings FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants read their own checkpoint responses"
  ON public.pilot_checkpoint_responses FOR SELECT TO authenticated
  USING (user_id = auth.uid());
CREATE POLICY "Participants record their own checkpoint responses"
  ON public.pilot_checkpoint_responses FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Platform admins read checkpoint responses"
  ON public.pilot_checkpoint_responses FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins read the pilot audit trail"
  ON public.pilot_audit_events FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants read their own pilot reminders"
  ON public.pilot_reminders FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants dismiss their own pilot reminders"
  ON public.pilot_reminders FOR UPDATE TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users read own export requests"
  ON public.data_export_requests FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Users create own export requests"
  ON public.data_export_requests FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users update own export requests"
  ON public.data_export_requests FOR UPDATE TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users read own deletion requests"
  ON public.data_deletion_requests FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Users create own deletion requests"
  ON public.data_deletion_requests FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users update own deletion requests"
  ON public.data_deletion_requests FOR UPDATE TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users read own consent records"
  ON public.consent_records FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Users record own consent"
  ON public.consent_records FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Platform admins read launch waivers"
  ON public.pilot_rc_waivers FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins grant launch waivers"
  ON public.pilot_rc_waivers FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_tier(auth.uid()) AND approved_by = auth.uid());
CREATE POLICY "Platform admins revoke launch waivers"
  ON public.pilot_rc_waivers FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins read verdict snapshots"
  ON public.pilot_verdict_snapshots FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins record verdict snapshots"
  ON public.pilot_verdict_snapshots FOR INSERT TO authenticated
  WITH CHECK (public.is_admin_tier(auth.uid()) AND recorded_by = auth.uid());
CREATE POLICY "Platform admins read reminder dispatches"
  ON public.pilot_reminder_dispatches FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Workshop members read the public value canvas"
ON public.workshop_public_value_canvas FOR SELECT TO authenticated
USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Facilitators write the public value canvas"
ON public.workshop_public_value_canvas FOR ALL TO authenticated
USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Platform admins read launch check runs"
ON public.pilot_launch_check_runs FOR SELECT TO authenticated
USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins record launch check runs"
ON public.pilot_launch_check_runs FOR INSERT TO authenticated
WITH CHECK (public.is_admin_tier(auth.uid()) AND (actor_id = auth.uid()));
CREATE POLICY "Workshop members read canvas documents"
ON public.workshop_canvas_documents FOR SELECT TO authenticated
USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Facilitators attach canvas documents"
ON public.workshop_canvas_documents FOR INSERT TO authenticated
WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()) AND uploaded_by = auth.uid());
CREATE POLICY "Facilitators update canvas documents"
ON public.workshop_canvas_documents FOR UPDATE TO authenticated
USING (public.workshop_is_facilitator(workshop_id, auth.uid()))
WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Facilitators remove canvas documents"
ON public.workshop_canvas_documents FOR DELETE TO authenticated
USING (public.workshop_is_facilitator(workshop_id, auth.uid()));
CREATE POLICY "Workshop members read canvas versions"
ON public.workshop_canvas_versions FOR SELECT TO authenticated
USING (public.workshop_is_member(workshop_id, auth.uid()));
CREATE POLICY "Facilitators record canvas versions"
ON public.workshop_canvas_versions FOR INSERT TO authenticated
WITH CHECK (public.workshop_is_facilitator(workshop_id, auth.uid()) AND created_by = auth.uid());
CREATE POLICY "Workshop members read canvas files"
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'canvas-documents'
  AND public.workshop_is_member(((storage.foldername(name))[1])::uuid, auth.uid())
);
CREATE POLICY "Facilitators upload canvas files"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'canvas-documents'
  AND public.workshop_is_facilitator(((storage.foldername(name))[1])::uuid, auth.uid())
);
CREATE POLICY "Facilitators delete canvas files"
ON storage.objects FOR DELETE TO authenticated
USING (
  bucket_id = 'canvas-documents'
  AND public.workshop_is_facilitator(((storage.foldername(name))[1])::uuid, auth.uid())
);
CREATE POLICY "Admins read lead events" ON public.lead_events
  FOR SELECT TO authenticated
  USING (is_admin_tier(auth.uid()));
CREATE POLICY "Admins write lead events" ON public.lead_events
  FOR INSERT TO authenticated
  WITH CHECK (is_admin_tier(auth.uid()));
CREATE POLICY "Participants read own pilot onboarding"
ON public.pilot_onboarding_profiles FOR SELECT TO authenticated
USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants create own pilot onboarding"
ON public.pilot_onboarding_profiles FOR INSERT TO authenticated
WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Participants update own pilot onboarding"
ON public.pilot_onboarding_profiles FOR UPDATE TO authenticated
USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Platform admins read browser suite runs"
  ON public.pilot_browser_suite_runs
  FOR SELECT
  TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins record browser suite runs"
  ON public.pilot_browser_suite_runs
  FOR INSERT
  TO authenticated
  WITH CHECK (public.is_admin_tier(auth.uid()) AND actor_id = auth.uid());
CREATE POLICY "Platform admins can read pilot applications"
  ON public.pilot_applications FOR SELECT TO authenticated
  USING (public.is_admin_tier(auth.uid()));
CREATE POLICY "Platform admins can update pilot applications"
  ON public.pilot_applications FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Signed-in users can read engines"
  ON public.ai_engines FOR SELECT TO authenticated USING (true);
CREATE POLICY "Platform admins manage engines"
  ON public.ai_engines FOR ALL TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Workspace managers read their engine keys"
  ON public.workspace_ai_engines FOR SELECT TO authenticated
  USING (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Workspace managers add engine keys"
  ON public.workspace_ai_engines FOR INSERT TO authenticated
  WITH CHECK (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Workspace managers update engine keys"
  ON public.workspace_ai_engines FOR UPDATE TO authenticated
  USING (public.workspace_can_manage(auth.uid(), workspace_id))
  WITH CHECK (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Workspace managers delete engine keys"
  ON public.workspace_ai_engines FOR DELETE TO authenticated
  USING (public.workspace_can_manage(auth.uid(), workspace_id));
CREATE POLICY "Participants read own milestone approvals"
  ON public.pilot_milestone_approvals FOR SELECT TO authenticated
  USING (auth.uid() = user_id OR public.is_admin_tier(auth.uid()));
CREATE POLICY "Participants submit own milestones"
  ON public.pilot_milestone_approvals FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id AND status = 'submitted');
CREATE POLICY "Participants resubmit own milestones"
  ON public.pilot_milestone_approvals FOR UPDATE TO authenticated
  USING (auth.uid() = user_id AND status <> 'approved')
  WITH CHECK (auth.uid() = user_id AND status = 'submitted');
CREATE POLICY "Admins decide milestone approvals"
  ON public.pilot_milestone_approvals FOR UPDATE TO authenticated
  USING (public.is_admin_tier(auth.uid()))
  WITH CHECK (public.is_admin_tier(auth.uid()));
CREATE POLICY "Allow anonymous read access to published use cases"
ON public.use_cases
FOR SELECT
TO anon
USING (status = 'published');

-- ---------------------------------------------------------------------------
-- Phase 10: GRANT / REVOKE
-- ---------------------------------------------------------------------------
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
GRANT SELECT ON public.industries TO anon, authenticated;
GRANT ALL ON public.industries TO service_role;
GRANT SELECT ON public.business_functions TO anon, authenticated;
GRANT ALL ON public.business_functions TO service_role;
GRANT SELECT ON public.gov_functions TO anon, authenticated;
GRANT ALL ON public.gov_functions TO service_role;
GRANT SELECT ON public.ai_capabilities TO anon, authenticated;
GRANT ALL ON public.ai_capabilities TO service_role;
GRANT SELECT ON public.countries TO anon, authenticated;
GRANT ALL ON public.countries TO service_role;
GRANT SELECT ON public.use_cases TO anon, authenticated;
GRANT INSERT, UPDATE ON public.use_cases TO authenticated;
GRANT ALL ON public.use_cases TO service_role;
GRANT SELECT ON public.use_case_metrics TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.use_case_metrics TO authenticated;
GRANT ALL ON public.use_case_metrics TO service_role;
GRANT SELECT ON public.use_case_links TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.use_case_links TO authenticated;
GRANT ALL ON public.use_case_links TO service_role;
GRANT SELECT, INSERT, DELETE ON public.shortlists TO authenticated;
GRANT ALL ON public.shortlists TO service_role;
REVOKE EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) TO authenticated, service_role;
GRANT SELECT ON public.business_objectives TO anon, authenticated;
GRANT ALL ON public.business_objectives TO service_role;
GRANT SELECT ON public.use_case_business_objectives TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.use_case_business_objectives TO authenticated;
GRANT ALL ON public.use_case_business_objectives TO service_role;
GRANT INSERT ON public.lead_captures TO anon, authenticated;
GRANT ALL ON public.lead_captures TO service_role;
GRANT INSERT ON public.cta_events TO anon, authenticated;
GRANT ALL ON public.cta_events TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.taxonomy_sectors TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.taxonomy_sectors TO authenticated;
GRANT ALL ON public.taxonomy_sectors TO service_role;
GRANT SELECT ON public.taxonomy_tags TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.taxonomy_tags TO authenticated;
GRANT ALL ON public.taxonomy_tags TO service_role;
GRANT SELECT ON public.taxonomy_maturity_levels TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.taxonomy_maturity_levels TO authenticated;
GRANT ALL ON public.taxonomy_maturity_levels TO service_role;
GRANT SELECT ON public.taxonomy_meta TO anon;
GRANT SELECT, INSERT, UPDATE ON public.taxonomy_meta TO authenticated;
GRANT ALL ON public.taxonomy_meta TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_ratings TO authenticated;
GRANT ALL ON public.use_case_ratings TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_feedback TO authenticated;
GRANT ALL ON public.use_case_feedback TO service_role;
GRANT SELECT ON public.use_case_rating_aggregates TO anon, authenticated, service_role;
GRANT SELECT ON public.platform_modules TO anon, authenticated;
GRANT ALL ON public.platform_modules TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.saved_use_cases TO authenticated;
GRANT ALL ON public.saved_use_cases TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_scores TO authenticated;
GRANT ALL ON public.use_case_scores TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolios TO authenticated;
GRANT ALL ON public.portfolios TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolio_items TO authenticated;
GRANT ALL ON public.portfolio_items TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.generated_reports TO authenticated;
GRANT ALL ON public.generated_reports TO service_role;
GRANT INSERT ON public.use_case_views TO anon, authenticated;
GRANT SELECT ON public.use_case_views TO authenticated;
GRANT ALL ON public.use_case_views TO service_role;
GRANT INSERT ON public.use_case_downloads TO anon, authenticated;
GRANT SELECT ON public.use_case_downloads TO authenticated;
GRANT ALL ON public.use_case_downloads TO service_role;
GRANT INSERT ON public.integration_events TO anon, authenticated;
GRANT SELECT ON public.integration_events TO authenticated;
GRANT ALL ON public.integration_events TO service_role;
GRANT SELECT ON public.external_module_links TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.external_module_links TO authenticated;
GRANT ALL ON public.external_module_links TO service_role;
GRANT SELECT, INSERT ON public.use_case_audit_log TO authenticated;
GRANT ALL ON public.use_case_audit_log TO service_role;
REVOKE ALL ON FUNCTION public.get_use_case_integration_package(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_use_case_integration_package(uuid) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_use_case_integration_package(uuid) TO anon, authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.organizations TO authenticated;
GRANT ALL ON public.organizations TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workspaces TO authenticated;
GRANT ALL ON public.workspaces TO service_role;
GRANT SELECT ON public.use_case_patterns TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.use_case_patterns TO authenticated;
GRANT ALL ON public.use_case_patterns TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_boards TO authenticated;
GRANT ALL ON public.use_case_boards TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.ai_use_cases TO authenticated;
GRANT ALL ON public.ai_use_cases TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.feasibility_scores TO authenticated;
GRANT ALL ON public.feasibility_scores TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.data_readiness_assessments TO authenticated;
GRANT ALL ON public.data_readiness_assessments TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.blueprints TO authenticated;
GRANT ALL ON public.blueprints TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.integration_links TO authenticated;
GRANT ALL ON public.integration_links TO service_role;
GRANT INSERT ON public.audit_events TO authenticated;
GRANT SELECT ON public.audit_events TO authenticated;
GRANT ALL ON public.audit_events TO service_role;
REVOKE EXECUTE ON FUNCTION public.user_org_id(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.user_in_workspace(uuid, uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.user_can_access_use_case(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.user_org_id(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.user_in_workspace(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.user_can_access_use_case(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ensure_user_workspace() TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_submissions TO authenticated;
GRANT ALL ON public.use_case_submissions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.collections TO authenticated;
GRANT SELECT ON public.collections TO anon;
GRANT ALL ON public.collections TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.collection_items TO authenticated;
GRANT SELECT ON public.collection_items TO anon;
GRANT ALL ON public.collection_items TO service_role;
GRANT SELECT, INSERT ON public.module_events TO authenticated;
GRANT INSERT ON public.module_events TO anon;
GRANT ALL ON public.module_events TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_deliverables TO authenticated;
GRANT ALL ON public.use_case_deliverables TO service_role;
REVOKE EXECUTE ON FUNCTION public.audit_use_cases() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.has_pro_entitlement(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_org_id(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.collection_is_owned(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_in_workspace(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.collection_is_accessible(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.is_admin_tier(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.is_editor_tier(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_can_access_use_case(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.audit_use_case_boards() FROM anon, authenticated, PUBLIC;
GRANT EXECUTE ON FUNCTION public.ensure_user_workspace() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_use_case_integration_package(uuid) TO anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.update_updated_at_column() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.sync_sector_published() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.audit_use_cases() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.audit_use_case_boards() FROM anon, authenticated, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_org_id(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.collection_is_owned(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.collection_is_accessible(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_in_workspace(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.user_can_access_use_case(uuid, uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.is_admin_tier(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.is_editor_tier(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.has_pro_entitlement(uuid) FROM anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION public.ensure_user_workspace() FROM anon, PUBLIC;
REVOKE ALL ON FUNCTION public.ensure_user_workspace(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.ensure_user_workspace(uuid) TO service_role;
REVOKE ALL ON FUNCTION public.get_use_case_integration_package(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_use_case_integration_package(uuid) TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.organization_members TO authenticated;
GRANT ALL ON public.organization_members TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workspace_members TO authenticated;
GRANT ALL ON public.workspace_members TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.organization_units TO authenticated;
GRANT ALL ON public.organization_units TO service_role;
GRANT SELECT ON public.plans TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.plans TO authenticated;
GRANT ALL ON public.plans TO service_role;
GRANT SELECT ON public.entitlements TO authenticated;
GRANT ALL ON public.entitlements TO service_role;
REVOKE EXECUTE ON FUNCTION public.is_org_member(uuid, uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.org_role(uuid, uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.is_workspace_member(uuid, uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.workspace_role(uuid, uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.workspace_org(uuid) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.sync_tenancy_from_board() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.sync_tenancy_from_ai_use_case() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.sync_tenancy_from_profile() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.sync_board_org() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.is_org_member(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.org_role(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_workspace_member(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.workspace_role(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.workspace_org(uuid) TO authenticated, service_role;
GRANT SELECT ON public.ai_usage_events TO authenticated;
GRANT ALL ON public.ai_usage_events TO service_role;
GRANT SELECT, INSERT ON public.product_events TO authenticated;
GRANT ALL ON public.product_events TO service_role;
GRANT SELECT ON public.activation_funnel_daily TO authenticated;
GRANT SELECT ON public.activation_funnel_daily TO service_role;
REVOKE ALL ON FUNCTION public.ensure_user_workspace() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ensure_user_workspace() TO authenticated;
GRANT EXECUTE ON FUNCTION public.ensure_user_workspace() TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.opportunities TO authenticated;
GRANT ALL ON public.opportunities TO service_role;
REVOKE ALL ON FUNCTION public.sync_opportunity_org() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.sync_opportunity_org() TO service_role;
GRANT SELECT, INSERT ON public.use_case_versions TO authenticated;
GRANT ALL ON public.use_case_versions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.scorecards TO authenticated;
GRANT SELECT ON public.scorecards TO anon;
GRANT ALL ON public.scorecards TO service_role;
GRANT SELECT, INSERT ON public.scorecard_results TO authenticated;
GRANT ALL ON public.scorecard_results TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolio_items TO authenticated;
GRANT ALL ON public.portfolio_items TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolios TO authenticated;
GRANT ALL ON public.portfolios TO service_role;
REVOKE EXECUTE ON FUNCTION public.portfolio_is_readable(uuid, uuid) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.portfolio_is_writable(uuid, uuid) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.portfolio_is_readable(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.portfolio_is_writable(uuid, uuid) TO authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolio_shares TO authenticated;
GRANT ALL ON public.portfolio_shares TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workspace_export_preferences TO authenticated;
GRANT ALL ON public.workspace_export_preferences TO service_role;
GRANT SELECT, INSERT ON public.use_case_deliverable_versions TO authenticated;
GRANT ALL ON public.use_case_deliverable_versions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.use_case_benefits TO authenticated;
GRANT ALL ON public.use_case_benefits TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshops TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_participants TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_items TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_votes TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_outcomes TO authenticated;
GRANT ALL ON public.workshops TO service_role;
GRANT ALL ON public.workshop_participants TO service_role;
GRANT ALL ON public.workshop_items TO service_role;
GRANT ALL ON public.workshop_votes TO service_role;
GRANT ALL ON public.workshop_outcomes TO service_role;
REVOKE EXECUTE ON FUNCTION public.workshop_is_facilitator(uuid, uuid) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.workshop_is_member(uuid, uuid) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.workshop_is_facilitator(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.workshop_is_member(uuid, uuid) TO authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_invitations TO authenticated;
GRANT ALL ON public.workshop_invitations TO service_role;
REVOKE ALL ON FUNCTION public.accept_workshop_invitation(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.accept_workshop_invitation(text) TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.workspace_invitations TO authenticated;
GRANT ALL ON public.workspace_invitations TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.collab_comments TO authenticated;
GRANT ALL ON public.collab_comments TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.collab_assignments TO authenticated;
GRANT ALL ON public.collab_assignments TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.collab_review_states TO authenticated;
GRANT ALL ON public.collab_review_states TO service_role;
REVOKE EXECUTE ON FUNCTION public.workspace_can_edit(uuid, uuid) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.workspace_can_manage(uuid, uuid) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.collab_entity_workspace(text, uuid) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.accept_workspace_invitation(text) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.workspace_can_edit(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.workspace_can_manage(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.collab_entity_workspace(text, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.accept_workspace_invitation(text) TO authenticated, service_role;
REVOKE EXECUTE ON FUNCTION public.workspace_member_directory(uuid) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.workspace_member_directory(uuid) TO authenticated, service_role;
REVOKE EXECUTE ON FUNCTION public.workspace_display_names(uuid, uuid[]) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.workspace_display_names(uuid, uuid[]) TO authenticated, service_role;
GRANT SELECT, INSERT, UPDATE ON public.suite_handoff_requests TO authenticated;
GRANT ALL ON public.suite_handoff_requests TO service_role;
GRANT SELECT, INSERT, DELETE ON public.demo_sample_copies TO authenticated;
GRANT ALL ON public.demo_sample_copies TO service_role;
GRANT SELECT ON public.product_events_reportable TO authenticated;
GRANT SELECT ON public.module_events_reportable TO authenticated;
GRANT SELECT ON public.cta_events_reportable TO authenticated;
GRANT SELECT ON public.ai_usage_events_reportable TO authenticated;
GRANT SELECT ON public.activation_funnel_daily TO authenticated;
GRANT ALL ON public.product_events_reportable TO service_role;
GRANT ALL ON public.module_events_reportable TO service_role;
GRANT ALL ON public.cta_events_reportable TO service_role;
GRANT ALL ON public.ai_usage_events_reportable TO service_role;
GRANT ALL ON public.activation_funnel_daily TO service_role;
GRANT SELECT ON public.demo_reset_log TO authenticated;
GRANT ALL ON public.demo_reset_log TO service_role;
REVOKE EXECUTE ON FUNCTION public.is_demo_activity(uuid, uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_demo_activity(uuid, uuid, uuid) TO authenticated, service_role;
GRANT SELECT, INSERT, UPDATE ON public.product_feedback TO authenticated;
GRANT ALL ON public.product_feedback TO service_role;
GRANT SELECT ON public.v_launch_visitors_weekly TO authenticated;
GRANT SELECT ON public.v_activation_funnel_weekly TO authenticated;
GRANT SELECT ON public.v_ai_usage_weekly TO authenticated;
GRANT SELECT ON public.v_search_insights_weekly TO authenticated;
GRANT SELECT ON public.v_enterprise_interest_weekly TO authenticated;
GRANT SELECT ON public.v_feedback_queue TO authenticated;
REVOKE ALL ON FUNCTION public.publish_use_case_submission(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.publish_use_case_submission(uuid, text) TO authenticated, service_role;
GRANT SELECT ON public.use_case_rating_aggregates TO anon, authenticated;
GRANT ALL ON public.use_case_rating_aggregates TO service_role;
GRANT SELECT ON public.use_case_feedback TO anon;
GRANT SELECT ON public.v_feedback_queue TO authenticated;
GRANT ALL ON public.v_feedback_queue TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.request_status_alerts TO authenticated;
GRANT ALL ON public.request_status_alerts TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.pilot_invitations TO authenticated;
GRANT ALL ON public.pilot_invitations TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.pilot_settings TO authenticated;
GRANT ALL ON public.pilot_settings TO service_role;
GRANT SELECT, INSERT ON public.pilot_checkpoint_responses TO authenticated;
GRANT ALL ON public.pilot_checkpoint_responses TO service_role;
GRANT SELECT ON public.pilot_audit_events TO authenticated;
GRANT ALL ON public.pilot_audit_events TO service_role;
GRANT SELECT, UPDATE ON public.pilot_reminders TO authenticated;
GRANT ALL ON public.pilot_reminders TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.data_export_requests TO authenticated;
GRANT ALL ON public.data_export_requests TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.data_deletion_requests TO authenticated;
GRANT ALL ON public.data_deletion_requests TO service_role;
GRANT SELECT, INSERT ON public.consent_records TO authenticated;
GRANT ALL ON public.consent_records TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.pilot_rc_waivers TO authenticated;
GRANT ALL ON public.pilot_rc_waivers TO service_role;
GRANT SELECT, INSERT ON public.pilot_verdict_snapshots TO authenticated;
GRANT ALL ON public.pilot_verdict_snapshots TO service_role;
GRANT SELECT ON public.pilot_reminder_dispatches TO authenticated;
GRANT ALL ON public.pilot_reminder_dispatches TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_public_value_canvas TO authenticated;
GRANT ALL ON public.workshop_public_value_canvas TO service_role;
GRANT SELECT, INSERT ON public.pilot_launch_check_runs TO authenticated;
GRANT ALL ON public.pilot_launch_check_runs TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workshop_canvas_documents TO authenticated;
GRANT ALL ON public.workshop_canvas_documents TO service_role;
GRANT SELECT, INSERT ON public.workshop_canvas_versions TO authenticated;
GRANT ALL ON public.workshop_canvas_versions TO service_role;
GRANT SELECT, INSERT ON public.lead_events TO authenticated;
GRANT ALL ON public.lead_events TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.pilot_onboarding_profiles TO authenticated;
GRANT ALL ON public.pilot_onboarding_profiles TO service_role;
REVOKE ALL ON FUNCTION public.prevent_profile_org_self_change() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.prevent_profile_org_self_change() FROM anon;
REVOKE ALL ON FUNCTION public.prevent_profile_org_self_change() FROM authenticated;
GRANT SELECT, INSERT ON public.pilot_browser_suite_runs TO authenticated;
GRANT ALL ON public.pilot_browser_suite_runs TO service_role;
GRANT ALL ON public.cron_hook_tokens TO service_role;
GRANT SELECT, UPDATE ON public.pilot_applications TO authenticated;
GRANT ALL ON public.pilot_applications TO service_role;
GRANT SELECT ON public.ai_engines TO authenticated;
GRANT ALL ON public.ai_engines TO service_role;
GRANT ALL ON public.ai_engine_credentials TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workspace_ai_engines TO authenticated;
GRANT ALL ON public.workspace_ai_engines TO service_role;
REVOKE SELECT, INSERT, UPDATE, DELETE ON public.workspace_ai_engines FROM authenticated;
GRANT SELECT, INSERT, UPDATE ON public.pilot_milestone_approvals TO authenticated;
GRANT ALL ON public.pilot_milestone_approvals TO service_role;
REVOKE SELECT ON public.use_cases FROM anon;
GRANT SELECT (
  id, slug, title, summary, organization, organization_type, region,
  business_problem, ai_solution_concept, solution, problem, outcomes,
  maturity, maturity_level, maturity_score, impact_score, value_potential, 
  complexity, risk_level, time_to_value, deployment_model, security_classification, 
  visibility, is_featured, show_on_landing, display_order, 
  published_at, created_at, updated_at,
  provenance, provenance_note, roi_areas, kpis, recommended_platforms, 
  evidence_urls, hero_image_url, status
) ON public.use_cases TO anon;

-- ---------------------------------------------------------------------------

-- Policy helper functions: signed-in users must keep EXECUTE, since RLS runs them as the caller.
GRANT EXECUTE ON FUNCTION public.has_pro_entitlement(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.collection_is_owned(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.collection_is_accessible(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_admin_tier(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_editor_tier(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.user_org_id(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.user_in_workspace(uuid, uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.user_can_access_use_case(uuid, uuid) TO authenticated, service_role;
