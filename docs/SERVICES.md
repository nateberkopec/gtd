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

## Bindings and Resolution

Before accessing or configuring a service, resolving a missing capability, or changing a provider, read [Bindings and Resolution](services/bindings.md). It defines private configuration, discovery, approval, coverage, verification, and failure behavior.
