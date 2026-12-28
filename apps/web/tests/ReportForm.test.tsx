import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";

import { ReportForm } from "../src/components/ReportForm";

afterEach(cleanup);

it("asks for a condition before sending", () => {
  const onSubmit = vi.fn();
  render(<ReportForm onSubmit={onSubmit} />);
  fireEvent.click(screen.getByText("Send report"));
  expect(screen.getByRole("alert").textContent).toBe("Choose a condition");
  expect(onSubmit).not.toHaveBeenCalled();
});

it("sends a complete report", () => {
  const onSubmit = vi.fn();
  render(<ReportForm onSubmit={onSubmit} />);
  fireEvent.change(screen.getByLabelText("Condition"), { target: { value: "clear" } });
  fireEvent.click(screen.getByText("Send report"));
  expect(onSubmit).toHaveBeenCalledWith({ trail: "ridge-walk", condition: "clear", note: "" });
});
