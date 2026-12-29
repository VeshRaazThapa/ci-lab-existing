import json
from pathlib import Path

import pytest

from trail_api.reports import MAX_NOTE_LENGTH, Report, score

EXAMPLES = json.loads((Path(__file__).parent / "fixtures" / "reports.json").read_text())


def reports(*conditions: str) -> list[Report]:
    return [Report("ridge-walk", condition) for condition in conditions]


@pytest.mark.parametrize("example", EXAMPLES)
def test_the_examples_are_valid(example):
    assert Report(**example).trail == example["trail"]


def test_no_reports_means_no_score():
    assert score([]) is None


def test_the_score_is_the_mean():
    assert score(reports("clear", "muddy")) == 4.0


def test_a_blocked_report_means_zero():
    assert score(reports("clear", "blocked", "clear")) == 0.0


def test_only_the_last_five_count():
    assert score(reports("blocked", *["clear"] * 5)) == 5.0


def test_an_unknown_condition_is_refused():
    with pytest.raises(ValueError, match="unknown condition"):
        Report("ridge-walk", "sunny")


def test_a_long_note_is_refused():
    with pytest.raises(ValueError, match="longer than"):
        Report("ridge-walk", "clear", "x" * (MAX_NOTE_LENGTH + 1))


@pytest.mark.parametrize("note", ["   ", " \t\n"])
def test_a_blank_note_is_stored_empty(note):
    assert Report("ridge-walk", "clear", note).note == ""


def test_a_note_with_text_keeps_its_spaces():
    note = "  ice by the bridge  "
    assert Report("ridge-walk", "icy", note).note == note


def test_a_long_blank_note_is_refused():
    with pytest.raises(ValueError, match="longer than"):
        Report("ridge-walk", "clear", " " * (MAX_NOTE_LENGTH + 1))
