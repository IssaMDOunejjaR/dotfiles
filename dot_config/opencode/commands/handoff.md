---
description: Write a session handoff note for the next session
agent: build
---

Write a handoff note to `.opencode/handoff.md` in the current project.

Working tree at the time of writing:

!`git status --short && echo "---STAT---" && git diff HEAD --stat`

Keep the whole file under 60 lines and use this structure:

1. **Goal** — what we were trying to achieve, one paragraph.
2. **Decisions** — choices made and why, including rejected alternatives.
3. **State** — what works, what is verified, what is unverified.
4. **Files touched** — paths with a one-line note each.
5. **Open questions** — anything unresolved or needing a human decision.
6. **Next step** — the single next action.

Be specific: name files, functions, commands, and error messages. Omit anything
the next session can rediscover cheaply from the repo. Do not summarize the
conversation chronologically, and do not include code blocks longer than a few
lines.
