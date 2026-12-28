import { expect, test } from "@playwright/test";

test("the form asks for a condition", async ({ page }) => {
  await page.goto("/");
  await page.getByRole("button", { name: "Send report" }).click();
  await expect(page.getByRole("alert")).toHaveText("Choose a condition");
});

test("the web app reaches the API", async ({ request }) => {
  const response = await request.get("/api/health");
  expect(await response.json()).toEqual({ status: "ok" });
});
