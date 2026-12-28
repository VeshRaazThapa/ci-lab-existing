"""The web form refuses a note at the same length as the API."""

import json
from pathlib import Path

from trail_api.reports import CONDITIONS, MAX_NOTE_LENGTH

ROOT = Path(__file__).resolve().parents[3]
LIMITS = json.loads((ROOT / "apps/web/src/lib/reportLimits.json").read_text())


def test_the_note_length_matches():
    assert LIMITS["maxNoteLength"] == MAX_NOTE_LENGTH


def test_the_conditions_match():
    assert LIMITS["conditions"] == list(CONDITIONS)
