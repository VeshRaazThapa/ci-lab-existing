---
date: 2026-12-29
status: accepted
bead: -
---
# The API uses Python with FastAPI, and the web app uses React

The choice was made before this record. The date is when the project owner confirmed the reason.

**Context** — Trail reports needed one API and one small web app.

**Decision** — FastAPI for the API and React for the web app, because they are small, quick to
build with, and check data types.

**Rejected alternatives** — not recorded.

**Consequences** — The web app and the API are in different languages, so each keeps its own copy
of the report limits. INV-2 keeps the copies equal.
