import { healthResponseSchema } from "@stackbase/shared";
import { describe, expect, it } from "vitest";

describe("healthResponseSchema", () => {
  it("acepta un payload válido", () => {
    const result = healthResponseSchema.safeParse({ status: "ok", uptime: 1.5 });
    expect(result.success).toBe(true);
  });

  it("rechaza un payload inválido", () => {
    const result = healthResponseSchema.safeParse({ status: "down", uptime: "x" });
    expect(result.success).toBe(false);
  });
});
