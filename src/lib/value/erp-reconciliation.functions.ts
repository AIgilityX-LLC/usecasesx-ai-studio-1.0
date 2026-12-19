/**
 * ERP reconciliation server functions — thin wrappers only (AGENTS.md §3).
 */

import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { requireSupabaseAuth } from "@/integrations/supabase/auth-middleware";

export const runErpReconciliationFn = createServerFn({ method: "POST" })
  .middleware([requireSupabaseAuth])
  .inputValidator((data) =>
    z.object({ useCaseIds: z.array(z.string().uuid()).max(200).optional() }).parse(data ?? {}),
  )
  .handler(async ({ data, context }) => {
    const { reconcileBenefitsForUser } = await import("@/lib/value/erp-reconciliation.server");
    const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
    // Scope is resolved under the caller's own access rules; the status write
    // itself is server-owned because members cannot set verification directly.
    return reconcileBenefitsForUser(context.supabase, supabaseAdmin, {
      ...(data.useCaseIds ? { useCaseIds: data.useCaseIds } : {}),
      actorId: context.userId,
    });
  });
