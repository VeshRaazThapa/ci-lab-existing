# Trail reports

- Read `docs/ARCHITECTURE.md` first. Commands are in `README.md`.
- Base branch: `develop`. Releases go from `develop` to `main`.
- Never edit a migration that is already on `develop`; add a new one.

## Operations

| Area | Run | Test |
|---|---|---|
| `apps/api` | `uv sync`, then `uv run uvicorn trail_api.main:app --port 8000` | `uv run ruff check .`, `uv run ruff format --check .`, `uv run mypy`, `uv run pytest --cov --cov-fail-under=90` |
| `apps/web` | `npm ci`, then `npm run dev`; it forwards `/api` to port 8000 | `npm run lint`, `npm run typecheck`, `npm test`, `npm run build` |
| `e2e` | - | `npm ci`, `npx playwright install chromium`, `npm test`; it starts the API and the web app itself |

- The full API test run takes minutes: 64 route-planner tests use 19 waypoints each.
- API image: `docker build --tag trail-api:ci apps/api`, then `./scripts/smoke_image.sh trail-api:ci`
  from the repo root. It needs port 8000 free.
- Environment variables: none. Services: none; data is in memory. Nothing runs the migrations.
- Deploy: there is no server. A push to `main` runs all API and web tests, then builds the API
  image and checks that it answers. The image is not published.
- CI: a pull request into `develop` runs the tests related to its changes; drafts run only the repo
  checks. A release pull request runs everything except browser tests. After a merge into `develop`:
  lint, types, web tests, all API tests with the 90% check, and the browser tests. Every night at
  20:30 UTC, and by hand (`gh workflow run e2e.yml`): all browser tests. A failed `ci-gate` blocks the merge.
  Details: `docs/ARCHITECTURE.md`, section 5.
- **CI folders:** a new top-level folder starts every area's CI. If only one area needs it, add it
  to `scripts/changed_areas.sh` and its tests. Invoke `ci-pipeline-design` before editing a
  workflow.
