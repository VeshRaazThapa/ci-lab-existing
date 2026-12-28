import { readFileSync } from "node:fs";

import { describe, expect, it } from "vitest";

import { type Report, reportError } from "../src/lib/report";

// The API's own example reports: the form must accept each of them.
const examples: Report[] = JSON.parse(readFileSync("../api/tests/fixtures/reports.json", "utf8"));

describe("reportError", () => {
  it.each(examples)("accepts the API's example for $trail", (example) => {
    expect(reportError(example)).toBeNull();
  });

  it("refuses an unknown condition", () => {
    expect(reportError({ trail: "a", condition: "sunny", note: "" })).toBe("Choose a condition");
  });

  it("refuses a long note", () => {
    expect(reportError({ trail: "a", condition: "clear", note: "x".repeat(501) })).toContain("500");
  });
});
