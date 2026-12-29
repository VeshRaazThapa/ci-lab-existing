---
date: 2026-12-29
status: accepted
bead: tr-sta
---
# Related tests come from testmon and vitest, and untested drafts fail the gate

**Context** — Pull requests waited on the whole API test run, mostly slow route-planner tests. The
CI decisions in `docs/ARCHITECTURE.md`, section 5, ask for related tests only, parallel jobs and no
code checks on drafts.

**Decision** — The API uses `pytest-testmon` and the web app `vitest --changed`.
`scripts/changed_areas.sh` asks for a full suite when a changed file can't be traced. The API tests
run in six jobs, three groups of files split in half by test, each with its own testmon record. `test_client_limits.py` also
runs without testmon. `ci-gate` fails on a draft that
changes API or web code.

**Rejected alternatives** — Running every API test on each pull request, split across jobs: it
drops the related-tests choice. A green `ci-gate` on drafts: an
untested draft would look tested, and whether that result would still count just after "Ready for
review" has not been tried.

**Consequences** — A test that reads a file as data needs a rule in `changed_areas.sh`, as
`reportLimits.json` and the example reports have. A test that only compares imported values, without
running code in their module, must be added to the always-run line in `run_api_tests.sh`. Without a testmon record every test runs. New test files join the
`rest` group, so the jobs can drift out of balance. The halves are picked by a hook in
`tests/conftest.py`, from the test alone: picking by position across files moved tests to a half whose
testmon record lacked them, and `--deselect` matches names by prefix. Drafts that change code show a failed check.
