import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { freshState, STATE_TYPE, summary, type MindsweepState } from "./state";
import { loadTriggers } from "./triggers";
import { createSweepTicker } from "./ticker";
import { createSweepView } from "./view";

export function createMindsweep(pi: ExtensionAPI) {
  let state = freshState();
  let triggers: string[] = [];
  let typingPaused = false;
  const view = createSweepView(() => ({ state, triggers, typingPaused }));
  const ticker = createSweepTicker(
    (ctx) => {
      if (state.index < triggers.length - 1) {
        state.index += 1;
        if (state.index % 10 === 0) persist();
        view.refresh(ctx);
      } else {
        pi.sendUserMessage(summary(finish(ctx)));
      }
    },
    (paused, ctx) => {
      typingPaused = paused;
      view.refresh(ctx);
    },
  );

  function persist(): void {
    pi.appendEntry(STATE_TYPE, { ...state, captures: [...state.captures] });
  }

  function startTicker(ctx: ExtensionContext): void {
    ticker.stop();
    if (state.active && state.running) ticker.start(ctx);
  }

  function finish(ctx: ExtensionContext): string[] {
    if (!state.active) throw new Error("No mind sweep is active.");
    const captures = [...state.captures];
    ticker.stop();
    state = freshState();
    typingPaused = false;
    persist();
    view.hide(ctx);
    return captures;
  }

  return {
    get state(): MindsweepState { return state; },
    get triggerCount(): number {
      if (triggers.length === 0) triggers = loadTriggers();
      return triggers.length;
    },
    finish,
    start(ctx: ExtensionContext): void {
      if (ctx.mode !== "tui") throw new Error("Mind sweep requires Pi's interactive TUI.");
      if (state.active) throw new Error("A mind sweep is already active.");
      triggers = loadTriggers();
      state = { active: true, running: true, index: 0, captures: [] };
      persist();
      view.show(ctx);
      view.refresh(ctx);
      startTicker(ctx);
    },
    pause(ctx: ExtensionContext): void {
      if (!state.active) throw new Error("No mind sweep is active.");
      state.running = false;
      ticker.stop();
      persist();
      view.refresh(ctx);
    },
    resume(ctx: ExtensionContext): void {
      if (!state.active) throw new Error("No mind sweep is active.");
      state.running = true;
      persist();
      view.refresh(ctx);
      startTicker(ctx);
    },
    capture(text: string, ctx: ExtensionContext): void {
      state.captures.push(text);
      persist();
      view.refresh(ctx);
      ctx.ui.setEditorText("");
    },
    restore(ctx: ExtensionContext): void {
      const saved = ctx.sessionManager.getBranch()
        .filter((entry) => entry.type === "custom" && entry.customType === STATE_TYPE)
        .pop() as { data?: MindsweepState } | undefined;
      state = saved?.data ? { ...saved.data, captures: [...saved.data.captures] } : freshState();
      if (!state.active) return;
      triggers = loadTriggers();
      view.show(ctx);
      view.refresh(ctx);
      startTicker(ctx);
    },
    shutdown(ctx: ExtensionContext): void {
      if (state.active) persist();
      ticker.stop();
      view.hide(ctx);
    },
  };
}
