---
description: Generate a Playwright spec for a feature, following the repo's existing patterns
---

Write a Playwright E2E test scaffold for: $ARGUMENTS

## Method

1. **Study, don't assume.** Find `playwright.config.{ts,js}` (testDir, baseURL, fixtures, projects). Read two or three existing specs — the best-maintained ones — to learn this repo's page-object pattern, fixture setup (auth, locale, device), and assertion style. Optional: load the `spartacus` skill if this is the Spartacus repo.
2. **Propose before writing.** Show the intended spec file path, the page objects you'd add or extend, and one example test name. Wait for confirmation only if the repo has no existing e2e directory to pattern-match — otherwise write directly.
3. Write the spec: resilient selectors (`getByRole`, `getByLabel`, `data-testid` patterns the repo already uses — never brittle CSS chains or nth), explicit waits only where Playwright's auto-waiting genuinely isn't enough.
4. Run only what makes sense without a full browser run: `bunx playwright test <file> --list` to check it compiles/discovered. Full runs are for the user — report the command instead of running a long Playwright suite.
5. If auth/hardcoded credentials exist in fixtures, reuse the fixture — never inline credentials in the new spec.
