---
name: email
description: Use the configured Email service to read and manage messages, threads, folders, drafts, and sending. Use for mail searches, inbox inventories, archiving, blackholing, trashing, composing, replying, and forwarding.
---

# Email Service

## Resolve the Service

Read the Email service binding in GTD context `services/email.md` (`gtd-context/references/services/email.md` or local `user-context/services/email.md`). Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations) for discovery, missing capabilities, approval, and verification. Workflow judgment belongs to the calling skill.

## Read Mail

- Enumerate every configured inbox-processing folder separately, reporting per-folder counts including zeros. Follow the binding's pagination until the requested scope is complete.
- Use narrower searches for targeted questions. Read message bodies when sender, subject, date, and preview are insufficient; read the thread when conversational context matters.
- Preserve exact message IDs, folder paths, source keys, and relevant links.
- To review sent requests, query the service's sent folder in the user's timezone and search relevant replies before proposing follow-up.

## Organize Mail

Follow the review authorization policy in `AGENTS.md`.

- Use the service's archive operation, not an assumed equivalent folder move.
- Blackhole only when the user accepts suppressing future mail from that sender or category. Resolve the configured destination or capability first; ordinary archive is appropriate when future messages may matter.
- Trash means recoverable deletion, not permanent erasure. Confirm the binding supports that meaning before applying it.
- Resolve destination folders before moves and require an unambiguous exact destination.
- Re-read affected IDs and verify folder or label changes. Report failed verification without repeating the mutation.
- Dispose of an originating capture only after its accepted destination is verified.

## Compose Mail

- Drafting changes stored mail but does not send. Include accepted recipients, subject, body, identity, reply/forward mode, and attachments; verify the draft ID and fields.
- Send only when explicitly requested or when the user accepts sending the displayed message. Display exact recipients, subject, body, attachments, identity, and reply mode first. Material changes require renewed approval.
- Resolve a verified sending identity. For replies, prefer the identity matching the original recipient unless the user chose another.
- Follow the binding's attachment procedure. Claim inclusion only when the result confirms it.
- Never repeat a send because verification is unavailable; report the uncertain outcome.
