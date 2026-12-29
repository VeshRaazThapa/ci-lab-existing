# Trail reports

Walkers report the condition of a trail; the app scores each trail and plans the shortest loop
through its waypoints. A sample project.

| Folder | What it is | Commands |
|---|---|---|
| `apps/api` | FastAPI service | `uv sync`, `uv run ruff check .`, `uv run mypy`, `uv run pytest --cov --cov-fail-under=90` |
| `apps/web` | React app | `npm ci`, `npm run lint`, `npm run typecheck`, `npm test`, `npm run build` |
| `e2e` | Playwright tests | `npm ci`, `npx playwright install chromium`, `npm test` |
| `scripts` | Repo checks | `./scripts/check_docs.sh` and the others |

Work goes into `develop` through pull requests. A release is a pull request from `develop` into
`main`. How it is built: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Anyone can report a trail; there are no accounts (before).

Anyone can report a trail; there are no accounts (after).
