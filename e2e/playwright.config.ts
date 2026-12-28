import { defineConfig } from "@playwright/test";

export default defineConfig({
  testDir: "tests",
  use: { baseURL: "http://localhost:4173" },
  webServer: [
    {
      command: "uv run uvicorn trail_api.main:app --port 8000",
      cwd: "../apps/api",
      url: "http://localhost:8000/health",
    },
    { command: "npm run build && npm run preview", cwd: "../apps/web", url: "http://localhost:4173" },
  ],
});
