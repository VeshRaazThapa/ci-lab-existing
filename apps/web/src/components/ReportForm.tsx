import { useState } from "react";

import { type Report, reportError } from "../lib/report";
import limits from "../lib/reportLimits.json";

export function ReportForm({ onSubmit }: { onSubmit: (report: Report) => void }) {
  const [report, setReport] = useState<Report>({ trail: "ridge-walk", condition: "", note: "" });
  const [error, setError] = useState<string | null>(null);

  function submit(event: React.FormEvent) {
    event.preventDefault();
    const problem = reportError(report);
    setError(problem);
    if (!problem) onSubmit(report);
  }

  return (
    <form onSubmit={submit}>
      <label>
        Condition
        <select
          value={report.condition}
          onChange={(event) => setReport({ ...report, condition: event.target.value })}
        >
          <option value="">Choose</option>
          {limits.conditions.map((condition) => (
            <option key={condition}>{condition}</option>
          ))}
        </select>
      </label>
      <label>
        Note
        <textarea
          value={report.note}
          onChange={(event) => setReport({ ...report, note: event.target.value })}
        />
      </label>
      {error && <p role="alert">{error}</p>}
      <button type="submit">Send report</button>
    </form>
  );
}
