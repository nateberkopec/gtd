import type { ExtensionContext } from "@earendil-works/pi-coding-agent";

const INTERVAL_MS = 500;
const INPUT_CHECK_MS = 50;

export function createSweepTicker(
  advance: (ctx: ExtensionContext) => void,
  typingChanged: (paused: boolean, ctx: ExtensionContext) => void,
) {
  let ticker: ReturnType<typeof setInterval> | undefined;

  function stop(): void {
    if (ticker) clearInterval(ticker);
    ticker = undefined;
  }

  return {
    stop,
    start(ctx: ExtensionContext): void {
      stop();
      let typingPaused = ctx.ui.getEditorText().length > 0;
      let nextAdvance = Date.now() + INTERVAL_MS;
      typingChanged(typingPaused, ctx);
      ticker = setInterval(() => {
        const hasText = ctx.ui.getEditorText().length > 0;
        if (hasText !== typingPaused) {
          typingPaused = hasText;
          nextAdvance = Date.now() + INTERVAL_MS;
          typingChanged(typingPaused, ctx);
        }
        if (typingPaused || Date.now() < nextAdvance) return;
        nextAdvance = Date.now() + INTERVAL_MS;
        advance(ctx);
      }, INPUT_CHECK_MS);
    },
  };
}
