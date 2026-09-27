"""End-to-end test for the GTD board: real daemon, real Puma web app, real browser, fake pi.

Run with bin/board-e2e (mise run board:e2e). Plain asserts, no pytest.
"""
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
import urllib.request

from playwright.sync_api import expect, sync_playwright

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CLEAN_BUNDLE = os.path.join(REPO, "bin", "with-clean-bundle")
HEADED = "--headed" in sys.argv


def free_port():
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


def wait_http(url, timeout=30):
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            urllib.request.urlopen(url, timeout=1).read()
            return
        except Exception:
            time.sleep(0.2)
    raise RuntimeError(f"{url} did not come up")


class Board:
    def __init__(self):
        self.root = tempfile.mkdtemp(prefix="gtd-board-e2e-")
        self.port = free_port()
        self.env = dict(
            os.environ,
            GTD_BOARD_ROOT=self.root,
            GTD_BOARD_PI=os.path.join(REPO, "test", "support", "fake_pi"),
            FAKE_PI_SCENARIO=os.path.join(REPO, "test", "support", "scenarios", "demo.rb"),
            FAKE_PI_SPEED=os.environ.get("FAKE_PI_SPEED", "0.05"),
            GTD_BOARD_PORT=str(self.port),
            GTD_BOARD_WORKERS="1",
        )
        self.daemon = subprocess.Popen([CLEAN_BUNDLE, "bundle", "exec", "tools/gtd-board", "daemon"], cwd=REPO, env=self.env,
                                       stdout=open(os.path.join(self.root, "daemon.log"), "w"), stderr=subprocess.STDOUT)
        self.web = subprocess.Popen([CLEAN_BUNDLE, "bundle", "exec", "puma", "-C", "config/puma.rb", "config.ru"], cwd=REPO, env=self.env,
                                    stdout=open(os.path.join(self.root, "web.log"), "w"), stderr=subprocess.STDOUT)
        try:
            wait_http(self.url("/"), timeout=60)
        except Exception:
            self.stop()
            self.dump_logs()
            raise

    def url(self, path):
        return f"http://127.0.0.1:{self.port}{path}"

    def wait_for_audit(self, name, timeout=30):
        deadline = time.time() + timeout
        path = os.path.join(self.root, "board.json")
        while time.time() < deadline:
            try:
                if name in json.load(open(path)).get("audits", []):
                    return
            except (FileNotFoundError, json.JSONDecodeError):
                pass
            time.sleep(0.1)
        raise AssertionError(f"audit {name} was not recorded")

    def stop(self):
        for proc in (self.web, self.daemon):
            proc.terminate()
        for proc in (self.web, self.daemon):
            try:
                proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                proc.kill()

    def dump_logs(self):
        for name in ("daemon.log", "web.log", "pi.log", "events.jsonl"):
            path = os.path.join(self.root, name)
            if os.path.exists(path):
                print(f"--- {name} ---")
                print(open(path).read()[-4000:])


def column(page, name):
    return page.locator(f'.column[data-column="{name}"]')


def count(page, name):
    return int(column(page, name).locator("h2 .count").inner_text())


def card_by_title(page, title):
    return page.locator("article.card", has=page.locator("h3", has_text=title)).first


def wait_count(page, name, predicate, timeout=60000):
    page.wait_for_function(
        "([name, expr]) => { const el = document.querySelector(`.column[data-column=\"${name}\"] h2 .count`); return el && eval(expr.replace('N', el.textContent.trim())); }",
        arg=[name, predicate], timeout=timeout,
    )


def step(page, name):
    return page.locator(f'.step[data-step="{name}"]')


def say(page, text):
    page.fill("#chat-form textarea", text)
    page.click("#chat-form button")


def run(page, board):
    page.goto(board.url("/"))
    # The chief is always running and greets on an empty board. The chat is the only control.
    expect(page.locator("#chief")).to_contain_text("Board is clear", timeout=30000)
    assert page.locator("button").count() == page.locator("#chat-form button").count() + page.locator("#log-close").count()
    expect(page.locator(".source.idle")).to_have_count(4)
    expect(page.locator(".step.not_started")).to_have_count(5)

    # A tab left open across board sessions must reload instead of silently sending to stale card IDs.
    page.evaluate("""() => document.querySelector('#board').insertAdjacentHTML('beforeend', `
      <article id="stale-card" class="card" data-card="previous-session-card">
        <form class="reply" data-card="previous-session-card">
          <textarea></textarea><button type="submit" class="send">Send</button>
        </form>
      </article>`)
    """)
    page.locator("#stale-card textarea").fill("hello")
    page.locator("#stale-card button.send").click()
    expect(page.locator("#stale-card")).to_have_count(0, timeout=10000)
    assert not os.path.exists(os.path.join(board.root, "cards", "previous-session-card"))

    # "start" launches four gatherers; the source icons spin while they run and fill in when done.
    say(page, "start")
    expect(page.locator("#chief")).to_contain_text("Starting the four gatherers", timeout=30000)
    expect(step(page, "Gather")).to_have_attribute("data-status", "in_progress", timeout=15000)
    saw_running = False
    for _ in range(200):
        if page.locator(".source.running").count() > 0 and page.locator(".pool tr.running").count() > 1:
            saw_running = True
            break
        time.sleep(0.05)
    assert saw_running, "source icons never showed a running gatherer"
    wait_count(page, "Needs me", "N >= 12")
    assert count(page, "Gathered") == 0
    expect(page.locator(".source.done")).to_have_count(4, timeout=30000)
    expect(page.locator("#chief")).to_contain_text("Shepherding")
    expect(page.locator(".usage")).to_contain_text("$", timeout=15000)
    assert "model turns" in page.locator(".usage").inner_text()
    expect(step(page, "Gather")).to_have_attribute("data-status", "done", timeout=15000)
    expect(step(page, "Clarify")).to_have_attribute("data-status", "in_progress")
    expect(page.locator(".pool tr.running")).to_have_count(1, timeout=30000)  # only the chief stays up
    expect(page.locator(".pool")).to_contain_text("chief")

    # The chat answers questions from the board and shows its tool calls.
    say(page, "How is it going?")
    expect(page.locator("#chief")).to_contain_text("Board right now", timeout=30000)
    expect(page.locator("#chief .role-tool")).not_to_have_count(0)

    # A card that needs an answer is badged and excluded from accept-all.
    pay = card_by_title(page, "Pay 20,000")
    expect(pay.locator(".badge.question")).to_be_visible()
    expect(pay.locator("blockquote.transcription")).to_contain_text("money bag")

    # Thumbnails render for filesystem captures.
    screenshot = card_by_title(page, "Screenshot 2026-09-18")
    expect(screenshot.locator("img")).to_be_visible()

    # Button plus note goes to the shepherd, which executes and reports outcomes.
    toyota = card_by_title(page, "点検")
    toyota.locator("form.reply textarea").fill("make it 2 hours")
    toyota.locator('button.act[data-button="Calendar"]').click()
    expect(card_by_title(page, "点検")).to_have_attribute("data-state", "done", timeout=60000)
    expect(card_by_title(page, "点検").locator(".outcomes")).to_contain_text("archived")
    assert card_by_title(page, "点検").locator("button.act").count() == 0

    # Freeform reply revises the proposal and clears the question badge.
    pay.locator("form.reply textarea").fill("I need to go to the ATM, take out 20000, and put it back in the money bag")
    pay.locator("form.reply button.send").click()
    expect(card_by_title(page, "Pay 20,000").locator('button.act[data-button="Accept"]')).to_be_visible(timeout=60000)
    expect(card_by_title(page, "Pay 20,000").locator(".badge.question")).to_have_count(0)

    # Abort marks a card stuck; clicking a button afterwards recovers it.
    pstack = card_by_title(page, "Adopt Pstack")
    page.evaluate("card => fetch(`/cards/${card}/abort`, {method: 'POST'})", pstack.get_attribute("data-card"))
    expect(card_by_title(page, "Adopt Pstack").locator(".badge.stuck")).to_be_visible(timeout=15000)
    card_by_title(page, "Adopt Pstack").locator('button.act[data-button="Someday/maybe"]').click()
    expect(card_by_title(page, "Adopt Pstack")).to_have_attribute("data-state", "done", timeout=60000)

    # "accept all" presses the suggested button on everything except cards awaiting an answer.
    say(page, "accept all")
    expect(page.locator("#chief")).to_contain_text("Accepting every suggested proposal", timeout=30000)
    wait_count(page, "Done", "N >= 11")
    handout = card_by_title(page, "Handout Layout Proof")
    expect(handout.locator(".badge.question")).to_be_visible()
    handout.locator('button.act[data-button="Reference"]').click()
    wait_count(page, "Done", "N >= 12")
    wait_count(page, "Needs me", "N == 0")
    expect(step(page, "Clarify")).to_have_attribute("data-status", "done", timeout=30000)
    expect(page.locator("#chief")).to_contain_text("Every card is done")

    # Done is collapsed by default; opening it reveals compact cards, and it stays open across updates.
    expect(page.locator("#strip-done")).not_to_have_attribute("open", "")
    page.click("#strip-done summary")
    expect(page.locator("#strip-done")).to_have_attribute("open", "")
    time.sleep(1.5)
    expect(page.locator("#strip-done")).to_have_attribute("open", "")

    # The log modal shows the card's session transcript.
    card_by_title(page, "点検").locator("button.log").click()
    expect(page.locator("#log-modal")).to_be_visible()
    expect(page.locator("#log-body")).to_contain_text("card_update")
    expect(page.locator("#log-body")).to_contain_text("User chose: Calendar")
    page.click("#log-close")

    # Capture through the chat creates cards that go through the same proposal flow.
    say(page, "capture: Buy printer paper\nCall the dentist about the November checkup")
    expect(page.locator("#chief")).to_contain_text("Captured 2 items", timeout=30000)
    wait_count(page, "Needs me", "N >= 2")
    expect(card_by_title(page, "Buy printer paper").locator("button.act.suggested")).to_be_visible()
    say(page, "accept all")
    wait_count(page, "Done", "N >= 14")
    wait_count(page, "Needs me", "N == 0")

    # Audits go through the chief: dedup first, then priority once the dedup cards are done.
    say(page, "run the audits")
    expect(page.locator("#chief")).to_contain_text("Running the deduplication audit", timeout=30000)
    expect(step(page, "Dedup audit")).to_have_attribute("data-status", "in_progress", timeout=15000)
    expect(card_by_title(page, "Evaluation suite")).to_be_visible(timeout=60000)
    board.wait_for_audit("audit-dedup")
    say(page, "run the audits")
    expect(page.locator("#chief")).to_contain_text("Resolve the dedup cards first", timeout=30000)
    card_by_title(page, "Evaluation suite").locator('button.act[data-button="Merge as proposed"]').click()
    expect(card_by_title(page, "Evaluation suite")).to_have_attribute("data-state", "done", timeout=60000)
    expect(step(page, "Dedup audit")).to_have_attribute("data-status", "done", timeout=30000)
    say(page, "run the audits")
    expect(page.locator("#chief")).to_contain_text("Running the priority and deadline audit", timeout=30000)
    expect(card_by_title(page, "Review and merge Yuki")).to_be_visible(timeout=60000)
    card_by_title(page, "Review and merge Yuki").locator('button.act[data-button="Set P2"]').click()
    expect(card_by_title(page, "Review and merge Yuki")).to_have_attribute("data-state", "done", timeout=60000)
    expect(step(page, "Priority audit")).to_have_attribute("data-status", "done", timeout=30000)
    say(page, "run the audits")
    expect(page.locator("#chief")).to_contain_text("Both audits have already run", timeout=30000)

    # "finish" writes the report, wipes the board, and a fresh chief greets again.
    say(page, "finish")
    expect(step(page, "Finish")).to_have_attribute("data-status", "in_progress", timeout=15000)
    wait_count(page, "Done", "N == 0", timeout=60000)
    expect(page.locator(".step.not_started")).to_have_count(5, timeout=30000)
    expect(page.locator(".source.idle")).to_have_count(4, timeout=30000)
    expect(page.locator("#chief")).to_contain_text("Board is clear", timeout=30000)
    expect(page.locator("#chief")).not_to_contain_text("Finishing")
    reports = os.listdir(os.path.join(board.root, "logs"))
    assert reports and reports[0].startswith("inbox-"), reports
    assert "Processed 16 cards" in open(os.path.join(board.root, "logs", reports[0])).read()
    usage_log = os.path.join(REPO, "logs", "board-usage.jsonl")
    assert os.path.exists(usage_log)
    last = open(usage_log).read().strip().splitlines()[-1]
    assert '"agent"' in last and '"session_total"' in last


def main():
    board = Board()
    failed = False
    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(headless=not HEADED)
            page = browser.new_page(viewport={"width": 1500, "height": 1000})
            page.set_default_timeout(20000)
            try:
                run(page, board)
                print("board e2e: PASS")
            except Exception:
                failed = True
                page.screenshot(path=os.path.join(board.root, "failure.png"), full_page=True)
                print(f"screenshot: {os.path.join(board.root, 'failure.png')}")
                raise
            finally:
                browser.close()
    finally:
        board.stop()
        if failed:
            board.dump_logs()
        else:
            shutil.rmtree(board.root, ignore_errors=True)


if __name__ == "__main__":
    main()
