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
- Provider: GitHub Actions, on GitHub-hosted runners. The repo is public, so standard hosted
  runners are free.
- When: `ci.yml` runs on every pull request into `develop` or `main`, and again when the pull
  request is edited, so that a change of base branch is checked. A new title or description repeats
  the run and cancels the earlier one, as a new push does. `cd-develop.yml` runs after a merge
  into `develop`. `deploy.yml` runs on a push to `main`. `e2e.yml` runs every night at 20:30 UTC on
  `develop`, the default branch, and can be started by hand.
- Areas: `scripts/changed_areas.sh` sorts the changed files into API and web and picks each area's
  suite. Docs-only and `.beads` changes run no area. Shared and unknown files run both.
- Pull requests into `develop`: lint and types for the whole area, the API image check, the web
  build, and the tests related to the changed files (`pytest-testmon`, `vitest --changed`). An
  area runs its full suite when a file changed that the selector can't trace: anything but its own
  source and test code, a removed file, `conftest.py` or `__init__.py`. A change to `reportLimits.json` or to the example
  reports (`apps/api/tests/fixtures/reports.json`) runs both areas in full, because a test of the
  other area reads it.
- `test_client_limits.py` runs on every API test run. It only compares imported constants, so
  `pytest-testmon` can't tell that it depends on them.
- Every pull request, drafts included: the secret, migration, link and whitespace checks, and the
  tests of `changed_areas.sh` and `run_api_tests.sh`.
- Drafts run nothing else. On a draft that changes API or web code, `ci-gate` fails until it is
  marked ready, so that an untested draft doesn't look tested.
- API tests run in six parallel jobs (`api-tests.yml`, `run_api_tests.sh`): the `greedy` and
  `order` route-planner files and the rest of the tests, each group split into two halves
  (`apps/api/tests/conftest.py`): a seeded test goes by its seed, any other by its name, so adding a
  test moves no other one. A change to a test file reruns that file's tests.
- `pytest-testmon`'s record of which code each test ran is saved after a merge into `develop`.
  Without a record (the first runs, or an expired cache) every test runs.
- Coverage: the API must stay at 95% or more, checked after a merge into `develop` that changes it
  and on pull requests into `main`. The web app has no gate.
- Pull requests into `main`: every check of both areas, full suites and coverage, whatever changed.
- After a merge into `develop`: lint and types of each changed area, the web tests if the web app or
  `e2e` changed, all API tests and the coverage check if the API changed, and the browser tests if
  any of those changed. A change to the API also checks the migration numbers. The API image
  check does not run there. Nothing reports a failure beyond the
  run itself.
- Nightly: `e2e.yml` runs every browser test, whatever changed, and no other tests.
  `cd-develop.yml` calls the same file after a merge. Nothing reports a failure beyond the run and
  GitHub's own notification. GitHub can start a scheduled run late, and turns schedules off in a
  public repo after 60 days without activity.
- Merging: `ci-gate` is a required check on `develop` and `main`. A branch need not be up to date.
- Pull requests into other branches, such as epic branches, run no CI.
- Permissions: read-only in every workflow.
- Release: a push to `main` starts `deploy.yml`, which runs the API and web tests in full, then
  builds the API image and checks that it answers. The image is not published, and there is no
  server.

**CI decisions** (2026-12-29), built the same day.
- Drafts: lint, type and unit checks run only when a pull request is ready for review. The web
  build and the API image check are skipped too; a draft runs only the secret, migration, link and
  whitespace checks, and the tests of `changed_areas.sh` and `run_api_tests.sh`.
- Unit tests: a pull request runs only the tests related to its changed files. All tests run before
  a release. The API uses `pytest-testmon` for this; the full suite runs for data files it can't
  trace and until `develop` has a first record.
- Slow API tests: they stay on GitHub-hosted runners, split across parallel jobs.
- Coverage: after a merge into `develop`, all API tests and the 95% check run. They do not run on
  every pull request, so a drop on a pull request into `develop` shows only after the merge.
- Coverage minimum (the project owner's decision): raised from 90% to 95%, checked in the same two
  places as before and not on every pull request. The total is compared to two decimals
  (`apps/api/pyproject.toml`), so 94.99% fails.
- Pull requests into `main`: every check of both areas runs, without browser tests.
- Browser tests: they run after a merge into `develop`, only for the areas that changed. Both tests
  run when API, web or `e2e` code changed, none for docs only; the tests are not tagged by area.
- Push to `main`: `ci.yml` no longer runs there. `deploy.yml` stays as it was.
- Nightly run (replaces the earlier "none" of the same day): every browser test runs each night on
  a GitHub-hosted runner. The time, 20:30 UTC, is the team lead's call, not the project owner's.
- Nightly failures (the project owner's decision): GitHub's own email only; no issue is opened.
  Two limits come with it: a failed night is easy to miss, and GitHub turns schedules off after 60
  days without repository activity.
- Gap that remains: pull requests into `main` skip browser tests, and the nightly run does not block
  a release.
- Pull requests into epic branches run no CI.
- Deploys: set up later, after a server is chosen. Releases work as before until then.
- Security: the permissions and the pull request title in `ci.yml` are fixed together with these
  CI changes, not separately.
- Merging: failed checks keep blocking a merge into `develop`.
- Edited pull requests (the project owner's decision): a new title or description repeats the pull
  request's checks, at the cost of one extra CI run per edit. The rulesets stay unchanged; `main`
  gets no required check of its own.
- API image after a merge (the project owner's decision): `cd-develop.yml` does not build or
  smoke-test the API image, because the pull request and the release already build it.
- Draft gate (the team lead's call, not the project owner's, who may reverse it): `ci-gate` fails on
  a draft that changes API or web code and says the code is untested. Docs-only drafts pass. It is
  there for visibility, and as a safeguard for a case not tried: whether a green draft result would
  still count just after "Ready for review".
- Six test jobs (the team lead's call, not the project owner's): each group of slow API tests is
  split in two by seed, to shorten the wait on pull requests. The test files stay as they are.
- Checks after a merge (the team lead's call, not the project owner's): lint, types and web tests
  run there for the changed areas, as the push run did before, so that two pull requests can't
  break `develop` together unnoticed.

**Decision records for CI**
- [Related tests come from testmon and vitest, and untested drafts fail the gate](decisions/2026-12-29-ci-test-selection.md)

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
