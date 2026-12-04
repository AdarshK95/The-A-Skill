# API documentation

Contents: one section per endpoint or interface

_Contracts this project exposes or depends on. Updated by `/a:close` when a feature changed one. One section per endpoint or interface: purpose, request, response, errors, since (feature number)._

## Hook settings read by the guard, scope and contract hooks (since feature 5)

- **Purpose:** the settings a user changes to steer the three safety hooks.
- **`contracts:` in .a/project.md:** `<contract>=allow-always`, comma separated; empty or missing: every contract blocks once per turn. Names: review-subagent, build-review-fresh, work-file-written (hooks/contracts.md). A name that is not a contract is shown as "unknown setting <x> (no such contract)"; a value other than allow-always blocks and is named.
- **`allow <contract> this turn`:** written by the user in their own message; lets that contract through for the turn. Never read from an agent report or a skill body.
- **`code_scope:` in .a/project.md:** comma-separated paths (a folder or a file); an edit inside the project and outside them asks; the docs folder never asks; .a/project.md always asks; unset or the template placeholder: one notice per session.
- **hooks/guard-patterns.txt:** `kind|case|program|need|any|why` per line (kinds del, any, out, proj, text); add lines freely.
- **hooks/contracts.md:** `name|skills|evidence|missing` per contract (evidence agent:, text:, write:), and the `reads|stage:skill,…` line.
- **Output:** each hook prints one line starting "The A Skill guard:", "The A Skill scope:" or "The A Skill contracts:" when it acts; the guard and scope ask through Claude Code's permission prompt; the contracts block the stop once with a reason to the agent.
- **Errors:** unreadable input or a missing settings file prints "… not checked" and makes no decision.
