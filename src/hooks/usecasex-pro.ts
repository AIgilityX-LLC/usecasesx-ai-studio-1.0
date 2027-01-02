/**
 * Supabase-backed UseCasesX™ Pro hook.
 *
 * Drop-in replacement for the legacy local-storage `useUseCaseXStore`.
 * Same slug-keyed surface, but persists every change to Supabase tables:
 *   - saved_use_cases       (priority, note)
 *   - use_case_scores       (6-dimension scoring)
 *   - portfolios            (name, type, status, dept, quarter, objective)
 *   - portfolio_items       (portfolio ↔ use_case_id)
 *
 * RLS guarantees a user only ever sees / writes their own rows. The hook
 * silently no-ops mutations when no user is signed in.
 */

import { useCallback, useMemo } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import {
  listScoresForUser,
  listSavedWithMetaForUser,
  resolveUseCaseIdBySlug,
  saveUseCase,
  unsaveUseCase,
  updateSavedUseCase,
  upsertUseCaseScore,
  type UseCaseContent,
} from "@/lib/domain/saved-use-cases.repository";
import {
  addUseCaseToPortfolio,
  addUseCasesToPortfolio,
  createPortfolio,
  deletePortfolio,
  listPortfoliosWithMetaForUser,
  removeUseCaseFromPortfolio,
  removeUseCasesFromPortfolio,
  updatePortfolio,
  updatePortfolioEntry,
} from "@/lib/domain/portfolios.repository";

import type {
  DeliveryStage,
  FundingState,
  PortfolioEntry,
  PortfolioEntryPatch,
  PortfolioItemDecision,
  PortfolioVisibility,
  ReviewCadence,
} from "@/lib/portfolio-model";
import { DomainError } from "@/lib/domain/errors";
import type { ListMeta } from "@/lib/domain/pagination";
import { useSupabaseSession } from "@/hooks/useSupabaseSession";
import { trackCTAEvent } from "@/lib/usecasex.tracking";
import {
  SCORE_WEIGHTS,
  type Priority,
  type ScoreDimensions,
  type Portfolio,
  type PortfolioType,
  type PortfolioStatus,
  type SavedUseCaseEntry,
} from "@/lib/usecasex.store";

const PRO_KEY = ["usecasex", "pro"] as const;

interface ProData {
  saved: SavedUseCaseEntry[];
  portfolios: Portfolio[];
  /** slug → use_case.id resolution map for cheap mutation lookups. */
  slugToId: Record<string, string>;
  /** slug → live use-case content (title, summary, classification, industry…). */
  useCaseContent: Record<string, UseCaseContent>;
  /** Completeness of the saved list — loaded vs. exact total, and whether the cap applied. */
  savedMeta: ListMeta;
  /** Completeness of the portfolio list — loaded vs. exact total, and whether the cap applied. */
  portfolioMeta: ListMeta;
}

const EMPTY_META: ListMeta = { loaded: 0, total: null, cap: 0, truncated: false };

const EMPTY: ProData = {
  saved: [],
  portfolios: [],
  slugToId: {},
  useCaseContent: {},
  savedMeta: EMPTY_META,
  portfolioMeta: EMPTY_META,
};

function normalizeScore(
  row: {
    strategic: number;
    value: number;
    feasibility: number;
    risk: number;
    readiness: number;
    ttv: number;
  } | null,
): ScoreDimensions | undefined {
  if (!row) return undefined;
  return {
    strategicAlignment: row.strategic ?? 0,
    valuePotential: row.value ?? 0,
    feasibility: row.feasibility ?? 0,
    timeToValue: row.ttv ?? 0,
    riskManageability: row.risk ?? 0,
    governanceReadiness: row.readiness ?? 0,
  };
}

function scoreToColumns(s: ScoreDimensions) {
  const total = Math.round(
    s.strategicAlignment * SCORE_WEIGHTS.strategicAlignment +
      s.valuePotential * SCORE_WEIGHTS.valuePotential +
      s.feasibility * SCORE_WEIGHTS.feasibility +
      s.timeToValue * SCORE_WEIGHTS.timeToValue +
      s.riskManageability * SCORE_WEIGHTS.riskManageability +
      s.governanceReadiness * SCORE_WEIGHTS.governanceReadiness,
  );
  return {
    strategic: s.strategicAlignment,
    value: s.valuePotential,
    feasibility: s.feasibility,
    ttv: s.timeToValue,
    risk: s.riskManageability,
    readiness: s.governanceReadiness,
    total,
  };
}

async function fetchProData(userId: string): Promise<ProData> {
  const [savedResult, scoreRows, portfolioResult] = await Promise.all([
    listSavedWithMetaForUser(userId),
    listScoresForUser(userId),
    listPortfoliosWithMetaForUser(userId),
  ]);
  const savedRows = savedResult.rows;
  const portfolioRows = portfolioResult.rows;

  const slugToId: Record<string, string> = {};
  const scoresByUcId = new Map<string, ScoreDimensions | undefined>();
  for (const s of scoreRows) {
    scoresByUcId.set(s.use_case_id, normalizeScore(s));
  }

  const saved: SavedUseCaseEntry[] = [];
  const useCaseContent: Record<string, UseCaseContent> = {};
  for (const row of savedRows) {
    const content = row.content;
    const slug = content?.slug;
    if (!slug) continue;
    slugToId[slug] = row.use_case_id;
    useCaseContent[slug] = content;
    saved.push({
      useCaseSlug: slug,
      savedAt: row.saved_at,
      note: row.note ?? undefined,
      priority: (row.priority ?? "Medium") as Priority,
      score: scoresByUcId.get(row.use_case_id),
    });
  }

  const portfolios: Portfolio[] = (portfolioRows as any[]).map((p) => mapPortfolioRow(p, slugToId));

  return {
    saved,
    portfolios,
    slugToId,
    useCaseContent,
    savedMeta: savedResult.meta,
    portfolioMeta: portfolioResult.meta,
  };
}

/**
 * Map a raw `portfolios` row (with its joined items) onto the shared
 * `Portfolio` shape. Exported so surfaces that read portfolios beyond the
 * signed-in user's own rows — the workspace-aware reports picker, for one —
 * present exactly the same object the rest of the product works with.
 */
export function mapPortfolioRow(p: any, slugToId?: Record<string, string>): Portfolio {
  const slugs: string[] = [];
  const entries: PortfolioEntry[] = [];
  for (const item of (p.portfolio_items ?? []) as any[]) {
    const slug = item.use_cases?.slug as string | undefined;
    if (slug) {
      slugs.push(slug);
      if (slugToId) slugToId[slug] = item.use_case_id;
    }
    entries.push({
      useCaseId: item.use_case_id,
      useCaseSlug: slug,
      useCaseTitle: (item.use_cases?.title as string | undefined) ?? slug,
      rank: item.rank ?? null,
      decision: (item.decision ?? "under_review") as PortfolioItemDecision,
      targetPeriod: item.target_period ?? undefined,
      fundingState: (item.funding_state ?? "unfunded") as FundingState,
      nextAction: item.next_action ?? undefined,
      deliveryStage: (item.delivery_stage ?? "unscheduled") as DeliveryStage,
      plannedStartDate: item.planned_start_date ?? undefined,
      plannedEndDate: item.planned_end_date ?? undefined,
      milestone: item.milestone ?? undefined,
      deliveryOwner: item.delivery_owner ?? undefined,
      dependsOn: (item.depends_on ?? []) as string[],
      blockedReason: item.blocked_reason ?? undefined,
      gateKey: item.gate_key ?? undefined,
      roadmapStatus: (item.roadmap_status ?? "planned") as PortfolioEntry["roadmapStatus"],
      notes: item.notes ?? undefined,
      reviewNotes: item.review_notes ?? undefined,
      lastReviewedAt: item.last_reviewed_at ?? undefined,
      status: item.use_cases?.status ?? undefined,
      valuePotential: item.use_cases?.value_potential ?? undefined,
      complexity: item.use_cases?.complexity ?? undefined,
      riskLevel: item.use_cases?.risk_level ?? undefined,
      timeToValue: item.use_cases?.time_to_value ?? undefined,
      functionName: item.use_cases?.function_name ?? undefined,
      studioUseCaseId: item.studio_use_case_id ?? undefined,
      addedAt: item.added_at,
      updatedAt: item.updated_at ?? item.added_at,
    });
  }
  entries.sort((a, b) => {
    const ar = a.rank ?? Number.MAX_SAFE_INTEGER;
    const br = b.rank ?? Number.MAX_SAFE_INTEGER;
    if (ar !== br) return ar - br;
    return (a.useCaseTitle ?? "").localeCompare(b.useCaseTitle ?? "");
  });
  return {
    id: p.id,
    name: p.name,
    type: (p.portfolio_type ?? "Custom Portfolio") as PortfolioType,
    status: (p.status ?? "Draft") as PortfolioStatus,
    objective: p.objective ?? undefined,
    targetDepartment: p.target_department ?? undefined,
    targetQuarter: p.target_quarter ?? undefined,
    visibility: (p.visibility ?? "workspace") as PortfolioVisibility,
    reviewCadence: (p.review_cadence ?? undefined) as ReviewCadence | undefined,
    organizationUnitId: p.organization_unit_id ?? undefined,
    parentPortfolioId: p.parent_portfolio_id ?? undefined,
    useCaseSlugs: slugs,
    entries,
    reviewNotes: p.review_notes ?? undefined,
    lastReviewedAt: p.last_reviewed_at ?? undefined,
    createdAt: p.created_at,
    updatedAt: p.updated_at ?? p.created_at,
  };
}

async function resolveSlugId(slug: string, cache: Record<string, string>): Promise<string | null> {
  if (cache[slug]) return cache[slug];
  const id = await resolveUseCaseIdBySlug(slug);
  if (id) cache[slug] = id;
  return id;
}

/**
 * Supabase-backed counterpart to `useUseCaseXStore`. Returns the same fields
 * and mutator names so consumers can swap without changing call-sites.
 */
export function useUseCaseXPro() {
  const session = useSupabaseSession();
  const qc = useQueryClient();
  const userId = session?.user.id ?? null;

  const query = useQuery({
    queryKey: [...PRO_KEY, userId],
    enabled: !!userId,
    queryFn: () => fetchProData(userId!),
    staleTime: 30_000,
  });

  const data = query.data ?? EMPTY;
  const invalidate = useCallback(() => {
    qc.invalidateQueries({ queryKey: PRO_KEY });
  }, [qc]);

  const requireUser = useCallback(() => {
    if (!userId)
      throw new DomainError("unauthenticated", "Sign in to manage your AI Opportunity Portfolio.");
    return userId;
  }, [userId]);

  // Mutations -------------------------------------------------------------
  const addSavedM = useMutation({
    mutationFn: async (slug: string) => {
      const uid = requireUser();
      const id = await resolveSlugId(slug, { ...data.slugToId });
      if (!id) throw new Error(`Unknown use case: ${slug}`);
      await saveUseCase(uid, id);
    },
    onSuccess: (_data, slug) => {
      trackCTAEvent("use_case_saved", { slug, source_page: "/repository" });
      invalidate();
    },
  });

  const removeSavedM = useMutation({
    mutationFn: async (slug: string) => {
      const uid = requireUser();
      const id = data.slugToId[slug] ?? (await resolveSlugId(slug, { ...data.slugToId }));
      if (!id) return;
      await unsaveUseCase(uid, id);
    },
    onSuccess: (_data, slug) => {
      trackCTAEvent("use_case_deleted", { slug, source_page: "/my-use-cases" });
      invalidate();
    },
  });

  const updateSavedM = useMutation({
    mutationFn: async ({
      slug,
      patch,
    }: {
      slug: string;
      patch: { note?: string; priority?: Priority };
    }) => {
      const uid = requireUser();
      const id = data.slugToId[slug] ?? (await resolveSlugId(slug, { ...data.slugToId }));
      if (!id) throw new Error(`Unknown use case: ${slug}`);
      await updateSavedUseCase(uid, id, patch);
    },
    onSuccess: (_data, variables) => {
      trackCTAEvent("use_case_edited", { slug: variables.slug, source_page: "/my-use-cases" });
      invalidate();
    },
  });

  const setScoreM = useMutation({
    mutationFn: async ({ slug, score }: { slug: string; score: ScoreDimensions }) => {
      const uid = requireUser();
      const id = data.slugToId[slug] ?? (await resolveSlugId(slug, { ...data.slugToId }));
      if (!id) throw new Error(`Unknown use case: ${slug}`);
      await upsertUseCaseScore(uid, id, score, scoreToColumns);
    },
    onSuccess: invalidate,
  });

  const createPortfolioM = useMutation({
    mutationFn: async (input: {
      name: string;
      type: PortfolioType;
      objective?: string;
      targetDepartment?: string;
      targetQuarter?: string;
      visibility?: PortfolioVisibility;
      reviewCadence?: ReviewCadence;
    }) => {
      const uid = requireUser();
      await createPortfolio(uid, input);
    },
    onSuccess: invalidate,
  });

  const updatePortfolioM = useMutation({
    mutationFn: async ({
      id,
      patch,
    }: {
      id: string;
      patch: Partial<Portfolio> & { markReviewed?: boolean };
    }) => {
      const uid = requireUser();
      await updatePortfolio(uid, id, {
        name: patch.name,
        objective: patch.objective,
        type: patch.type,
        status: patch.status,
        targetDepartment: patch.targetDepartment,
        targetQuarter: patch.targetQuarter,
        visibility: patch.visibility,
        reviewCadence: patch.reviewCadence,
        reviewNotes: patch.reviewNotes,
        markReviewed: patch.markReviewed,
      });
    },
    onSuccess: invalidate,
  });

  const deletePortfolioM = useMutation({
    mutationFn: async (id: string) => {
      const uid = requireUser();
      await deletePortfolio(uid, id);
    },
    onSuccess: invalidate,
  });

  const addToPortfolioM = useMutation({
    mutationFn: async ({ portfolioId, slug }: { portfolioId: string; slug: string }) => {
      requireUser();
      const id = data.slugToId[slug] ?? (await resolveSlugId(slug, { ...data.slugToId }));
      if (!id) throw new Error(`Unknown use case: ${slug}`);
      await addUseCaseToPortfolio(userId, portfolioId, id);
    },
    onSuccess: invalidate,
  });

  /** Bulk add by use case id — duplicates are skipped by the composite key. */
  const addManyToPortfolioM = useMutation({
    mutationFn: async ({
      portfolioId,
      useCaseIds,
    }: {
      portfolioId: string;
      useCaseIds: string[];
    }) => {
      requireUser();
      await addUseCasesToPortfolio(userId, portfolioId, useCaseIds);
    },
    onSuccess: invalidate,
  });

  const removeManyFromPortfolioM = useMutation({
    mutationFn: async ({
      portfolioId,
      useCaseIds,
    }: {
      portfolioId: string;
      useCaseIds: string[];
    }) => {
      requireUser();
      await removeUseCasesFromPortfolio(userId, portfolioId, useCaseIds);
    },
    onSuccess: invalidate,
  });

  const removeFromPortfolioM = useMutation({
    mutationFn: async ({ portfolioId, slug }: { portfolioId: string; slug: string }) => {
      requireUser();
      const id = data.slugToId[slug] ?? (await resolveSlugId(slug, { ...data.slugToId }));
      if (!id) return;
      await removeUseCaseFromPortfolio(userId, portfolioId, id);
    },
    onSuccess: invalidate,
  });

  const updateEntryM = useMutation({
    mutationFn: async ({
      portfolioId,
      useCaseId,
      patch,
    }: {
      portfolioId: string;
      useCaseId: string;
      patch: PortfolioEntryPatch;
    }) => {
      const uid = requireUser();
      await updatePortfolioEntry(uid, portfolioId, useCaseId, patch);
    },
    onSuccess: invalidate,
  });

  return useMemo(
    () => ({
      // Data
      saved: data.saved,
      useCaseContent: data.useCaseContent,
      /** repository slug → repository use_cases.id (value/Studio lineage). */
      slugToId: data.slugToId,
      portfolios: data.portfolios,
      /** Completeness of the saved list (loaded vs. total, cap applied). */
      savedMeta: data.savedMeta,
      /** Completeness of the portfolio list (loaded vs. total, cap applied). */
      portfolioMeta: data.portfolioMeta,
      isLoading: query.isLoading,
      isAuthenticated: !!userId,
      error: query.error,
      refetch: invalidate,

      // Mutations (sync-looking surface for compatibility with the legacy
      // local-storage hook — fire-and-forget; subscribers re-render on
      // query invalidation).
      addSaved: (slug: string) => addSavedM.mutate(slug),
      removeSaved: (slug: string) => removeSavedM.mutate(slug),
      setNote: (slug: string, note: string) => updateSavedM.mutate({ slug, patch: { note } }),
      setPriority: (slug: string, priority: Priority) =>
        updateSavedM.mutate({ slug, patch: { priority } }),
      setScore: (slug: string, score: ScoreDimensions) => setScoreM.mutate({ slug, score }),
      createPortfolio: (input: {
        name: string;
        type: PortfolioType;
        objective?: string;
        targetDepartment?: string;
        targetQuarter?: string;
        visibility?: PortfolioVisibility;
        reviewCadence?: ReviewCadence;
      }) => createPortfolioM.mutateAsync(input),
      renamePortfolio: (id: string, name: string) =>
        updatePortfolioM.mutate({ id, patch: { name } }),
      updatePortfolio: (id: string, patch: Partial<Portfolio> & { markReviewed?: boolean }) =>
        updatePortfolioM.mutateAsync({ id, patch }),
      deletePortfolio: (id: string) => deletePortfolioM.mutate(id),
      addToPortfolio: (portfolioId: string, slug: string) =>
        addToPortfolioM.mutateAsync({ portfolioId, slug }),
      addUseCasesToPortfolio: (portfolioId: string, useCaseIds: string[]) =>
        addManyToPortfolioM.mutateAsync({ portfolioId, useCaseIds }),
      removeUseCasesFromPortfolio: (portfolioId: string, useCaseIds: string[]) =>
        removeManyFromPortfolioM.mutateAsync({ portfolioId, useCaseIds }),
      removeFromPortfolio: (portfolioId: string, slug: string) =>
        removeFromPortfolioM.mutate({ portfolioId, slug }),
      /** Portfolio-specific decision fields — never touches the use case. */
      updatePortfolioEntry: (portfolioId: string, useCaseId: string, patch: PortfolioEntryPatch) =>
        updateEntryM.mutateAsync({ portfolioId, useCaseId, patch }),
      isSavingEntry: updateEntryM.isPending,
      isBulkUpdating: addManyToPortfolioM.isPending || removeManyFromPortfolioM.isPending,
    }),

    [
      data,
      userId,
      query.isLoading,
      query.error,
      invalidate,
      addSavedM,
      removeSavedM,
      updateSavedM,
      setScoreM,
      createPortfolioM,
      updatePortfolioM,
      deletePortfolioM,
      addToPortfolioM,
      removeFromPortfolioM,
      addManyToPortfolioM,
      removeManyFromPortfolioM,
      updateEntryM,
    ],
  );
}
