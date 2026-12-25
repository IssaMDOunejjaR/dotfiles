---
name: Web Performance
description: Interprets Lighthouse and Core Web Vitals reports and prioritizes fixes for Next.js and Angular (Spartacus) storefronts. Use for audits, performance regressions, and CWV questions.
---

# Web Performance Playbook

Use this skill whenever analyzing a Lighthouse report, a CrUX/CWV regression, or a "page is slow" report.

## Thresholds

| Metric | Good | Needs improvement | Poor |
| --- | --- | --- | --- |
| LCP | ≤ 2.5 s | ≤ 4.0 s | > 4.0 s |
| INP | ≤ 200 ms | ≤ 500 ms | > 500 ms |
| CLS | ≤ 0.1 | ≤ 0.25 | > 0.25 |
| FCP | ≤ 1.8 s | ≤ 3.0 s | > 3.0 s |
| TTFB | ≤ 800 ms | ≤ 1.8 s | > 1.8 s |
| Lighthouse score | ≥ 90 | 50–89 | < 50 |

Note: lab Lighthouse data ≠ field data. A perfect lab run can still fail INP if my-device-throttling differs from real users. Flag this when the user reports slow UX but scores look fine.

## How to read a Lighthouse JSON report

1. Read `categories.performance.score` first, then each failing `auditRef`.
2. Focus on the metrics audits (fcp, lcp, tbt, cls, speed-index) and the `opportunities/` section (estimated savings). Opportunities = wins; diagnostics = context.
3. Report estimated savings (ms / KiB) next to each fix so the user can prioritize by impact × effort.
4. Ignore low-value noise (third-party blocking on internal admin pages, PWA category missing) unless asked.

## High-impact fixes — Next.js storefront

- **LCP**: `next/image` with proper `sizes`/`priority` for the hero; files served at correct width (Shopify CDN usually gives responsive variants — pass the right URL params); check the LCP image is not lazy-loaded (`loading="lazy"` on the LCP element is an anti-pattern), not font (`next/font/local` or `next/font/google` with `display: swap`/preload)
- **Bundle size**: verify server components are actually server components (`"use client"` creep); dynamic `import()` for below-fold widgets (carousels, cookie banners); check `tailwind.config` purge content globs
- **TBT/INP**: hydration cost — find the biggest client component and split it; avoid synchronous `useEffect` chains doing data fetching that should be SSR'd
- **TTFB**: caching headers, `revalidate`, or CDN edge caching for the storefront page

## High-impact fixes — Angular / Spartacus storefront

- **Initial JS**: route-level lazy loading must be real (check `main.js` size — a fat main chunk means something eager-imports Spartacus features); use `ssrStrict` / hybrid lazy loading per page where the version supports it
- **LCP**: defer non-critical CMS slots; ensure the hero banner image is preloaded at first paint, not injected late after app bootstrap
- **INP/TBT**: zone pollution — look for frequent change detection (interval timers, scroll listeners outside NgZone); move heavy work out of the boot path
- **Spartacus-specific**: check state transfer and SSR serialization — a misconfigured SSR setup ships oversized serialized state or forces the client to re-fetch everything (see the Spartacus skill's SSR section); check route-level lazy loading in `spartacus-config` for the OCC feature modules

## Reporting

Always end the analysis with:

1. Top 3 fixes by estimated impact, with effort estimate (trivial / medium / needs refactor)
2. What was checked and is fine (one line each)
3. Whether the report came from throttle settings and if field data validation is advised
