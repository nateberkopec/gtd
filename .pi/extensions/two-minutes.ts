import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { StringEnum } from "@earendil-works/pi-ai";
import { Type } from "typebox";

const DURATION_MS = 120_000;
const STATUS_KEY = "two-minute-timer";
const SOUND = "/System/Library/Sounds/Glass.aiff";

export default function (pi: ExtensionAPI) {
  let timeout: ReturnType<typeof setTimeout> | undefined;
  let ticker: ReturnType<typeof setInterval> | undefined;
  let deadline: number | undefined;
  let item: string | undefined;
  let intendedResult: string | undefined;

  function clear(ctx: ExtensionContext) {
    if (timeout) clearTimeout(timeout);
    if (ticker) clearInterval(ticker);
    timeout = undefined;
    ticker = undefined;
    deadline = undefined;
    item = undefined;
    intendedResult = undefined;
    ctx.ui.setStatus(STATUS_KEY, undefined);
  }

  function updateStatus(ctx: ExtensionContext) {
    if (!deadline || !item) return;
    const seconds = Math.max(0, Math.ceil((deadline - Date.now()) / 1000));
    const minutes = Math.floor(seconds / 60);
    const remainder = String(seconds % 60).padStart(2, "0");
    ctx.ui.setStatus(STATUS_KEY, `⏱ ${minutes}:${remainder} ${item}`);
  }

  function expire(ctx: ExtensionContext) {
    const expiredItem = item;
    const expiredResult = intendedResult;
    clear(ctx);

    void pi.exec("afplay", [SOUND]).catch(() => undefined);
    ctx.ui.notify(`Two minutes are up: ${expiredItem}`, "warning");
    pi.sendMessage(
      {
        customType: "two-minute-timer",
        content: [
          "Two minutes are up.",
          `Stop working on: ${expiredItem}.`,
          `Intended result: ${expiredResult}.`,
          "Report the result if finished. Otherwise preserve useful findings in a concrete physical next action, then resume the prior decision-only inbox batch.",
        ].join("\n"),
        display: true,
      },
      { deliverAs: "steer", triggerTurn: true },
    );
  }

  pi.registerTool({
    name: "two_minute_timer",
    label: "Two-minute timer",
    description:
      "Start, inspect, or cancel the single two-minute GTD execution timer. Start only when the user explicitly requests a two-minute execution override.",
    promptSnippet: "Manage the explicit two-minute GTD execution timer",
    promptGuidelines: [
      "Use two_minute_timer only after the user explicitly requests a two-minute execution override; after starting, work only on that item until the expiration message arrives.",
    ],
    parameters: Type.Object({
      action: StringEnum(["start", "status", "cancel"] as const),
      item: Type.Optional(Type.String({ description: "Current inbox item; required to start" })),
      intendedResult: Type.Optional(Type.String({ description: "Concrete intended result; required to start" })),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      if (params.action === "status") {
        const remainingSeconds = deadline ? Math.max(0, Math.ceil((deadline - Date.now()) / 1000)) : 0;
        return {
          content: [{ type: "text", text: deadline ? `${remainingSeconds}s remaining for: ${item}` : "No timer is active." }],
          details: { active: Boolean(deadline), deadline, item, intendedResult },
        };
      }

      if (params.action === "cancel") {
        const cancelledItem = item;
        clear(ctx);
        return {
          content: [{ type: "text", text: cancelledItem ? `Cancelled timer for: ${cancelledItem}` : "No timer was active." }],
          details: { active: false },
        };
      }

      if (!params.item?.trim() || !params.intendedResult?.trim()) {
        throw new Error("Starting the timer requires item and intendedResult.");
      }
      if (deadline) {
        throw new Error(`A timer is already active for: ${item}`);
      }

      item = params.item.trim();
      intendedResult = params.intendedResult.trim();
      deadline = Date.now() + DURATION_MS;
      updateStatus(ctx);
      ticker = setInterval(() => updateStatus(ctx), 1_000);
      timeout = setTimeout(() => expire(ctx), DURATION_MS);

      return {
        content: [{ type: "text", text: `Timer started for: ${item}. Stop at the expiration message.` }],
        details: { active: true, deadline, item, intendedResult },
      };
    },
  });

  pi.on("session_shutdown", async (_event, ctx) => clear(ctx));
}
