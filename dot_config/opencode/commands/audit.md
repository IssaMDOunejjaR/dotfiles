---
description: Run a Lighthouse performance audit on a URL and analyze it
---

Run a Lighthouse audit on the page `$1`.

1. Run the audit (mobile, throttled, single run — these default to lab Lighthouse):

   ```sh
   bunx lighthouse "$1" --quiet --output json --output-path /tmp/opencode/lh-report.json --chrome-flags="--headless" --only-categories=performance,accessibility,best-practices,seo
   ```

   If `$2` is `desktop`, add `--preset=desktop`.

2. Load the `web-perf` skill, read `/tmp/opencode/lh-report.json`, and report per its conventions: score summary (table), top opportunities with estimated ms/KiB savings, priority fixes with effort estimates.

3. If the report contains errors or the launch fails (no Chrome on this machine), report the exact error rather than guessing.
