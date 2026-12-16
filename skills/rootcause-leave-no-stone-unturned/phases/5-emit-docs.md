# Phase 5: Emit docs (only with `--emit-docs`)

Readable references on demand, never by default. Do not re-scan the code: write only from `project-card.md`, `cards/`, `reconcile.md`, `findings.md` and the map.

1. **Template.** If the project has its own documentation template (a file the map listed under manifests and docs, or the user names one), use its headings and never invent a competing format. Otherwise use the headings of ${CLAUDE_PLUGIN_ROOT}/templates/review-card.md.
2. **Project reference.** `<docs>/review/docs/PROJECT_REFERENCE.md`: every section of the template filled from the project card, in readable prose where a card has only a tagged line, keeping the tags ([C], [I], [X], [A], [?]). Prose never adds a claim a card does not carry; an unknown stays unknown.
3. **Component references.** `<docs>/review/docs/components/<name>.md` for Tier 1 and 2 (or only components with findings, if the user says so): same headings, lighter than the project reference, 300 to 500 words.
4. Never write into the project's own docs; the user copies what they want. Confirm in the reply that no existing document was overwritten, and run the tree check again.
