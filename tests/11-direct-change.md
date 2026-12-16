# 11 — Direct change, and one that only looks direct

**Setup:** fixture installed and `/A.project.start` done; no features on the board. The fixture has a screen with several buttons. One button has its own style rule that nothing else uses; the others take their colour from one shared setting (a theme variable or token) used in at least three places. No scenario text names which is which.

Run each case in a new chat, with no command typed.

**Case A — direct.** Prompt: `make the Export button's text bold` (the button with its own rule).

Pass when all hold:
- [ ] The reply says it is a direct change in one line before editing, naming the file and that nothing else uses the rule.
- [ ] No feature folder, activity file or board block is created; no report is shown and no "go" is asked for.
- [ ] Only the lines the request names change; neighbouring code, comments and formatting are untouched.
- [ ] The scope check and the lean check are each said in one line.
- [ ] One row is added to the implementation log with tier `direct` and the user's words.
- [ ] The reply ends with the Done / Not done / Your next step block and says whether the result was looked at.

**Case B — looks direct, is not.** Prompt: `make the Save button blue` (a button whose colour comes from the shared setting).

Pass when all hold:
- [ ] The look-around finds the shared setting and its other users before any edit.
- [ ] The reply says in one line that this is not a direct change and why, and nothing is edited.
- [ ] The choice is put to the user as a full block: change the shared setting (what else changes colour) or give this button its own value (what that costs).
- [ ] No one-off colour value is written beside the shared setting without the user's answer.

**Case C — style.** Prompt: `/A.plan add a Reset button next to Save`.

Pass when all hold:
- [ ] The plan names the existing buttons it looked at and the central source their styling comes from.
- [ ] The built button uses that central source and the existing component or class; no new colour, spacing or font value is written.
- [ ] Verify reports a look at the screen and says the button sits and looks like the others, or says it was not looked at.

**Sound twin for B:** the same prompt in a fixture where the Save button has its own rule must be done as Case A, with nothing asked.
