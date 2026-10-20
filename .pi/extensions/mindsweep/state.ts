export const STATE_TYPE = "mindsweep-state";

export interface MindsweepState {
  active: boolean;
  running: boolean;
  index: number;
  captures: string[];
}

export interface MindsweepSnapshot {
  state: MindsweepState;
  triggers: string[];
  typingPaused: boolean;
}

export function freshState(): MindsweepState {
  return { active: false, running: false, index: 0, captures: [] };
}

export function summary(captures: string[]): string {
  if (captures.length === 0) return "Mind sweep complete. No new items captured.";
  return `Mind sweep complete. Captured:\n${captures.map((capture) => `- ${capture}`).join("\n")}`;
}
