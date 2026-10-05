import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { StringEnum } from "@earendil-works/pi-ai";
import { truncateToWidth } from "@earendil-works/pi-tui";
import { Type } from "typebox";

const STATE_TYPE = "mindsweep-state";
const WIDGET_KEY = "mindsweep";
const STATUS_KEY = "mindsweep";
const INTERVAL_MS = 500;
const INPUT_CHECK_MS = 50;
const WINDOW_SIZE = 5;

interface MindsweepState {
  active: boolean;
  running: boolean;
  index: number;
  captures: string[];
}

const triggers = readFileSync(fileURLToPath(new URL("./triggers.txt", import.meta.url)), "utf8")
  .split("\n")
  .filter((line) => line.trim().length > 0);

export default function (pi: ExtensionAPI) {
  let state: MindsweepState = freshState();
  let ticker: ReturnType<typeof setInterval> | undefined;
  let requestRender: (() => void) | undefined;
  let typingPaused = false;

  function freshState(): MindsweepState {
    return { active: false, running: false, index: 0, captures: [] };
  }

  function persist(): void {
    pi.appendEntry(STATE_TYPE, { ...state, captures: [...state.captures] });
  }

  function updateStatus(ctx: ExtensionContext): void {
    if (!state.active) {
      ctx.ui.setStatus(STATUS_KEY, undefined);
      return;
    }

    const position = Math.min(state.index + 1, triggers.length);
    let activity = "";
    if (!state.running || typingPaused) activity = " • paused";
    ctx.ui.setStatus(
      STATUS_KEY,
      ctx.ui.theme.fg("accent", `🧠 ${position}/${triggers.length} • ${state.captures.length} captured${activity}`),
    );
  }

  function renderWidget(width: number, theme: ExtensionContext["ui"]["theme"]): string[] {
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

  function showWidget(ctx: ExtensionContext): void {
    if (ctx.mode !== "tui") return;

    ctx.ui.setWidget(WIDGET_KEY, (tui, theme) => {
      requestRender = () => tui.requestRender();
      return {
        render: (width) => renderWidget(width, theme),
        invalidate: () => {},
      };
    });
  }

  function refresh(ctx: ExtensionContext): void {
    updateStatus(ctx);
    requestRender?.();
  }

  function stopTicker(): void {
    if (ticker) clearInterval(ticker);
    ticker = undefined;
  }

  function startTicker(ctx: ExtensionContext): void {
    stopTicker();
    if (!state.active || !state.running) return;

    typingPaused = ctx.ui.getEditorText().length > 0;
    let nextAdvance = Date.now() + INTERVAL_MS;
    refresh(ctx);
    ticker = setInterval(() => {
      const hasText = ctx.ui.getEditorText().length > 0;
      if (hasText !== typingPaused) {
        typingPaused = hasText;
        nextAdvance = Date.now() + INTERVAL_MS;
        refresh(ctx);
      }
      if (typingPaused || Date.now() < nextAdvance) return;
      nextAdvance = Date.now() + INTERVAL_MS;

      if (state.index < triggers.length - 1) {
        state.index += 1;
        if (state.index % 10 === 0) persist();
        refresh(ctx);
      } else {
        pi.sendUserMessage(summary(finish(ctx)));
      }
    }, INPUT_CHECK_MS);
  }

  function start(ctx: ExtensionContext): void {
    if (ctx.mode !== "tui") throw new Error("Mind sweep requires Pi's interactive TUI.");
    if (state.active) throw new Error("A mind sweep is already active.");

    state = { active: true, running: true, index: 0, captures: [] };
    persist();
    showWidget(ctx);
    refresh(ctx);
    startTicker(ctx);
  }

  function pause(ctx: ExtensionContext): void {
    if (!state.active) throw new Error("No mind sweep is active.");
    state.running = false;
    stopTicker();
    persist();
    refresh(ctx);
  }

  function resume(ctx: ExtensionContext): void {
    if (!state.active) throw new Error("No mind sweep is active.");
    state.running = true;
    persist();
    refresh(ctx);
    startTicker(ctx);
  }

  function finish(ctx: ExtensionContext): string[] {
    if (!state.active) throw new Error("No mind sweep is active.");

    const captures = [...state.captures];
    stopTicker();
    state = freshState();
    typingPaused = false;
    persist();
    ctx.ui.setWidget(WIDGET_KEY, undefined);
    updateStatus(ctx);
    requestRender = undefined;
    return captures;
  }

  function summary(captures: string[]): string {
    if (captures.length === 0) return "Mind sweep complete. No new items captured.";
    return `Mind sweep complete. Captured:\n${captures.map((capture) => `- ${capture}`).join("\n")}`;
  }

  pi.registerTool({
    name: "mindsweep",
    label: "Mind sweep",
    description: "Start or control the weekly-review mind-sweep UI above the Pi prompt.",
    promptSnippet: "Start or control the interactive weekly-review mind sweep",
    promptGuidelines: [
      "Use mindsweep with action start when the weekly review reaches its mind-sweep step; wait for the completion message (sent automatically at the end of the list or when the user finishes) before continuing.",
    ],
    parameters: Type.Object({
      action: StringEnum(["start", "status", "pause", "resume", "finish"] as const),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      if (params.action === "start") start(ctx);
      if (params.action === "pause") pause(ctx);
      if (params.action === "resume") resume(ctx);

      if (params.action === "finish") {
        const captures = finish(ctx);
        return {
          content: [{ type: "text", text: summary(captures) }],
          details: { active: false, captures },
          terminate: true,
        };
      }

      return {
        content: [{ type: "text", text: state.active ? "Mind sweep is active in the Pi UI." : "No mind sweep is active." }],
        details: { ...state, triggerCount: triggers.length },
        terminate: params.action === "start",
      };
    },
  });

  pi.registerCommand("mindsweep", {
    description: "Start or control the mind-sweep UI",
    handler: async (args, ctx) => {
      const action = args.trim().toLowerCase() || "start";

      if (action === "start") start(ctx);
      else if (action === "pause") pause(ctx);
      else if (action === "resume") resume(ctx);
      else if (action === "done" || action === "finish") {
        pi.sendUserMessage(summary(finish(ctx)));
        return;
      } else if (action === "status") {
        ctx.ui.notify(state.active ? `${state.captures.length} thoughts captured.` : "No mind sweep is active.", "info");
        return;
      } else {
        ctx.ui.notify("Usage: /mindsweep [start|pause|resume|status|done]", "warning");
        return;
      }

      ctx.ui.notify(`Mind sweep ${action === "start" ? "started" : `${action}d`}.`, "info");
    },
  });

  pi.on("input", async (event, ctx) => {
    if (!state.active || event.source !== "interactive" || event.text.startsWith("/")) return;

    const capture = event.text.trim();
    if (capture.length === 0) return { action: "handled" as const };

    state.captures.push(capture);
    persist();
    refresh(ctx);
    ctx.ui.setEditorText("");
    return { action: "handled" as const };
  });

  pi.on("session_start", async (_event, ctx) => {
    const saved = ctx.sessionManager
      .getBranch()
      .filter((entry) => entry.type === "custom" && entry.customType === STATE_TYPE)
      .pop() as { data?: MindsweepState } | undefined;

    state = saved?.data ? { ...saved.data, captures: [...saved.data.captures] } : freshState();
    if (!state.active) return;

    showWidget(ctx);
    refresh(ctx);
    startTicker(ctx);
  });

  pi.on("session_shutdown", async (_event, ctx) => {
    if (state.active) persist();
    stopTicker();
    ctx.ui.setWidget(WIDGET_KEY, undefined);
    ctx.ui.setStatus(STATUS_KEY, undefined);
    requestRender = undefined;
  });
}
