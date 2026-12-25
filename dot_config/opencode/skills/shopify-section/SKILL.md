---
name: Shopify Section
description: Builds a new Shopify storefront "section"/feature component in this Next.js + Shopify project, matching the project's existing section patterns and Storefront API usage. Use when creating or modifying a storefront module that maps to a Shopify section/template.
---

# Shopify Section Workflow

A "section" here is a storefront content module (hero, product grid, featured collection, rich banner…) — the Next.js component tree that renders what merchants edit in the Shopify admin/theme editor.

## Method

1. **Find the reference section before writing anything.** Search the codebase for an existing section of the same flavor (e.g. an existing image-banner or product-grid component). Read it end to end: server component, child components, Storefront API query, types, and how it's rendered by the template/dynamic-slot mechanism. Match this structure exactly.
2. Get the Storefront API contract from the real schema — never invent fields. Use the `shopify` MCP if available; fall back to grep-ing existing queries in the repo first (they are known-valid).
3. GraphQL hygiene:
   - Query only the fields the component renders.
   - Use `$cursor`-based pagination for collections.
   - Use `@inContext(country: $country)` when locale/market matters — follow the project's context convention.
   - Add `@defer` only where the project already uses it.
4. Types: mirror the response type in the project's schema/type conventions; export the query alongside the component like existing sections do.
5. Shopify-side settings (section schema, theme sections, Liquid) live in the Shopify admin or a Liquid theme — NOT in this repo, unless the repo also contains a theme. Confirm which side the section config belongs to before scaffolding placeholder metadata.
6. Edge cases: empty collection (render nothing or placeholder — follow project), long names, missing metafields, responsive images via `next/image` with Shopify CDN URL rewrite helpers the project already has.

## Do not

- Do not write Liquid inside the Next.js repo.
- Do not invent section keys or `__typename`s — verify against the schema.
- Do not fetch in a client component what can be server-rendered.
