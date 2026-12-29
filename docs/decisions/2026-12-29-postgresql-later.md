---
date: 2026-12-29
status: accepted
bead: -
---
# Data stays in memory for now, and PostgreSQL will replace it

The date is when the project owner confirmed the plan.

**Context** — The API keeps trails and reports in memory. The migrations in `apps/api/migrations`
define PostgreSQL tables that nothing uses yet.

**Decision** — PostgreSQL is the planned database. No date or version is chosen. Data stays in
memory until the change is planned.

**Rejected alternatives** — Keeping data in memory for good was offered and not chosen; no reason
was recorded.

**Consequences** — Until the change, a restart empties the store and each API process has its own
data. The planned tables don't check the conditions or the note length, so INV-1 depends on the API.
