import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

export function loadTriggers(): string[] {
  return readFileSync(fileURLToPath(new URL("./triggers.txt", import.meta.url)), "utf8")
    .split("\n")
    .filter((line) => line.trim().length > 0);
}
