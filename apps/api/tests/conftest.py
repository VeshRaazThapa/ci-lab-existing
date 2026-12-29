"""CI splits each group of API tests into two parallel jobs (scripts/run_api_tests.sh)."""

import os
import zlib


def half_of(nodeid: str, seed: int | None) -> int:
    """Which half a test is in. It depends on the test alone, so adding one moves no other."""
    return (zlib.crc32(nodeid.encode()) if seed is None else seed) % 2 + 1


def pytest_collection_modifyitems(config, items):
    half = os.environ.get("TEST_HALF")
    if not half:
        return
    kept, dropped = [], []
    for item in items:
        # A parametrized test goes by its position in the list, so seeds alternate.
        callspec = getattr(item, "callspec", None)
        seed = sum(callspec.indices.values()) if callspec else None
        (kept if half_of(item.nodeid, seed) == int(half) else dropped).append(item)
    items[:] = kept
    config.hook.pytest_deselected(items=dropped)
