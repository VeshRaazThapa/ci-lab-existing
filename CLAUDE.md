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
- CI today: every pull request into `develop` or `main`, drafts included. A failed `ci-gate`
  blocks the merge.
- CI decided but not built yet: skip drafts, run only related tests on pull requests, and run browser
  tests after a merge. The full list is in `docs/ARCHITECTURE.md`, section 5.
