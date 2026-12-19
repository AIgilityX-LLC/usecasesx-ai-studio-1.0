/**
 * Confirmation-email delivery for captured leads.
 *
 * Each marketing flow maps to one fixed template and one validated recipient,
 * keyed by the lead reference code so a retried submission cannot send twice.
 *
 * Sending activates once the app's email sender domain is verified; until then
 * the capture still succeeds and the visitor is shown their reference code plus
 * the direct advisor mailbox, so no lead is ever left without a next step.
 */
export interface LeadConfirmationInput {
  fullName: string;
  email: string;
  referenceId: string;
  triggerCase: string;
  interestArea?: string | null;
  /** Overrides the default per-reference dedupe key (used by manual resends). */
  idempotencyKey?: string;
}

export type LeadConfirmationResult = { sent: boolean; reason?: string };

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Client = any;

const ADVISOR_TRIGGERS = ["ai-strategy-session", "advisor", "contact"];

export type LeadTemplate = "advisor-confirmation" | "waitlist-confirmation";

export function confirmationTemplate(triggerCase: string): LeadTemplate {
  const value = triggerCase.toLowerCase();
  return ADVISOR_TRIGGERS.some((t) => value.includes(t))
    ? "advisor-confirmation"
    : "waitlist-confirmation";
}

/** Loads the scaffolded template sender when the email domain is configured. */
async function loadSender(): Promise<
  | ((
      template: string,
      to: string,
      options: { templateData: Record<string, unknown>; idempotencyKey: string },
    ) => Promise<{ sent: boolean; reason?: string }>)
  | null
> {
  try {
    const mod = (await import("../email-templates/send-email")) as {
      sendTemplateEmail?: (
        template: string,
        to: string,
        options: { templateData: Record<string, unknown>; idempotencyKey: string },
      ) => Promise<{ sent: boolean; reason?: string }>;
    };
    return mod.sendTemplateEmail ?? null;
  } catch {
    return null;
  }
}

export async function deliverLeadConfirmation(
  input: LeadConfirmationInput,
): Promise<LeadConfirmationResult> {
  const template = confirmationTemplate(input.triggerCase);
  const send = await loadSender();
  if (!send) return { sent: false, reason: "email_sender_not_configured" };
  try {
    const result = await send(template, input.email, {
      templateData: {
        name: input.fullName,
        referenceId: input.referenceId,
        interestArea: input.interestArea ?? null,
      },
      idempotencyKey: `${template}-${input.referenceId}`,
      ...(input.idempotencyKey ? { idempotencyKey: input.idempotencyKey } : {}),
    });
    return result.sent ? { sent: true } : { sent: false, reason: result.reason ?? "not_sent" };
  } catch (error) {
    // A mail-side failure (unverified domain, rate limit) must not fail the
    // capture: the lead is already stored and the reference code is shown.
    console.warn("[usecasex:leads] confirmation email failed", {
      template,
      reason: error instanceof Error ? error.message : "unknown",
    });
    return { sent: false, reason: "delivery_failed" };
  }
}

/**
 * Persists the outcome of one delivery attempt on the lead and appends it to
 * the lead's timeline, scheduling the next retry with capped backoff.
 */
export async function recordDeliveryOutcome(
  supabase: Client,
  input: {
    leadId: string;
    attempts: number;
    result: LeadConfirmationResult;
    actorId?: string | null;
    actorLabel?: string | null;
    correlationId?: string | null;
  },
): Promise<void> {
  const { nextRetryAt, MAX_DELIVERY_ATTEMPTS } = await import("./leads.model");
  const now = new Date();
  const suppressed = input.result.reason === "recipient_suppressed";
  const status = input.result.sent
    ? "sent"
    : suppressed
      ? "suppressed"
      : input.attempts >= MAX_DELIVERY_ATTEMPTS
        ? "failed"
        : "pending";

  const { error } = await supabase
    .from("lead_captures")
    .update({
      confirmation_status: status,
      confirmation_attempts: input.attempts,
      confirmation_last_attempt_at: now.toISOString(),
      confirmation_sent_at: input.result.sent ? now.toISOString() : null,
      confirmation_next_retry_at: status === "pending" ? nextRetryAt(input.attempts, now) : null,
      confirmation_last_error: input.result.sent ? null : (input.result.reason ?? "not_sent"),
    })
    .eq("id", input.leadId);
  if (error) console.warn("[usecasex:leads] delivery status write failed", error.message);

  const { recordLeadEvents } = await import("./leads.server");
  await recordLeadEvents(supabase, [
    {
      lead_id: input.leadId,
      event_type: "email_attempt",
      from_status: null,
      to_status: status,
      actor_id: input.actorId ?? null,
      actor_label: input.actorLabel ?? "system",
      detail: input.result.sent
        ? `Confirmation email sent (attempt ${input.attempts})`
        : `Attempt ${input.attempts} failed: ${input.result.reason ?? "not_sent"}`,
      correlation_id: input.correlationId ?? null,
    },
  ]);
}

/** How long after capture the visitor's own browser may trigger the first email. */
export const FIRST_CONFIRMATION_WINDOW_MS = 15 * 60 * 1000;

/** Escapes LIKE wildcards so an email is matched literally (case-insensitive). */
export function literalLikePattern(value: string): string {
  return value.replace(/[\\%_]/g, (ch) => `\\${ch}`);
}

export interface ClaimedLead {
  id: string;
  fullName: string;
  email: string;
  referenceId: string;
  triggerCase: string;
  interestArea: string | null;
}

/**
 * Atomically claims the first confirmation attempt for a just-captured lead.
 * Succeeds once per lead and only shortly after capture; returns null for an
 * unknown lead, an older lead, or one whose first attempt was already claimed.
 * The returned details come from the stored row, never from the caller.
 */
export async function claimFirstLeadConfirmation(
  supabase: Client,
  input: { referenceId: string; email: string; now?: Date },
): Promise<ClaimedLead | null> {
  const now = input.now ?? new Date();
  const { data, error } = await supabase
    .from("lead_captures")
    .update({
      confirmation_attempts: 1,
      confirmation_last_attempt_at: now.toISOString(),
    })
    .eq("reference_id", input.referenceId)
    .ilike("email", literalLikePattern(input.email))
    .eq("confirmation_attempts", 0)
    .gte("created_at", new Date(now.getTime() - FIRST_CONFIRMATION_WINDOW_MS).toISOString())
    .select("id, full_name, email, reference_id, cta, interest_area");
  if (error) {
    console.warn("[usecasex:leads] confirmation claim failed", error.message);
    return null;
  }
  const row = (data ?? [])[0] as
    | {
        id: string;
        full_name: string;
        email: string;
        reference_id: string;
        cta: string | null;
        interest_area: string | null;
      }
    | undefined;
  if (!row) return null;
  return {
    id: row.id,
    fullName: row.full_name,
    email: row.email,
    referenceId: row.reference_id,
    triggerCase: row.cta ?? "",
    interestArea: row.interest_area,
  };
}
