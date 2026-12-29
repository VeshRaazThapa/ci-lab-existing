"""A walker's report on a trail, and the score a trail gets from its reports."""

from dataclasses import dataclass

MAX_NOTE_LENGTH = 500
CONDITIONS = {"clear": 5, "muddy": 3, "icy": 2, "blocked": 0}


@dataclass(frozen=True)
class Report:
    trail: str
    condition: str
    note: str = ""

    def __post_init__(self) -> None:
        if self.condition not in CONDITIONS:
            raise ValueError(f"unknown condition: {self.condition}")
        if len(self.note) > MAX_NOTE_LENGTH:
            raise ValueError(f"note is longer than {MAX_NOTE_LENGTH} characters")
        if self.note.isspace():
            object.__setattr__(self, "note", "")  # the dataclass is frozen


def score(reports: list[Report]) -> float | None:
    """The mean of the last five reports, or None without any. One blocked report means 0."""
    recent = reports[-5:]
    if not recent:
        return None
    if any(report.condition == "blocked" for report in recent):
        return 0.0
    return round(sum(CONDITIONS[report.condition] for report in recent) / len(recent), 1)
