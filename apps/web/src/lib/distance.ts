const KM_PER_MILE = 1.609344;

export function formatDistance(km: number, unit: "km" | "mi"): string {
  const value = unit === "km" ? km : km / KM_PER_MILE;
  return `${value.toFixed(1)} ${unit}`;
}
