---
description: Draft a PR description / commit message from current changes
agent: general
---

Draft a pull-request description for the current changes. The diff is below (stat first, full diff after):

!`git diff HEAD --stat && echo "---FULL-DIFF---" && git diff HEAD`

Generate:

1. **Title** — one line, imperative mood, no ticket prefix unless the branch name has one (mirror it then).
2. **Summary** — 2–4 sentences of what changed and why, not how line-by-line.
3. **Changes** — bulleted list of practical changes.
4. **Testing notes** — what was/wasn't verified, and what a reviewer should focus on.
5. **Screenshots needed** — flag if the change touches UI and can't be verified from the diff.

Style: match the repo's existing commit/PR tone if readable from recent history. If the diff is empty, say so and stop.
