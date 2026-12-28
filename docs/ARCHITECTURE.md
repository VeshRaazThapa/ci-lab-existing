---
status: in-progress
mode: existing-code
---
# Architecture: trail reports

## 1. Introduction
Walkers report trail conditions. The app scores trails and plans loops.

## 2. Problem
Trail conditions are spread over chat groups, so walkers find out about a blocked path on site.

## 3. Solution approach
A small web app over one API. No accounts yet: anyone can report.

## 4. System architecture
The web app calls the API over HTTP. The API holds its data in memory; `apps/api/migrations`
describes the PostgreSQL tables that will replace that.

### Where things live
| Component | Path | Responsibility |
|---|---|---|
| API | `apps/api` | Trails, reports, scores, loop planning |
| Web app | `apps/web` | Report form and score display |
| Browser tests | `e2e` | The web app and the API together |
| Repo checks | `scripts` | Secrets, migrations, links, whitespace, changed areas |

## 5. Stack
| Layer | Choice | Why |
|---|---|---|
| API | Python 3.13, FastAPI | small service, typed |
| Web | React 19, Vite, TypeScript | static build |
| Tests | pytest, Vitest, Playwright | one per level |

**Decisions**
- None recorded yet.

**CI**
- Provider: GitHub Actions.
- Pull requests into `develop` and `main` run lint, types and unit tests in about 5 minutes.
- Pull requests into epic branches run no CI.

## 6. Data model
Trail (slug, name) has many reports (condition, note).

## 7. Integrations and boundaries
- No external services.
- The web form and the API refuse the same notes: 500 characters at most.
