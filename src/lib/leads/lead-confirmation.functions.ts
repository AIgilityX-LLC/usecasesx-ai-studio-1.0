import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";

const Input = z.object({
  fullName: z.string().trim().min(1).max(120),
  email: z.string().trim().email().max(255),
  referenceId: z
    .string()
    .trim()
    .regex(/^UCX-[0-9A-F]{8}$/),
  triggerCase: z.string().trim().max(80),
  interestArea: z.string().trim().max(120).nullable().optional(),
});

/**
 * Sends the confirmation email for a freshly captured lead (waitlist or advisor).
 *
 * The caller only identifies the lead (reference code + email). Recipient, name
 * and template all come from the stored lead, and the first attempt is claimed
 * atomically, so this can neither be used as a mail relay nor to rewrite the
 * follow-up record of an existing lead: once claimed, later calls do nothing.
 */
export const sendLeadConfirmation = createServerFn({ method: "POST" })
  .inputValidator((d) => Input.parse(d))
  .handler(async ({ data }) => {
    try {
      const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
      const { claimFirstLeadConfirmation, deliverLeadConfirmation, recordDeliveryOutcome } =
        await import("@/lib/leads/lead-confirmation.server");
      const lead = await claimFirstLeadConfirmation(supabaseAdmin, {
        referenceId: data.referenceId,
        email: data.email,
      });
      if (!lead) return { sent: false, reason: "not_available" };
      const result = await deliverLeadConfirmation({
        fullName: lead.fullName,
        email: lead.email,
        referenceId: lead.referenceId,
        triggerCase: lead.triggerCase,
        interestArea: lead.interestArea,
      });
      await recordDeliveryOutcome(supabaseAdmin, {
        leadId: lead.id,
        attempts: 1,
        result,
        actorLabel: "system",
        correlationId: lead.referenceId,
      });
      return result;
    } catch (error) {
      console.warn("[usecasex:leads] confirmation not sent", error);
      return { sent: false, reason: "delivery_failed" };
    }
  });
