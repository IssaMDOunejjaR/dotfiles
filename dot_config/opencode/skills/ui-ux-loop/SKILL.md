---
name: UI/UX Loop
description: Visual discipline for any UI/frontend work — build, render, LOOK at the result, critique, fix, repeat; reuse the project's design tokens instead of inventing styles; verify every component state and viewport width before calling UI done. Use when creating or changing any page, component, layout, style, or visual behavior, when the user mentions design, UI, UX, CSS, or "make it look better", when handed a Figma link, and as the final gate before declaring UI work complete.
---

# UI/UX Loop

Styles written blind come out mediocre. This skill replaces guessing with a closed loop: **build → render → look → critique → fix**. The loop is mandatory, not advisory: UI work is not done until it has been seen rendered. You can read images — use that.

## 0. Spec first, before any style

Find the project's design source of truth and read it before writing CSS: `AGENTS.md`, `DESIGN.md`, token files, Tailwind config, component CSS.

- If the project defines its own UI workflow (e.g. Citadel's `make shots` + design-review checklist in its `AGENTS.md`), **that workflow wins** — this skill is the floor, not a replacement.
- Reuse existing tokens, component classes, spacing scales, and fonts. **Never invent a new color, radius, or one-off px value** when an existing one is close enough.
- A genuinely new design decision goes into the project's spec first (if it has one), then into code.
- Given a Figma link: read the exact colors/spacing/typography via the Figma MCP instead of eyeballing screenshots or guessing.

## 1. Build small, then render

- Implement the smallest coherent piece — one page or component, not five at once.
- Render it. Prefer the project's own capture path if one exists (screenshot script, storybook, dev server). Otherwise drive the Playwright MCP: navigate to the page, take a screenshot.
- **Look at the screenshot before anything else.** Never proceed from the code alone.

## 2. Critique pass — worst first

On each screenshot, check in this order:

1. **Broken layout** — overflow, overlap, collapsed grids, missing images/fonts, unstyled flash.
2. **Token violations** — grep the diff for hex codes and arbitrary px; every value must trace to the spec (§0).
3. **States** — every interactive element: default, hover, focus-visible, disabled; every async action: loading; every list: empty + error. Screenshot the reachable ones.
4. **Hierarchy** — one clear focal point per viewport; consistent type scale; labels/numbers treated per spec.
5. **Spacing rhythm** — gaps follow the project's scale; no orphan odd values.
6. **Contrast** — body text ≥ 4.5:1, hints ≥ 3:1, focus rings visible on all surfaces (WCAG 2.2 AA).
7. **Responsive** — at least two widths (desktop + narrow/mobile per project convention); grids collapse cleanly.

## 3. Fresh eyes

For anything beyond a tweak, hand the screenshots + spec path to the **ui-critic** subagent and fix what it flags before reporting done. Its value is detachment: it did not write the code.

## 4. Close the loop

- Fix → re-render → look again. Repeat until the checklist passes; cap around 3 rounds, then report what remains and why.
- When reporting UI work, state what you actually looked at (which screenshots, widths, states). "It compiles" is not UI verification.