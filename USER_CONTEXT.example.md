# User Context

Copy this template to the ignored local `USER_CONTEXT.md` and fill in only confirmed settings. This example is not active configuration. Workflow and approval rules remain in `AGENTS.md` and skills; service bindings and provider mechanics belong here. See [Service Conventions](docs/SERVICES.md).

## Services

No providers or access routes are configured. Available tools do not select a provider. For each service, record the provider, approved access route and discovery terms, defaults, supported capabilities, semantic mappings, and operating details needed for safe use. Discover current signatures and account/profile IDs at runtime. Keep credentials in the connector's secure storage.

### Shared External Access

- Approved MCP route and connector: not configured.
- Discovery, secure account connection, approval/resume behavior, batching, and partial-failure handling: not configured.
- External services must use MCP, not service CLIs. Do not add credentials here.

### Todo Service

- Provider, access route, discovery terms, optional web companion: not configured.
- Capture inbox, context representation, task/project support storage, and review-decision storage: not configured. Review decisions must remain attached to affected tasks, not in this file.
- Mapping for highest, time-sensitive, normal, and waiting priorities: not configured.
- Dedicated deadline versus scheduling-date representation, recurrence-safe rescheduling, collection replacement semantics, and explicit field clearing: not configured.
- Complete task/subtask inventory and inbox, waiting, overdue, and dusty query mechanics: not configured.
- Independent priority/deadline audit snooze markers and query mechanics: not configured.
- Special voice-capture source, transcription retrieval, and individual-clarification requirements: none configured.
- Scope and destination exceptions: see Todo Review Scope and Business Action Storage.

### Email Service

- Provider, access route, discovery terms: not configured.
- Inbox-processing folders, sent folder, reply-search scope, and blackhole capability/destination: not configured.
- Search syntax, timezone interpretation, pagination, thread/quoted-history behavior: not configured.
- Archive versus move, recoverable trash, sending identities, and attachment procedure: not configured.

### Calendar Service

- Provider, access route, discovery terms: not configured.
- Exact calendars and permissions: see Calendars.
- Range boundaries, pagination or saturation handling, recurring occurrence identities, timed/all-day encoding, and participant-update mechanics: not configured.
- Invitation, reschedule, cancellation, and staged-deletion confirmation effects: not configured.

### Notes Service

- Provider, access route, discovery terms, default account/folder: not configured.
- Recent/content/tag inventory mechanics, pagination, coverage indicators, and rich-content limitations: not configured.
- Stable identity, revision protections, safe append/replacement, writable tag representation, and native-object protections: not configured.
- Recoverable deletion and verification: not configured.

### Tickler Service

- Provider, access route, discovery terms, default list resolution: not configured.
- Date-only versus timed encoding, timezone, source-link storage, structured recurrence, and completion roll-forward behavior: not configured.
- Complete cross-list inventory, continuation limitations, explicit clearing, and bulk dry-run mechanics: not configured.

### Read/Review Service

- Provider, access route, discovery terms, supported input types: not configured.
- Queue/archive state mapping, reading order, pagination, durable-save verification, and transient-ID recovery: not configured.
- Content extraction status, empty versus unavailable content, and deletion verification: not configured.

### Budget Service

- Provider, approved connector, access route, discovery terms, optional web companion: not configured.
- Default budget: see Budget Settings.
- Monetary units, triage/read operations, pagination, rate limits, exclusions, splits, transfers, and native versus heuristic suggestions: not configured.
- Per-write approval, verification, clearing/reconciliation semantics, history operations, undo limits, and non-atomic operations: not configured.

### Local Workflow Tools

- Filesystem listing, hidden-metadata exclusions/cleanup, image display, and recoverable deletion mechanism: not configured.
- Mind-sweep implementation and completion signal: not configured.
- Explicit two-minute execution override and timer implementation: not configured.
- Inbox gathering mode and optional read-only background gatherers: not configured. Without parallel gathering, collect sequentially through the same service skills.

### Activity Recall Service

- Optional provider, approved read-only access, source order and exclusions: not configured.
- Source paths, schemas, timestamp validation, pagination, and inaccessible-source handling: not configured.
- Keep extracted activity in-session; configuration does not authorize source mutation or permission changes.

## Preferences and Home Location

- Home: not configured.
- Home timezone: not configured; use an IANA timezone.
- Other stable preferences: none recorded.

## Roles and Areas

- Work: not configured.
- Personal life: not configured.

## Important Locations

- Filesystem inbox: not configured.
- Filesystem reference root: not configured.
- Client support root, if used: not configured.

## Calendars

Record exact calendar names, default writable calendar, calendars requiring confirmation, and read-only calendars. No default is configured.

## Budget Settings

- Default budget ID: not configured; discover available budgets before selecting one.

## Todo Review Scope

Record work/personal domains, project containers, outcome-project review roots, restricted project parents, and preferred review groupings. Without a scope, review all active outcome projects.

## Business Action Storage

Record business-specific destinations and validation commands. If none is configured, use the Todo service. Review existing actions in place; configuration does not authorize migration or duplication.

## Weekly Review Extras

- Week planner command: none configured.
- Additional mind-sweep prompts: none configured.
- Goals source: none configured.

## Unresolved User Questions

None recorded.

## Keeping This File Current

Keep only confirmed personal context, service bindings and operating details, and unresolved questions about them. The assistant proposes changes and applies only requested or accepted edits. Re-read before editing and preserve intervening changes. User edits take precedence over older remembered context, subject to higher-priority instructions.

Keep workflow policy in skills and `AGENTS.md`. Keep secrets, review progress, live task inventories, review-decision records, and implementation task lists out of this file. Changing a binding or location does not authorize moving data, changing connector configuration, or external writes.
