# Action and Note Routing

### Todo

Use the `todo` skill for every Todo service read or mutation. When a capture stays in the Todo service, follow [Organize the Next Action](../../clarify-item/references/organize-action.md) to modify it in place and preserve its ID and supporting material. For genuinely new actions, resolve the exact project ID and business storage destination first, and default to normal only after applying the priority policy. Use `todo` for error recovery and verification.

### Voice Captures

Use `todo` and the configured capture-source handling to retrieve full transcriptions and source links. Preserve both in the proposal and accepted destination. Process individually when that source's binding requires clarification rather than including them in an ordinary batch.

### Notes: Someday/Maybe, Blog Post Ideas, and Reference

Use the `notes` skill for every Notes read or mutation. Route someday/maybe items to the Notes service with `#somedaymaybe` in the body. A note may contain one idea or a loose grouping of related ideas; follow the user's preferred grouping, preserve each idea and its supporting material, and do not split or merge notes automatically. Route each blog-post idea to its own note with `#blogpostidea`. Preserve the capture's content and any useful source or memo links; drop capture IDs and other tracking metadata. Reference notes contain a clear title and the accepted raw text only. Do not create a Todo service project or task for these notes.

Delegate exact-note resolution, safe append, revision protection, and readback to `notes`; do not replace a body merely to add material.
