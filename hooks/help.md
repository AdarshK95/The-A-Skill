━━━━━━━━━━━━━━━━━━━━━━━━━━
  THE A SKILL · COMMANDS
━━━━━━━━━━━━━━━━━━━━━━━━━━

WORKFLOW
  ① Rootcause (optional) → ② Plan → ③ Review → ④ Build → ⑤ Build Review → ⑥ Verify (optional) → ⑦ Close
  After a clean build review the work is considered closed (not marked Closed). /a:verify and /a:close are your choice.

── STAGES ━━━━━━━━━━━━━━━━━━━
▸ /a:rootcause ------ find the cause of something broken, before any fix
▸ /a:plan ----------- write the plan for new or changed work, then stop for your go
▸ /a:review --------- a fresh reviewer checks the plan before you approve it
▸ /a:build ----------- your approval: build the plan step by step, ending in the build review
▸ /a:build-review ---- check the build meets the plan (/a:build runs it; you can too)
▸ /a:verify ---------- optional: check the finished build against your intent
▸ /a:close ---------- close the work: say "close", "verified" or "skip verification and close"
▸ /a:breakdown ------ split a big or messy request into ordered goals; sorts messages sent while work runs

── WHERE THINGS STAND ━━━━━━━━━━━━━━━━━━━
▸ /a:status [n] ------------------------ the board, or one work (no model call)
▸ /a:resume -------------------------- open work of each project, and work considered closed in the last 72 hours
▸ /a:resume-open-feature-list [name] ---- every open work of one project
▸ /a:prepare-clear --------------------- get ready for /clear
▸ /a:handoff -------------------------- hand the work to another session or person

── COMMIT LOOP ━━━━━━━━━━━━━━━━━━━
▸ /a:commit ------------ the whole loop: commit, push, pull request, wait for Copilot, sort the comments
▸ /a:commit-push ------- commit the work and push it to a branch that passes the repository rules
▸ /a:commit-pr ---------- open or reuse the pull request and ask Copilot to review it
▸ /a:commit-wait -------- wait in the background for the Copilot review
▸ /a:commit-triage ------- judge each Copilot comment: this change, ours, or someone else's
▸ /a:commit-live-test ---- after the merge: check it landed on dev and test it live

── OTHER ━━━━━━━━━━━━━━━━━━━
▸ /a:rootcause-leave-no-stone-unturned ---- whole-project review
▸ /a:skill-update ------------------------- check for a newer release and update on your yes
▸ /a:extractor --------------------------- add someone else's skill: explains it, then installs it as an add-on on your yes
▸ /a:help ------------------------------- this list
