import { expect, it } from "vitest";

import { formatDistance } from "../src/lib/distance";

it("formats kilometres and miles", () => {
  expect(formatDistance(5, "km")).toBe("5.0 km");
  expect(formatDistance(16.09344, "mi")).toBe("10.0 mi");
});
