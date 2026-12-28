import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, expect, it } from "vitest";

import { ScoreBadge } from "../src/components/ScoreBadge";

afterEach(cleanup);

it.each([
  [null, "No reports yet"],
  [0, "Blocked"],
  [3.5, "3.5 of 5"],
])("shows %s as %s", (score, text) => {
  render(<ScoreBadge score={score} />);
  expect(screen.getByText(text)).toBeTruthy();
});
