import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const triggerFiles = [
  "mindsweep-personal.md",
  "mindsweep-professional.md",
].map((name) => fileURLToPath(new URL(`../../../user-context/${name}`, import.meta.url)));

export function loadTriggers(): string[] {
  const triggers = triggerFiles.flatMap((path) => {
    if (!existsSync(path)) {
      throw new Error(`Missing mind-sweep configuration: ${path}. Create it from its matching .example.md; see user-context/README.md.`);
    }
    return readFileSync(path, "utf8")
      .split("\n")
      .filter((line) => line.trim().length > 0 && !line.trimStart().startsWith("#"));
  });
  if (triggers.length === 0) throw new Error("Mind-sweep trigger files contain no prompts. Configure user-context/mindsweep-*.md.");
  return triggers;
}
