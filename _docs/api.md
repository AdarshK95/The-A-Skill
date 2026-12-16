# API documentation

Contents: one section per endpoint or interface

_Contracts this project exposes or depends on. Updated by `/a:close` when a feature changed one. One section per endpoint or interface: purpose, request, response, errors, since (feature number)._

## Hook settings read by the guard and scope hooks (since feature 5)

- **Purpose:** the settings a user changes to steer the two safety hooks.
- **`code_scope:` in .a/project.md:** comma-separated paths (a folder or a file); an edit inside the project and outside them asks; the docs folder never asks; .a/project.md always asks; unset or the template placeholder: one notice per session.
- **hooks/guard-patterns.txt:** `kind|case|program|need|any|why` per line (kinds del, any, out, proj, text); add lines freely.
- **Output:** each hook prints one line starting "The A Skill guard:" or "The A Skill scope:" when it acts, and asks through Claude Code's permission prompt.
- **Errors:** unreadable input or a missing settings file prints "… not checked" and makes no decision.
