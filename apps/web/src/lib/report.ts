import limits from "./reportLimits.json";

export interface Report {
  trail: string;
  condition: string;
  note: string;
}

export function reportError(report: Report): string | null {
  if (!limits.conditions.includes(report.condition)) return "Choose a condition";
  if (report.note.length > limits.maxNoteLength) {
    return `Keep the note under ${limits.maxNoteLength} characters`;
  }
  return null;
}
