import type { ExtensionContext } from "@earendil-works/pi-coding-agent";
import { truncateToWidth } from "@earendil-works/pi-tui";
import type { MindsweepSnapshot } from "./state";

const WIDGET_KEY = "mindsweep";
const STATUS_KEY = "mindsweep";
const WINDOW_SIZE = 5;

export function createSweepView(snapshot: () => MindsweepSnapshot) {
  let requestRender: (() => void) | undefined;

  function updateStatus(ctx: ExtensionContext): void {
    const { state, triggers, typingPaused } = snapshot();
    if (!state.active) {
      ctx.ui.setStatus(STATUS_KEY, undefined);
      return;
    }
    const position = Math.min(state.index + 1, triggers.length);
    const activity = !state.running || typingPaused ? " • paused" : "";
    ctx.ui.setStatus(
      STATUS_KEY,
      ctx.ui.theme.fg("accent", `🧠 ${position}/${triggers.length} • ${state.captures.length} captured${activity}`),
    );
  }

  function render(width: number, theme: ExtensionContext["ui"]["theme"]): string[] {
    const { state, triggers, typingPaused } = snapshot();
    const safeWidth = Math.max(1, width);
    const start = Math.max(0, state.index - WINDOW_SIZE + 1);
    const visibleTriggers = triggers.slice(start, state.index + 1).map((trigger, offset, visible) => {
      const current = offset === visible.length - 1;
      const prefix = current ? "› " : "  ";
      const text = current ? theme.fg("accent", theme.bold(prefix + trigger)) : theme.fg("dim", prefix + trigger);
      return truncateToWidth(text, safeWidth);
    });
    const progress = `${Math.min(state.index + 1, triggers.length)} / ${triggers.length}`;
    let instruction = `${progress} • Type a thought and press Enter • Finishes automatically`;
    if (!state.running) {
      instruction = `${progress} • Paused • /mindsweep resume or /mindsweep done`;
    } else if (typingPaused) {
      instruction = `${progress} • Paused while typing • Submit or clear input to resume`;
    }
    const border = theme.fg("borderMuted", "─".repeat(safeWidth));
    return [
      truncateToWidth(theme.fg("accent", theme.bold("Mind Sweep")), safeWidth),
      border,
      ...visibleTriggers,
      border,
      truncateToWidth(theme.fg("muted", instruction), safeWidth),
    ];
  }

  return {
    show(ctx: ExtensionContext): void {
      if (ctx.mode !== "tui") return;
      ctx.ui.setWidget(WIDGET_KEY, (tui, theme) => {
        requestRender = () => tui.requestRender();
        return { render: (width) => render(width, theme), invalidate: () => {} };
      });
    },
    refresh(ctx: ExtensionContext): void {
      updateStatus(ctx);
      requestRender?.();
    },
    hide(ctx: ExtensionContext): void {
      ctx.ui.setWidget(WIDGET_KEY, undefined);
      ctx.ui.setStatus(STATUS_KEY, undefined);
      requestRender = undefined;
    },
  };
}
