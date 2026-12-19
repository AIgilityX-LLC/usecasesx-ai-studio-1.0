/**
 * The anonymous confirmation action may only claim the first attempt for a
 * just-captured lead, and takes every detail from the stored row.
 */
import { describe, expect, test } from "bun:test";

import {
  FIRST_CONFIRMATION_WINDOW_MS,
  claimFirstLeadConfirmation,
  literalLikePattern,
} from "@/lib/leads/lead-confirmation.server";

function fakeClient(rows: unknown[]) {
  const calls: Array<[string, ...unknown[]]> = [];
  const builder: Record<string, unknown> = {};
  for (const m of ["from", "update", "eq", "ilike", "gte"]) {
    builder[m] = (...args: unknown[]) => {
      calls.push([m, ...args]);
      return builder;
    };
  }
  builder["select"] = async () => ({ data: rows, error: null });
  return { client: builder, calls };
}

describe("claimFirstLeadConfirmation", () => {
  const now = new Date("2026-12-19T10:00:00.000Z");

  test("only claims unattempted leads captured within the window", async () => {
    const { client, calls } = fakeClient([]);
    const out = await claimFirstLeadConfirmation(client, {
      referenceId: "UCX-0123ABCD",
      email: "a_b%c@example.com",
      now,
    });
    expect(out).toBeNull();
    expect(calls).toContainEqual(["eq", "reference_id", "UCX-0123ABCD"]);
    expect(calls).toContainEqual(["eq", "confirmation_attempts", 0]);
    expect(calls).toContainEqual(["ilike", "email", "a\\_b\\%c@example.com"]);
    expect(calls).toContainEqual([
      "gte",
      "created_at",
      new Date(now.getTime() - FIRST_CONFIRMATION_WINDOW_MS).toISOString(),
    ]);
  });

  test("returns the stored lead details, not the caller's", async () => {
    const { client } = fakeClient([
      {
        id: "lead-1",
        full_name: "Stored Name",
        email: "Stored@Example.com",
        reference_id: "UCX-0123ABCD",
        cta: "founding-member",
        interest_area: null,
      },
    ]);
    const out = await claimFirstLeadConfirmation(client, {
      referenceId: "UCX-0123ABCD",
      email: "stored@example.com",
      now,
    });
    expect(out).toEqual({
      id: "lead-1",
      fullName: "Stored Name",
      email: "Stored@Example.com",
      referenceId: "UCX-0123ABCD",
      triggerCase: "founding-member",
      interestArea: null,
    });
  });

  test("wildcards in an email are matched literally", () => {
    expect(literalLikePattern("%@x.com")).toBe("\\%@x.com");
  });
});
