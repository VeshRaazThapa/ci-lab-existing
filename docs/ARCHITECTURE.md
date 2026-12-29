---
status: done
mode: existing-code
---
# Architecture: trail reports

## 1. Introduction
Walkers report trail conditions. The app scores trails and plans loops. This document describes
the system as built; it is a sample project (`README.md`).

In scope today: trails, condition reports, a score per trail, and the length of the shortest loop
through a set of waypoints. Not built: accounts, stored data, a hosted server.

## 2. Problem
Trail conditions are spread over chat groups, so walkers find out about a blocked path on site.

Business requirements: not recorded.

## 3. Solution approach
A small web app and one API. No accounts yet: anyone can report. The API is complete for the
scope above, but keeps its data in memory. The web app is a first screen: it checks a report and
does not send it yet.

- **Score**: the mean of a trail's last five reports, on a scale of 0 to 5. One blocked report
  among those five makes the score 0. A trail without reports has no score
  (`apps/api/trail_api/reports.py`).
- **Loop**: an exact shortest loop (Held-Karp), not an estimate. Its time and memory roughly double
  with each waypoint, so the API takes at most 19 (`apps/api/trail_api/route_planner.py`).
  One 19-waypoint request keeps a CPU core busy for seconds.

## 4. System architecture
There is one kind of actor, an anonymous walker, who can do everything the API offers: add a
trail, report on it, read its score and plan a loop.

### Components
The web app has a route to the API, but no screen uses it yet.

```mermaid
flowchart LR
  walker([Walker])
  subgraph web[Web app, apps/web]
    form[Report form]
    proxy[Vite proxy, /api]
  end
  subgraph api[API, apps/api]
    routes[HTTP routes]
    rules[Reports, slugs, route planner]
    store[(In-memory store)]
  end
  walker -->|fills in| form
  walker -->|requests /api on| proxy
  proxy -->|forwards HTTP to| routes
  routes -->|validates and computes with| rules
  routes -->|reads and writes| store
```

- **Report form**: checks the condition and the note length in the browser. `main.tsx` passes it
  a submit handler that does nothing, so a valid report goes nowhere. The trail is fixed to
  `ridge-walk`.
- **Vite proxy**: forwards `/api/*` to port 8000 without the prefix. It exists only in the Vite
  dev and preview servers; nothing serves the built web app in production.
- **HTTP routes** (`main.py`): the only entry point of the API. They turn a broken rule into
  422 and an unknown trail into 404.
- **In-memory store** (`store.py`): the only owner of trails and reports. Each process has its
  own, and a restart empties it.

Not used by the running app, and kept on purpose: `ScoreBadge` and `formatDistance` in the web app
are unfinished work for later screens. `greedy_loop` in the API is a check for the planner's tests.

### Where things live
| Component | Path | Responsibility |
|---|---|---|
| API | `apps/api/trail_api` | Trails, reports, scores, loop planning |
| Migrations | `apps/api/migrations` | The planned PostgreSQL tables; nothing runs them yet |
| Web app | `apps/web` | Report form; a score display that no screen shows yet |
| Browser tests | `e2e` | The web app and the API together |
| Repo checks | `scripts` | Secrets, migrations, links, whitespace, changed areas, image smoke test |
| CI and release | `.github` | Workflows and their shared setup step |

## 5. Stack
Versions are those in the lock files.

| Layer | Choice | Why |
|---|---|---|
| API | Python 3.13, FastAPI 0.169, uvicorn 0.58, managed with uv | small and quick to build, typed |
| Web | React 19, Vite 8, TypeScript 5.9, Node 24 | small and quick to build |
| Data | In memory; PostgreSQL planned, no date or version chosen | reason not recorded |
| Tests | pytest 9, Vitest 5, Playwright 1.66 | one per level |
| Package | Docker image of the API (`python:3.13-slim`) | not recorded |

**Decisions**
- [The API uses Python with FastAPI, and the web app uses React](decisions/2026-12-29-fastapi-and-react.md)
- [Data stays in memory for now, and PostgreSQL will replace it](decisions/2026-12-29-postgresql-later.md)

**CI** (as it is today)
- Provider: GitHub Actions, on GitHub-hosted runners except the nightly run. The repo is public,
  so standard hosted runners are free.
- When: `ci.yml` runs on every pull request into `develop` or `main`, drafts included, and on
  every push to those branches.
- What: `scripts/changed_areas.sh` sorts the changed files into API and web. A change to either
  runs lint, types and the full unit tests of both; the web build and the API image run only for
  their own area. Docs-only changes skip all of these. Every pull request also runs the secret,
  migration, link and whitespace checks.
- Time (runs up to 2026-12-28): 8 to 15 minutes for a pull request that runs the tests, about
  17 seconds for a docs-only one. Nearly all of it is `api-tests`, mostly 64 route-planner tests
  at 19 waypoints, run one after another.
- Coverage: the API must stay at 90% or more, checked in `api-tests`. The web app has no gate.
- Merging: `ci-gate` is a required check on `develop` and `main`. A branch need not be up to date.
- Pull requests into `main` get the same checks as those into `develop`, by changed area.
- Pull requests into other branches, such as epic branches, run no CI.
- Permissions: `ci.yml` asks for `write-all`, though its jobs only read. Its `changes` job also puts
  the pull request title straight into a shell command, so a crafted title can run code there. For
  a branch in this repo, that code gets a token with write access.
- Browser tests: only in `nightly.yml`, daily at 20:30 UTC, on a self-hosted runner labelled
  `trail-nightly`. No such runner is registered, so they have never run in CI. Nothing reports
  a failure beyond the workflow run itself.
- Release: a push to `main` starts `deploy.yml`, which runs the API and web tests in full, then
  builds the API image and checks that it answers. The image is not published, and there is no
  server.

**CI decisions** (2026-12-29). The list above stays true until the workflows change.
- Drafts: lint, type and unit checks run only when a pull request is ready for review. Not built yet.
- Unit tests: a pull request runs only the tests related to its changed files. All tests run before
  a release. Not built yet: today a pull request runs all of them.
- Slow API tests: they stay on GitHub-hosted runners, split across parallel jobs. Not built yet.
- Coverage: after a merge into `develop`, all API tests and the 90% check run. They no longer run
  on every pull request, so a drop shows only after the merge. Not built yet.
- Pull requests into `main`: every check of both areas runs, without browser tests. Not built yet.
- Browser tests: they run after a merge into `develop`, only for the areas that changed. Not built yet.
- Nightly run: none. `nightly.yml` is to be removed. Not done yet.
- Gap that follows: no planned run always covers all browser tests. Runs after a merge cover only the
  changed areas, and pull requests into `main` skip browser tests.
- Pull requests into epic branches run no CI. This is how it works today.
- Deploys: set up later, after a server is chosen. Releases work as today until then.
- Security: the permissions and the pull request title in `ci.yml` are fixed together with these
  CI changes, not separately. Not built yet.
- Merging: failed checks keep blocking a merge into `develop`. This is how it works today.

## 6. Data model
A trail has many reports. A report belongs to one trail and never changes.

```mermaid
erDiagram
  TRAIL ||--o{ REPORT : "has"
  TRAIL {
    text slug PK
    text name
  }
  REPORT {
    text trail FK
    text condition
    text note
  }
```

The slug is made from the name, so two names with the same slug count as the same trail.
"Last five reports" depends on the order in which reports arrive. The store keeps that order in a
list; in the planned tables only the growing `id` holds it, as there is no time column.
The planned tables don't enforce the conditions or the note length; only the API does.

## 7. Integrations and boundaries
- No external services, environment variables or secrets.
- No authentication and no rate limit on any endpoint.
- **Before the first server**: the app does not go on a server until loop requests have a limit.
  `POST /loops` is public, and one request can hold a CPU core for seconds. No limit is built yet.

**Invariants**: no change may break these.
- **INV-1**: the API checks every report itself, whatever the form did (`Report` in `reports.py`).
  Test: send an unknown condition, or a note over 500 characters, to the API and expect 422.
- **INV-2**: the web form and the API share the same limits: notes of at most 500 characters, and
  the conditions clear, muddy, icy and blocked. Each holds its own copy.
  Test: `apps/api/tests/test_client_limits.py` fails when they differ.
- **INV-3**: a report always belongs to an existing trail (`Store.add_report`).
  Test: report on an unknown trail and expect 404 (`test_api.py`).
- **INV-4**: a trail's slug is unique (`Store.add_trail`).
  Test: add two names with the same slug and expect 422 (`test_api.py`).
- **INV-5**: a migration that is on `develop` never changes; add a new one (`CLAUDE.md`).
  Test: `scripts/check_migrations.sh merged <base>`, which runs on every pull request.

**Current behaviour**, which a later change may alter:
- One blocked report among the last five makes the score 0 (`score` in `reports.py`).
- A loop has at most 19 waypoints (`MAX_WAYPOINTS`).

## 8. Features
None planned: `docs/specs/` has no stubs. What exists is described in section 4.

## 9. Open questions
The project owner accepted these as open on 2026-12-29 and decides each of them; no dates are set.

- When PostgreSQL replaces the in-memory store, and which version.
- Known risk, open until the CI changes are made: `ci.yml` runs the pull request title as part of a
  shell command, with a token that can write (section 5).
