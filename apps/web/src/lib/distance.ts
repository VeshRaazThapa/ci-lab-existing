const KM_PER_MILE = 1.609344;

export function formatDistance(km: number, unit: "km" | "mi"): string {
  const value = unit === "km" ? km : km / KM_PER_MILE;
  return `${value.toFixed(value >= 100 ? 0 : 1)} ${unit}`;
}
