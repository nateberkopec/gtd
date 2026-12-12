import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { StringEnum } from "@earendil-works/pi-ai";
import { Type } from "typebox";
import { summary } from "./state";
import { createMindsweep } from "./sweep";

export default function (pi: ExtensionAPI) {
  const sweep = createMindsweep(pi);

  pi.registerTool({
    name: "mindsweep",
    label: "Mind sweep",
    description: "Start or control the weekly-review mind-sweep UI above the Pi prompt.",
    promptSnippet: "Start or control the interactive weekly-review mind sweep",
    promptGuidelines: [
      "At the weekly review's mind-sweep step, ask whether the user is ready and wait for confirmation before using mindsweep with action start. Wait for the completion message (sent automatically at the end of the list or when the user finishes) before continuing.",
    ],
    parameters: Type.Object({
      action: StringEnum(["start", "status", "pause", "resume", "finish"] as const),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      if (params.action === "start") sweep.start(ctx);
      if (params.action === "pause") sweep.pause(ctx);
      if (params.action === "resume") sweep.resume(ctx);
      if (params.action === "finish") {
        const captures = sweep.finish(ctx);
        return {
          content: [{ type: "text", text: summary(captures) }],
          details: { active: false, captures },
          terminate: true,
        };
      }
      return {
        content: [{ type: "text", text: sweep.state.active ? "Mind sweep is active in the Pi UI." : "No mind sweep is active." }],
        details: { ...sweep.state, triggerCount: sweep.triggerCount },
        terminate: params.action === "start",
      };
    },
  });

  pi.registerCommand("mindsweep", {
    description: "Start or control the mind-sweep UI",
    handler: async (args, ctx) => {
      const action = args.trim().toLowerCase() || (sweep.state.active ? "status" : "start");
      if (action === "start") sweep.start(ctx);
      else if (action === "pause") sweep.pause(ctx);
      else if (action === "resume") sweep.resume(ctx);
      else if (action === "done" || action === "finish") {
        pi.sendUserMessage(summary(sweep.finish(ctx)));
        return;
      } else if (action === "status") {
        ctx.ui.notify(sweep.state.active ? `${sweep.state.captures.length} thoughts captured. /mindsweep pause | /mindsweep resume | /mindsweep done` : "No mind sweep is active.", "info");
        return;
      } else {
        ctx.ui.notify("Usage: /mindsweep [start|pause|resume|status|done]", "warning");
        return;
      }
      ctx.ui.notify(`Mind sweep ${action === "start" ? "started" : `${action}d`}.`, "info");
    },
  });

  pi.on("input", async (event, ctx) => {
    if (!sweep.state.active || event.source !== "interactive" || event.text.startsWith("/")) return;
    const capture = event.text.trim();
    if (capture.length === 0) return { action: "handled" as const };
    sweep.capture(capture, ctx);
    return { action: "handled" as const };
  });

  pi.on("session_start", async (_event, ctx) => sweep.restore(ctx));
  pi.on("session_shutdown", async (_event, ctx) => sweep.shutdown(ctx));
}
