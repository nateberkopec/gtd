# Service and Workflow Skills

This toolkit has two kinds of skills. Both use the normal skill format; no custom loader or dispatch layer is required.

## Service Skills: How to Use a Service

Service skills define operations, state-preservation rules, and verification requirements for a capability. They do not choose a provider or decide the user's GTD dispositions.

| Service | Skill |
| --- | --- |
| Todo | `todo` |
| Email | `email` |
| Calendar | `calendar-management` |
| Notes | `notes` |
| Tickler | `tickler` |
| Read/review | `read-review` |
| Budget | `budget` |

Use a consistent service-skill structure: resolve the binding, read/resolve targets, create or mutate, and verify. Include only sections the service needs. Preserve exact identities, unrelated state, complete-inventory requirements, and uncertain-write handling. Keep provider names, URLs, API fields, query syntax, pagination mechanics, and connector quirks in the binding rather than the skill.

For example, `notes` explains how to resolve one exact note, read it before appending, preserve existing content, and verify the result. It does not decide that an idea should become a someday/maybe note.

## Workflow Skills: How to Execute GTD

Workflow skills decide what to review, what information means, which disposition to propose, and when to call service skills. Examples include `process-inbox`, `weekly-review`, `clarify-item`, and `review-budget`.

Refer to a service role and its skill: "Use the `notes` skill to create a note in the Notes service." Do not repeat operation names, access instructions, provider fields, or pagination recipes. A workflow may require a complete inventory; the service skill and binding explain how to obtain it.

Keep GTD policy here: priority meanings, deadline versus resurfacing distinctions, review windows, proposal formats, tags such as `#somedaymaybe`, and authorization boundaries. Provider representations of these meanings belong in the binding.

For example, `process-inbox` decides that an accepted blog idea becomes its own note containing `#blogpostidea`, then delegates creation and verification to `notes`.

## Bindings: Which Service and How to Reach It

`USER_CONTEXT.md` is the authoritative, ignored local configuration. `USER_CONTEXT.example.md` supplies the same structure with no active providers or private identifiers.

Each binding records:

- Provider, approved access route, and discovery terms.
- Defaults, destinations, review scope, and permissions.
- Semantic mappings, including priority, deadlines, tags, archive, and recoverable deletion.
- Operating details not reliably explained by discovery alone: query syntax, paging limits, revision protections, notification effects, approval/resume behavior, and uncertain-write recovery.
- Supported input types, unavailable capabilities, and optional web companion.

Shared access instructions may be recorded once and referenced by multiple bindings. Read the relevant binding before access; discover current tools, signatures, and account/profile IDs rather than caching them in skills. Use tool descriptions for routine argument details. Credentials remain in the connector's secure storage, never in context or Git.

Local workflow tools and optional activity-recall sources are bindings too. Their commands, paths, orchestration settings, and platform-specific details belong in context. Skill references are internal composition, not provider bindings. Harness agent declarations and extension implementations remain in their native configuration/code.

## Resolution and Failure Rules

1. Resolve the named service from `USER_CONTEXT.md`, then discover its configured operations through the approved route. Available tools do not select a provider.
2. If a required binding is missing, ask only for configuration needed by the current operation. Example values are not configured values.
3. If a capability is missing, report the exact gap. Do not substitute providers, weaken safety checks, invent a mapping, or silently omit review coverage. Ask for a representation decision when necessary; report optional unavailable features without blocking unrelated work.
4. The workflow's acceptance and `AGENTS.md` authorize scope. Connector approval is an additional requirement, not a replacement. Declined or cancelled approval means no write.
5. Preserve exact IDs and revision protections. Continue all pages and report partial coverage. Verify writes against the same identities and accepted fields. An uncertain outcome is not permission to replay a mutation.
6. Changing a binding does not authorize migration, connector reconfiguration, or external writes. Validate a replacement provider's capabilities before claiming equivalent support.

Add a new service skill only when workflows need a distinct capability with reusable operating rules. Do not create separate provider skills or a generic adapter framework merely to rename a tool.
