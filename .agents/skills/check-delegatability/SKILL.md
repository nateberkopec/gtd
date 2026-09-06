---
name: check-delegatability
description: Assess delegation opportunities while clarifying or reviewing actions. Propose a delegate and the next action to communicate the request, or a waiting-for entry when delegation has already happened.
---

# Check Delegatability

## 1. Assess Delegation

Use supplied information to determine whether someone else can and should do the work. Consider expertise, role, capacity, confidentiality, relationship needs, and whether delegation overhead exceeds doing it yourself.

Propose a specific known person or role when supported by the capture. Ask only when missing information materially changes the proposal; do not interview the user about facts already supplied. If delegation has no clear benefit, keep the user's next action.

## 2. Establish Whether the Request Was Communicated

These are different states:

- **Not yet communicated:** Propose the user's next action, such as `Email Maria to ask her to prepare the expense report`, with the appropriate context. Choosing a delegate or creating a tracking task does not communicate the request.
- **Already communicated:** Propose `Waiting: Maria to prepare the expense report`, priority `waiting` (Todoist P4).
- **Unclear:** Ask whether the person has already been asked; do not infer actual delegation from an intention to delegate.

Include the proposed state and wording in the current batch. Sending the request is execution, not inbox organization; preserve the decision-only workflow and explicit two-minute override.

## 3. Record the Authorized Disposition

Follow the review authorization policy in `../../../AGENTS.md`. Read `gtd-action projects` unless current results are already available and choose the appropriate existing leaf project. Follow `../../../AGENTS.md` for Speedshop action storage.

Before communication, use `assign-context` to propose the user's action:

```fish
gtd-action add "Email Maria to ask her to prepare the expense report" --project "PROJECT_NAME" --labels CONTEXT --priority normal
```

After communication, create the waiting-for entry, or update the existing delegation action when that transition is requested or accepted:

```fish
gtd-action add "Waiting: Maria to prepare the expense report" --project "PROJECT_NAME" --priority waiting
```

A waiting-for entry tracks a dependency rather than an executable action, so it can be created without context labels.

For an existing task, preserve supporting material and unrelated labels rather than creating a duplicate.

## 4. Handle Timing

Before assigning priority or timing to a delegation action or waiting-for entry, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md). For example, after a request with an agreed September 25, 2026 cutoff has been communicated:

```fish
gtd-action add "Waiting: Maria to prepare the expense report" --project "PROJECT_NAME" --priority waiting --deadline 2026-09-25
```

If the user wants a future follow-up, use `../tickler/SKILL.md` to propose a separate Reminders tickler. Use an already supplied follow-up date; ask only if a requested tickler is missing its date. Do not require a follow-up date for every delegation.

## Output

Include the delegation recommendation, communication state, proposed next action or waiting-for wording, and any deadline or follow-up tickler in the disposition. Report only the changes actually made; creating a waiting-for entry is not sending a delegation request.
