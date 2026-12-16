The A Skill: this chat started after /clear. Before handling the first message, find the project (auto's Locate step) and read its board's handoff tasks (rows `handoff <#>`), following `{{SKILLS_ROOT}}/core/references/handoff-tasks.md`.
- Show the open and in-progress ones, one line each. Never take an in-progress task silently: name its session and time and ask whether it was left unclosed.
- When the user says go, take the next open task in order (1.1 before 2) under a claim, mark it in progress with this session's tag, and run its starter prompt.
- No project, no board or no handoff tasks: say so in one line and handle the message as usual.
