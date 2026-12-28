export function ScoreBadge({ score }: { score: number | null }) {
  if (score === null) return <span>No reports yet</span>;
  return <span>{score === 0 ? "Blocked" : `${score.toFixed(1)} of 5`}</span>;
}
