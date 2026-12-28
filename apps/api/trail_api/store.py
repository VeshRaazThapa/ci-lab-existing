"""In-memory store. The migrations describe the tables that will replace it."""

from dataclasses import dataclass, field

from trail_api.reports import Report


@dataclass
class Store:
    trails: dict[str, str] = field(default_factory=dict)
    reports: list[Report] = field(default_factory=list)

    def add_trail(self, slug: str, name: str) -> None:
        if slug in self.trails:
            raise ValueError(f"trail {slug} already exists")
        self.trails[slug] = name

    def add_report(self, report: Report) -> None:
        if report.trail not in self.trails:
            raise KeyError(report.trail)
        self.reports.append(report)

    def reports_for(self, slug: str) -> list[Report]:
        return [report for report in self.reports if report.trail == slug]
