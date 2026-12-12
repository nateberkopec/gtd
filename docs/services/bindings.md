# Bindings: Which Service and How to Reach It

`user-context/README.md` defines when to load each ignored private file under `user-context/`. Matching `.example.md` files supply the same structure without active providers or private identifiers. Read the profile at session start; read shared access and the relevant service binding before operations.

Each binding records:

- Provider, approved access route, and discovery terms.
- Defaults, destinations, review scope, and permissions.
- Semantic mappings, including priority, deadlines, tags, archive, and recoverable deletion.
- Operating details not reliably explained by discovery alone: query syntax, paging limits, revision protections, notification effects, approval/resume behavior, and uncertain-write recovery.
- Supported input types, unavailable capabilities, and optional web companion.

Shared access instructions may be recorded once and referenced by multiple bindings. Read the relevant binding before access; discover current tools, signatures, and account/profile IDs rather than caching them in skills. Use tool descriptions for routine argument details. Credentials remain in the connector's secure storage, never in context or Git.

Local workflow tools and optional activity-recall sources are bindings too. Their commands, paths, orchestration settings, and platform-specific details belong in context. Skill references are internal composition, not provider bindings. Harness agent declarations and extension implementations remain in their native configuration/code.

## Resolution and Failure Rules

1. Follow `user-context/README.md` to read `user-context/access.md` and the named binding under `user-context/services/`, then discover its configured operations through the approved route. Available tools do not select a provider.
2. If a required binding is missing, ask only for configuration needed by the current operation. Example values are not configured values.
3. If a capability is missing, report the exact gap. Do not substitute providers, weaken safety checks, invent a mapping, or silently omit review coverage. Ask for a representation decision when necessary; report optional unavailable features without blocking unrelated work.
4. The workflow's acceptance and `AGENTS.md` authorize scope. Connector approval is an additional requirement, not a replacement. Declined or cancelled approval means no write.
5. Preserve exact IDs and revision protections. Continue all pages and report partial coverage. Verify writes against the same identities and accepted fields. An uncertain outcome is not permission to replay a mutation.
6. Changing a binding does not authorize migration, connector reconfiguration, or external writes. Validate a replacement provider's capabilities before claiming equivalent support.

Add a new service skill only when workflows need a distinct capability with reusable operating rules. Do not create separate provider skills or a generic adapter framework merely to rename a tool.
