// Card CRUD tools for the GTD board. Active only inside board-spawned Pi sessions, which the
// daemon marks with GTD_BOARD_ROOT; ordinary terminal sessions register nothing.
import { copyFileSync, existsSync, mkdirSync, readdirSync, readFileSync, renameSync, rmSync, writeFileSync } from "node:fs";
import { basename, join, resolve } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const STATES = ["gathered", "needs_me", "working", "done", "stuck"];
const AGENT_FIELDS = ["state", "title", "summary", "sources", "capture", "buttons", "awaiting_answer", "outcomes", "error"];

type Card = Record<string, any>;

function now(): string {
  return new Date().toISOString();
}

function newId(): string {
  const stamp = now().replace(/[-:]/g, "").replace(/\.(\d{3})Z$/, "$1");
  return `${stamp}-${Math.random().toString(16).slice(2, 8)}`;
}

function text(value: unknown): { content: { type: "text"; text: string }[]; details: Record<string, never> } {
  return { content: [{ type: "text", text: typeof value === "string" ? value : JSON.stringify(value, null, 2) }], details: {} };
}

export default function (pi: ExtensionAPI) {
  const root = process.env.GTD_BOARD_ROOT;
  if (!root) return;
  const agent = process.env.GTD_BOARD_AGENT ?? "shepherd";
  const job = process.env.GTD_BOARD_JOB ?? "";
  const currentCard = process.env.GTD_BOARD_CARD || undefined;
  const cardsDir = join(root, "cards");

  function cardPath(id: string): string {
    return join(cardsDir, id, "card.json");
  }

  function readCard(id: string): Card {
    const path = cardPath(id);
    if (!existsSync(path)) throw new Error(`no card ${id}`);
    return JSON.parse(readFileSync(path, "utf8"));
  }

  function writeCard(card: Card): void {
    card.updated_at = now();
    const path = cardPath(card.id);
    mkdirSync(join(cardsDir, card.id), { recursive: true });
    const tmp = `${path}.${Math.random().toString(16).slice(2, 8)}.tmp`;
    writeFileSync(tmp, JSON.stringify(card, null, 2));
    renameSync(tmp, path);
  }

  function allCards(): Card[] {
    if (!existsSync(cardsDir)) return [];
    return readdirSync(cardsDir)
      .filter((id) => existsSync(cardPath(id)))
      .map((id) => JSON.parse(readFileSync(cardPath(id), "utf8")) as Card)
      .sort((a, b) => String(a.created_at).localeCompare(String(b.created_at)));
  }

  function summarize(card: Card): Card {
    return { id: card.id, state: card.state, title: card.title, owner: card.owner, sources: card.sources, awaiting_answer: card.awaiting_answer };
  }

  function stageAttachments(card: Card): void {
    const dir = join(cardsDir, card.id, "attachments");
    for (const source of card.sources ?? []) {
      source.attachments = (source.attachments ?? []).map((file: string) => {
        if (!file.includes("/")) return file;
        const target = join(dir, basename(file));
        mkdirSync(dir, { recursive: true });
        copyFileSync(resolve(file), target);
        return basename(file);
      });
    }
  }

  function applyFields(card: Card, fields: Card): void {
    for (const [key, value] of Object.entries(fields)) {
      if (value === undefined || !AGENT_FIELDS.includes(key)) continue;
      if (key === "state") {
        if (!STATES.includes(String(value))) throw new Error(`invalid state ${String(value)}; use one of ${STATES.join(", ")}`);
        if (value !== card.state) (card.history ??= []).push({ state: value, at: now() });
      }
      card[key] = value;
    }
    stageAttachments(card);
  }

  const sourceSchema = Type.Object({
    kind: Type.String({ description: "Source kind: email, todoist, filesystem, tickler, audit, freeform" }),
    key: Type.String({ description: "Stable unique key for the source item, e.g. email:INBOX:121764 or todoist:6hW..." }),
    display: Type.String({ description: "One line describing the item as the user would recognize it" }),
    links: Type.Optional(Type.Array(Type.Object({ label: Type.String(), url: Type.String() }))),
    attachments: Type.Optional(Type.Array(Type.String({ description: "Absolute path to an image to show on the card; copied into the card" }))),
  });

  const cardFields = {
    title: Type.Optional(Type.String()),
    summary: Type.Optional(Type.String({ description: "What the user needs to read to decide; the proposal or the question" })),
    sources: Type.Optional(Type.Array(sourceSchema)),
    capture: Type.Optional(Type.Object({ text: Type.Optional(Type.String()), transcription: Type.Optional(Type.String()) })),
    buttons: Type.Optional(Type.Array(Type.Object({ label: Type.String(), prompt: Type.String({ description: "What clicking this button asks you to do" }) }), { description: "Ordered; the first button is the suggested action" })),
    awaiting_answer: Type.Optional(Type.Boolean({ description: "True when you need the user's answer before a proposal is possible" })),
    outcomes: Type.Optional(Type.Array(Type.Object({ key: Type.String(), result: Type.String(), detail: Type.Optional(Type.String()) }))),
    error: Type.Optional(Type.String()),
  };

  pi.registerTool({
    name: "card_create",
    label: "Create card",
    description: "Create a board card for one captured item or a group of related items. Fails if a source key is already on the board.",
    promptSnippet: "card_create: add a card for a captured item",
    parameters: Type.Object({ ...cardFields, title: Type.String(), sources: Type.Array(sourceSchema) }),
    async execute(_id, params) {
      const taken = new Set(allCards().filter((c) => c.state !== "done").flatMap((c) => (c.sources ?? []).map((s: any) => s.key)));
      const duplicate = params.sources.find((source) => taken.has(source.key));
      if (duplicate) throw new Error(`source ${duplicate.key} is already on the board`);
      const id = newId();
      const owner = agent.startsWith("audit-") ? { agent, session: `jobs/${job}` } : { agent: "shepherd", session: `cards/${id}` };
      const card: Card = {
        id, state: "gathered", title: "", summary: "", sources: [], capture: {}, buttons: [], awaiting_answer: false, outcomes: [], error: null,
        owner, history: [{ state: "gathered", at: now() }], created_at: now(), updated_at: now(),
      };
      applyFields(card, params as Card);
      writeCard(card);
      return text({ created: card.id, state: card.state });
    },
  });

  pi.registerTool({
    name: "card_list",
    label: "List cards",
    description: "List cards on the board (id, state, title, sources). Filter by state if given.",
    promptSnippet: "card_list: see what is already on the board",
    parameters: Type.Object({ state: Type.Optional(Type.String()) }),
    async execute(_id, params) {
      const cards = allCards().filter((c) => !params.state || c.state === params.state);
      return text(cards.map(summarize));
    },
  });

  pi.registerTool({
    name: "card_read",
    label: "Read card",
    description: "Read one card in full. Defaults to the card this session owns.",
    promptSnippet: "card_read: read a card in full",
    parameters: Type.Object({ id: Type.Optional(Type.String()) }),
    async execute(_id, params) {
      const id = params.id ?? currentCard;
      if (!id) throw new Error("no card id given and this session owns no card");
      return text(readCard(id));
    },
  });

  pi.registerTool({
    name: "card_update",
    label: "Update card",
    description: "Update a card. Setting state to needs_me hands the card to the user; setting state to done finishes it. Defaults to the card this session owns.",
    promptSnippet: "card_update: change a card; state needs_me or done hands it back",
    promptGuidelines: [
      "Use card_update with state \"needs_me\" to hand a card to the user for a decision, and state \"done\" once the accepted action is complete and verified. Never end a turn on a card without one of these.",
    ],
    parameters: Type.Object({ id: Type.Optional(Type.String()), state: Type.Optional(Type.String()), ...cardFields }),
    async execute(_id, params) {
      const id = params.id ?? currentCard;
      if (!id) throw new Error("no card id given and this session owns no card");
      const card = readCard(id);
      const { id: _ignored, ...fields } = params;
      applyFields(card, fields as Card);
      writeCard(card);
      return text({ updated: card.id, state: card.state });
    },
  });

  pi.registerTool({
    name: "card_delete",
    label: "Delete card",
    description: "Delete a card from the board (for accidental or duplicate cards). This does not touch the source item.",
    promptSnippet: "card_delete: remove a card from the board",
    parameters: Type.Object({ id: Type.String() }),
    async execute(_id, params) {
      readCard(params.id);
      rmSync(join(cardsDir, params.id), { recursive: true, force: true });
      return text({ deleted: params.id });
    },
  });

  pi.registerTool({
    name: "launch_agent",
    label: "Launch agent",
    description: "Chief only: ask the daemon to run an agent. Gatherers, audits, and the finisher take no card; a shepherd takes the id of the card it should propose for.",
    promptSnippet: "launch_agent: start a gatherer, shepherd (with card_id), audit, or the finisher",
    parameters: Type.Object({ agent: Type.String({ description: "gatherer-filesystem, gatherer-email, gatherer-todoist, gatherer-tickler, shepherd, audit-dedup, audit-priority, finisher" }), card_id: Type.Optional(Type.String()) }),
    async execute(_id, params) {
      const dir = join(root, "commands");
      mkdirSync(dir, { recursive: true });
      writeFileSync(join(dir, `${newId()}.json`), JSON.stringify({ type: "launch", agent: params.agent, card: params.card_id ?? null }));
      return text({ launched: params.agent, card: params.card_id ?? null });
    },
  });

  pi.registerTool({
    name: "set_step",
    label: "Set workflow step",
    description: "Chief only: light up a step of the inbox workflow. Steps: Gather, Clarify, Dedup audit, Priority audit, Finish. Statuses: not_started, in_progress, done.",
    promptSnippet: "set_step: mark a workflow step not_started, in_progress, or done",
    parameters: Type.Object({ step: Type.String(), status: Type.String() }),
    async execute(_id, params) {
      const dir = join(root, "commands");
      mkdirSync(dir, { recursive: true });
      writeFileSync(join(dir, `${newId()}.json`), JSON.stringify({ type: "step", step: params.step, status: params.status }));
      return text({ step: params.step, status: params.status });
    },
  });

  pi.registerTool({
    name: "accept_all",
    label: "Accept all suggested",
    description: "Chief only: press the suggested (first) button on every card in Needs me that is not awaiting an answer, on the user's instruction.",
    promptSnippet: "accept_all: accept every suggested proposal at once",
    parameters: Type.Object({}),
    async execute() {
      const dir = join(root, "commands");
      mkdirSync(dir, { recursive: true });
      writeFileSync(join(dir, `${newId()}.json`), JSON.stringify({ type: "accept_all" }));
      return text({ accept_all: "requested" });
    },
  });

  pi.registerTool({
    name: "board_wipe",
    label: "Wipe board",
    description: "Finisher only: asks the daemon to wipe the board after the completion report is written.",
    promptSnippet: "board_wipe: end the session and clear every card",
    parameters: Type.Object({}),
    async execute() {
      const dir = join(root, "commands");
      mkdirSync(dir, { recursive: true });
      writeFileSync(join(dir, `${newId()}.json`), JSON.stringify({ type: "wipe" }));
      return text({ wipe: "requested" });
    },
  });
}
