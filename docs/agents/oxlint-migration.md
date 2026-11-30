# Spec: Adopt oxlint alongside ESLint + anti-slop rules

## Problem Statement

The repo lints with ESLint flat config only (`pnpm lint` = `eslint .`). There are 65 active non-formatting rules for JS/JSX (react, react-hooks, import, jsx-a11y, @next/next, repo inline rules) and 358 ESLint rules disabled in favor of Prettier. There is no oxlint, no anti-slop coverage, and no rule-level comparison between ESLint and oxlint. CI runs ESLint only; pre-commit runs Prettier/hygiene only.

## Solution

Install oxlint alongside ESLint, add the maintained anti-slop preset `@cloudflare/oxlint-config` with its type-aware backend `tsrs`, run oxlint in CI and pre-commit alongside ESLint, and audit all 65 active ESLint rules to decide port vs keep vs replace. ESLint stays for Next.js/react-hooks gaps until `vercel/next.js#102017` lands; oxlint deduplicates overlapping diagnostics via `eslint-plugin-oxlint` flat/recommended.

## User Stories

1. As a contributor, I want `pnpm lint:oxlint` to run oxlint so new anti-slop rules are enforced without removing ESLint coverage.
2. As a maintainer, I want CI (`lint.yml`) to run oxlint on every push/PR so anti-slop failures block merges.
3. As a contributor, I want pre-commit to run oxlint so anti-slop issues are caught before commit.
4. As a maintainer, I want a rule audit doc (`docs/agents/eslint-oxlint-rule-audit.md`) listing every active ESLint rule and its port/replace/keep decision, so the migration is reviewable one rule at a time.
5. As a maintainer, I want failing oxlint rules to be temporarily off in one baseline commit, then enabled one rule at a time with fixes or explanations, matching the vendor migration skill.
6. As a contributor, I want oxlint and ESLint not to report duplicate diagnostics for the same rule.

## Implementation Decisions

- Packages (devDeps): `oxlint@^1.94.0`, `tsrs` satisfying `@cloudflare/oxlint-config` peer range (`>=7.1.0-beta.tsrs2`; install per package README), `@cloudflare/oxlint-config@0.2.0`.
- Config: `oxlint.config.ts` at repo root extending `@cloudflare/oxlint-config`, with `env`/`ignorePatterns` from the preset, project overrides for tests/scripts/console as needed, and `options.typeCheck` decided by implementer (keep separate type-check in CI if preferred).
- Baseline migration: commit passing config with newly failing rules off; then enable one rule at a time per vendor migration skill.
- Run CI on Node 26 (matching repo decision); keep `eslint-config-next` and ESLint flat config untouched except adding dedupe plugin if needed.
- Single lint-entry seam: package.json scripts (`lint`, `lint:oxlint`); CI and pre-commit consume these scripts.
- Tests: lint fixture files exercising enabled anti-slop rules; verify rule audit doc matches committed config; existing `pnpm lint` + `pnpm test` still pass.

## Testing Decisions

- Seam: lint entry points only (package.json scripts consumed by CI + pre-commit). Verified by running `pnpm lint`, `pnpm lint:oxlint`, pre-commit hook, and `pnpm test` after each ticket.
- Fixtures: small JS/JSX files triggering representative anti-slop rules (e.g. chained type assertions, object parameters, unnecessary type widening) under a `__fixtures__/` or `test-fixture` path excluded from production builds.
- Prior art: existing `src/__tests__/pages/api/update-status.test.js` uses `createMockRes`; new lint tests can be shell/Node scripts calling `oxlint` on fixtures if Vitest isn't suitable.

## Out of Scope

- Removing ESLint or `eslint-config-next` (blocked by `vercel/next.js#102017`).
- Type-aware TS migration; repo has no `.ts/.tsx` files and ESLint is not type-aware. Oxlint type-aware via `tsrs` may be enabled if implementer finds value, but is not required.
- Rewriting `prettier` formatting or `.prettierrc.js`.

## Further Notes

- Research sources: oxlint docs (migrate/plugins/type-aware), `@cloudflare/oxlint-config` npm README v0.2.0, ESLint inventory @ 1159f379 (65 active rules), wiki/tooling-and-triage.md for label vocabulary.
- Tickets: published as GitHub Issues with `ready-for-agent` + `enhancement` + `spec` on parent; tickets carry `Blocked by` text edges.
