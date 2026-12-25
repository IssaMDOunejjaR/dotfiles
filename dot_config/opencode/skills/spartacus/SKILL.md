---
name: Spartacus
description: SPA Spartacus (Angular) storefront pitfalls — CMS component mapping, outlets, configuration, OCC API usage, SSR. Use when working on Spartacus components, config, CMS-driven content, or SAP Commerce integration.
---

# SAP Spartacus Playbook

Spartacus is Angular + SAP Commerce Cloud (OCC API). This skill encodes the pitfalls; the repo's exact Spartacus/Angular version and conventions live in the project's `AGENTS.md` — read it first and verify version-specific behavior.

## Core patterns

- **Di tokens, never string tokens.** Use Spartacus's exported DI tokens (`CmsComponent`, `RoutingConfig`, etc.). Ignoring a token usually compiles but breaks at runtime.
- **CMS component mapping**: custom components are wired by mapping the CMS type code in `B2cStorefrontModule.withConfig({ cmsComponents: { MyType: { component: MyComponent } } })` — or via the project's extended CMS mapping module. Check how the repo wires it; some projects use the `cms-mapping` feature libraries pattern.
- **Outlets** (`<ng-template cxOutlet="…">`) inject CMS slots' content without forking standard-library components. Prefer an outlet over forking. Check which outlet positions the project already uses in its config.
- **`providedIn: 'root'`** scope rules: Spartacus services are mostly root-provided; when injecting into a lazy feature module double-check instances aren't shared unintentionally.
- **OCC endpoints**: never call SAP Commerce APIs with `fetch`/`HttpClient` directly. Route through a Spartacus API service (`OccEndpointsService` / adapter pattern) so baseUrl, OCC version, and auth are handled and testable. Registering a new endpoint goes in `OccEndpoints` config, not a hardcoded string.
- **Routing**: CMS-driven pages are routed by Spartacus core (CMSRouteComponent + RoutingConfig). Adding an Angular `Route` directly for a CMS page breaks CMS-driven navigation. Use `ConfigurableRoutes`/semantic routes.
- **ConfigModule.withConfig**: many small config modules (project's convention), not one giant one. Feature configs (cart, checkout, user…) must be lazy (`provideConfig` with `featureModules`), not eagerly imported.

## SSR

- Browser-only APIs (window, localStorage, IntersectionObserver) must be guarded (`isPlatformBrowser`) or SSR crashes or serializes wrong content.
- Spartacus SSR is strict about state transfer — custom state must use Spartacus's `StateUtils` or NgRx entities, not ad-hoc services, or the client re-fetches everything.
- Verify SSR behavior locally with the project's ssr/dev:ssr scripts (see AGENTS.md).

## Version caution

Spartacus versions differ materially (5.x, 6.x, 21.x fully restructured / Angular 20 LSP mechanics, library structure). Before answering anything "how do Spartacus versions X do Y", confirm the version from `package.json` and rely on docs when unsure. Do not guess deprecations.

## Testing

- Component tests: mock CMS components / `CmsComponentData` (it's `{ data$: Observable<T> }` — use `of()` rather than `BehaviorSubject` unless the test needs values re-emitted).
