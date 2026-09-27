(function () {
  const board = document.getElementById("board");
  const modal = document.getElementById("log-modal");
  const logBody = document.getElementById("log-body");
  const logTitle = document.getElementById("log-title");
  let openLogCard = null;
  let refreshTimer = null;

  async function post(url, data) {
    const body = new URLSearchParams(data || {});
    const response = await fetch(url, { method: "POST", body });
    if (response.status === 409) {
      window.location.reload();
      return { ok: false, reloading: true };
    }
    if (!response.ok) throw new Error(`${url}: ${response.status}`);
    return response.json();
  }

  async function refresh() {
    const html = await fetch("/board").then((r) => r.text());
    const chat = board.querySelector("#chief");
    const pinned = !chat || chat.scrollHeight - chat.scrollTop - chat.clientHeight < 40;
    // Morph rather than replace so focus, caret, typed text, and in-flight clicks survive updates.
    Idiomorph.morph(board, html, {
      morphStyle: "innerHTML",
      // Keep whichever sections the user opened; the server always renders them closed.
      ignoreActiveValue: true,
      callbacks: {
        // Keep whichever sections the user opened, and never touch what they have typed.
        beforeAttributeUpdated: (name, node) => !(name === "open" && node.tagName === "DETAILS"),
        beforeNodeMorphed: (node) => node.tagName !== "TEXTAREA",
      },
    });
    const after = board.querySelector("#chief");
    if (after && pinned) after.scrollTop = after.scrollHeight;
    tickAges();
    if (openLogCard) loadLog(openLogCard);
  }

  function scheduleRefresh() {
    if (refreshTimer) return;
    refreshTimer = setTimeout(() => {
      refreshTimer = null;
      refresh();
    }, 150);
  }

  function tickAges() {
    const now = Date.now();
    document.querySelectorAll(".ago[data-ts]").forEach((cell) => {
      const ts = Date.parse(cell.dataset.ts);
      if (Number.isNaN(ts)) { cell.textContent = ""; return; }
      cell.textContent = `${Math.max(0, Math.round((now - ts) / 1000))}s ago`;
    });
  }

  async function loadLog(card) {
    const html = await fetch(`/cards/${card}/log`).then((r) => r.text());
    logBody.innerHTML = html;
    const log = logBody.querySelector(".log");
    if (log) logTitle.textContent = log.dataset.title;
  }

  function openLog(card) {
    openLogCard = card;
    loadLog(card).then(() => modal.showModal());
  }

  document.getElementById("log-close").addEventListener("click", () => {
    openLogCard = null;
    modal.close();
  });
  modal.addEventListener("close", () => { openLogCard = null; });


  board.addEventListener("click", (event) => {
    const target = event.target instanceof Element ? event.target.closest("button") : null;
    if (!target) return;
    const article = target.closest("article.card");
    if (!article) return;
    const card = article.dataset.card;
    if (target.classList.contains("act") && target.type !== "submit") {
      const text = article.querySelector("form.reply textarea")?.value || "";
      post(`/cards/${card}/act`, { button: target.dataset.button, text }).then(scheduleRefresh);
    } else if (target.classList.contains("log")) {
      openLog(card);
    } else if (target.classList.contains("abort")) {
      post(`/cards/${card}/abort`).then(scheduleRefresh);
    }
  });

  board.addEventListener("submit", (event) => {
    const form = event.target;
    if (form.id === "chat-form") {
      event.preventDefault();
      const area = form.querySelector("textarea");
      if (!area.value.trim()) return;
      post("/chief/message", { text: area.value }).then(() => {
        area.value = "";
        scheduleRefresh();
      });
      return;
    }
    if (!form.classList.contains("reply")) return;
    event.preventDefault();
    const area = form.querySelector("textarea");
    if (event.submitter?.classList.contains("act")) {
      post(`/cards/${form.dataset.card}/act`, { button: event.submitter.value, text: area.value }).then(scheduleRefresh);
      return;
    }
    if (!area.value.trim()) return;
    post(`/cards/${form.dataset.card}/message`, { text: area.value }).then(() => {
      area.value = "";
      scheduleRefresh();
    });
  });

  const events = new EventSource(`/events?offset=${board.dataset.eventsOffset || 0}`);
  events.onmessage = () => scheduleRefresh();
  events.onerror = () => scheduleRefresh();

  board.addEventListener("keydown", (event) => {
    if (event.key === "Enter" && !event.shiftKey && (event.target.closest("#chat-form") || event.target.closest("form.reply"))) {
      event.preventDefault();
      event.target.closest("form").requestSubmit();
    }
  });

  setInterval(tickAges, 1000);
  setInterval(scheduleRefresh, 5000);
  tickAges();
  const initialChat = board.querySelector("#chief");
  if (initialChat) initialChat.scrollTop = initialChat.scrollHeight;
})();
