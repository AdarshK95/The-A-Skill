I compared both videos with The A Skill's stages. Most of what they describe is already in the skill. Three small gaps fit naturally; nothing was edited.

1. The underlying problems the videos describe
First video (proving code correct)

Tests only cover the inputs someone thought of. The bug in the video was at a limit: a list of about a billion items, where two big positions add up past the largest number the computer holds. No one thought to test there.
When one author writes both the code and its tests, both have the same blind spots.
State the promise first. Say what the caller must guarantee and what the code guarantees back, then check the code against that promise, not against examples.
Ask whether any input breaks the promise. When one does, you get the exact input that fails, not just "wrong".
Never make a check pass by weakening the promise.
A check can be right about the wrong thing. The 1986 proof assumed numbers could grow without limit, and the checked form of a program can differ from what actually runs.
Spend rigour where a bug costs more than the check does.
Second video (working habits with AI)

Models grade their own work too kindly. An independent judge catches more.
Attack the premise. A weak starting idea gets multiplied, not fixed.
Vague rules drift; concrete pass/fail checks hold.
Restate the goal in your own words and list your assumptions before starting.
Keep human approval on actions that can't be undone. Let the AI act alone only on mistakes you can undo.
Agents leave polite comments that excuse a requirement they skipped.
Too many rules crowd the context and make the model worse.
2. What is already covered, so nothing needs adding
Problem	Where the skill already handles it
Weakening a check to make it pass	build/SKILL.md:13 ("never edit a failing check… so that it passes") and the "weakened in the same change" line in build-review/SKILL.md:45
Checking the wrong thing	The Identity invariant: checked on the intended target and environment
Getting the exact failing input	The fresh reviewer must give each Fail as a concrete input, state and outcome
Spending rigour by cost	Tiers S to XL
Independent judge	A fresh subagent that never saw the chat. A reviewer from a different model family isn't available inside the host, so adding one would be process with no payoff.
Attacking the premise	Review check 0 (review/SKILL.md:22), plus the User summary's "what must be true for the result to serve it"
Concrete checks, restating the ask, listing assumptions	The Ambiguity and Open goals rules, Breakdown's "Read as" line and the Assumptions list
Irreversible actions	hooks/session.md:39 needs an explicit go for each one
3. Three additions that fit and are cheap
A. Each Done check names the limit it is tested at. In the Done rule in docs/filling.md:6, add one clause: a Done line about a range of inputs or sizes names the limit it is checked at (empty, one, the maximum, just past the maximum).

Why: this is the first video's core problem. Today "one check per requirement" is satisfied by a typical example, and the builder picks that example, so it carries the builder's blind spots.
Cost: about 20 words, and one extra input per check that has a limit. Lines with no range (a label, a page layout) are unaffected.
B. The fresh reviewer tries to break each Done line. In the brief at build-review/SKILL.md:23, add: for each Done line, name the input most likely to break it, and run that input when doing so is cheap.

Why: today the reviewer reruns the builder's own checks, so it inherits the same blind spots. This is the "is there any input that breaks it?" question, asked by someone who didn't write the code.
Cost: L and XL work only, where the fresh review already runs. Build step 5's "no other test" limit already exempts the fresh reviewer, so nothing conflicts.
C. One more line in "Ways work only looks done". The list at build-review/SKILL.md:39-48 gets: "a comment, TODO or 'for now' note that explains a requirement away instead of meeting it."

Why: build step 4 already says a narrowed requirement must be reported in the reply, but nothing catches the case where it is only explained away in a code comment.
Cost: one line.
If you want only one, B gives the most value per token, because it is the only one that brings independent eyes to the inputs.

