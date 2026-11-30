# ESLint ⇄ Oxlint Rule Audit

**Ticket:** #10
**Spec:** #7
**Branch:** ticket/10-audit
**Base:** oxlint-adoption tip
**Active rules:** 65 JS/JSX ESLint rules mapped

## Mapping Overview

| Category           | Count | Rules                                                          |
| ------------------ | ----- | -------------------------------------------------------------- |
| **port**           | 26    | Mapped to native oxlint rules                                  |
| **keep-in-ESLint** | 39    | Next.js-specific, React Compiler gaps, or no oxlint equivalent |
| **replace**        | 0     | No rules required replacement                                  |

These 26/39/0 counts are audit decisions against the 65-rule ESLint inventory. What `oxlint.config.ts` actually enforces today is narrower and is recorded under [Standards Review Fix](#standards-review-fix-commit-a72c4234).

## Standards Review Fix (commit a72c4234)

Commit `a72c4234` ("fix: resolve Standards review findings") settled the enablement question: **ESLint-only rules stay in ESLint.** Every `eslint:recommended`-style rule and every `eslint/*` rule that `eslint.config.mjs` does not enforce was turned OFF in `oxlint.config.ts`, so the two linters never disagree over the same rule (dual-linter drift). The `eslint --fix` hoisting of `src/utils/contexts/color.jsx` and `theme.jsx` was also reverted to the repo's exports-at-bottom convention.

**Actually enabled — 25 rules, all `"error"`:** 23 `unicorn/*`, `import/no-namespace`, `oxc/const-comparisons`. `@nkzw/*` and `quality/*` stay omitted (Cloudflare preset plugins unavailable in this self-contained config).

**Off with inline reason — 27 entries:**

| Group                      | Rules                                                                                                                                                                                                                                                                                                                                               | Inline reason in `oxlint.config.ts`                                                         |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- |
| `eslint:recommended`-style | `eqeqeq`, `curly`, `no-unused-vars`, `no-useless-assignment`, `prefer-promise-reject-errors`, `object-shorthand`, `prefer-object-has-own`, `no-extra-boolean-cast`, `no-accumulating-spread`                                                                                                                                                        | Not enforced by `eslint.config.mjs`; enabling only in oxlint creates dual-linter drift      |
| Console                    | `no-console`                                                                                                                                                                                                                                                                                                                                        | Console diagnostics intentional in error boundary, auth failures, tests                     |
| Site-specific unicorn      | `unicorn/no-empty-file`, `unicorn/consistent-function-scoping`                                                                                                                                                                                                                                                                                      | Intentional empty skeleton at `src/skeleton/custom.js`; `vi.mock` factories must stay local |
| TypeScript                 | `typescript/no-require-imports`                                                                                                                                                                                                                                                                                                                     | CommonJS `require()` required by `next.config.js`, `tailwind.config.js`, `.prettierrc.js`   |
| React dedup (ticket #14)   | `react/purity`, `react/no-unknown-property`                                                                                                                                                                                                                                                                                                         | Duplicates of ESLint's `react-hooks/purity` and `react/no-unknown-property`                 |
| `eslint/*` duplicates      | `eslint/prefer-arrow-callback`, `eslint/no-dupe-keys`, `eslint/no-useless-escape`, `eslint/no-global-assign`, `eslint/prefer-const`, `eslint/no-prototype-builtins`, `eslint/no-case-declarations`, `eslint/no-promise-executor-return`, `eslint/no-var`, `eslint/preserve-caught-error`, `eslint/no-constant-binary-expression`, `eslint/no-empty` | Duplicates of ESLint rules already enforced by `eslint.config.mjs`                          |

The 26 **port** rules below are mapping decisions only: none of them are enumerated in `oxlint.config.ts` yet, so they are not enforced by oxlint today.

## Ticket #14: Overlap Deduplication

Two rules existed in both ESLint and oxlint. Disabled in oxlint to avoid duplicate diagnostics:

| ESLint Rule                 | Oxlint Rule                 | Resolution                                                                              |
| --------------------------- | --------------------------- | --------------------------------------------------------------------------------------- |
| `react-hooks/purity`        | `react/purity`              | **Dedup**: disabled in oxlint (keep in ESLint — React Compiler gap)                     |
| `react/no-unknown-property` | `react/no-unknown-property` | **Dedup**: disabled in oxlint (keep in ESLint — from `eslint-plugin-react` recommended) |

**Method**: Manual disable in `oxlint.config.ts` (cleaner, keeps config self-contained, no extra dependency).

---

## Detailed Rule Mappings

### React (17 rules)

| ESLint Rule                      | Oxlint Equivalent                | Decision           | Reason                                                            |
| -------------------------------- | -------------------------------- | ------------------ | ----------------------------------------------------------------- |
| `react/display-name`             | `react/display-name`             | **port**           | oxlint native react plugin                                        |
| `react/jsx-key`                  | `react/jsx-key`                  | **port**           | oxlint native react plugin                                        |
| `react/jsx-no-comment-textnodes` | `react/jsx-no-comment-textnodes` | **port**           | oxlint native react plugin                                        |
| `react/jsx-no-duplicate-props`   | `react/jsx-no-duplicate-props`   | **port**           | oxlint native react plugin                                        |
| `react/jsx-no-undef`             | `react/jsx-no-undef`             | **port**           | oxlint native react plugin                                        |
| `react/jsx-uses-react`           | —                                | **keep-in-ESLint** | Next.js 13+ automatic runtime; React auto-imported, rule obsolete |
| `react/jsx-uses-vars`            | —                                | **keep-in-ESLint** | Next.js automatic runtime; variable-usage detection redundant     |
| `react/no-children-prop`         | `react/no-children-prop`         | **port**           | oxlint native react plugin                                        |
| `react/no-danger-with-children`  | `react/no-danger-with-children`  | **port**           | oxlint native react plugin                                        |
| `react/no-deprecated`            | —                                | **keep-in-ESLint** | No oxlint equivalent; would need custom rule or oxc plugin        |
| `react/no-direct-mutation-state` | `react/no-direct-mutation-state` | **port**           | oxlint native react plugin                                        |
| `react/no-find-dom-node`         | `react/no-find-dom-node`         | **port**           | oxlint native react plugin                                        |
| `react/no-is-mounted`            | `react/no-is-mounted`            | **port**           | oxlint native react plugin                                        |
| `react/no-render-return-value`   | `react/no-render-return-value`   | **port**           | oxlint native react plugin                                        |
| `react/no-string-refs`           | `react/no-string-refs`           | **port**           | oxlint native react plugin                                        |
| `react/no-unescaped-entities`    | `react/no-unescaped-entities`    | **port**           | oxlint native react plugin                                        |
| `react/require-render-return`    | `react/require-render-return`    | **port**           | oxlint native react plugin                                        |

### react-hooks (16 rules, mapped under `react` namespace in oxlint)

| ESLint Rule                               | Oxlint Equivalent                   | Decision           | Reason                                                     |
| ----------------------------------------- | ----------------------------------- | ------------------ | ---------------------------------------------------------- |
| `react-hooks/config`                      | —                                   | **keep-in-ESLint** | No oxlint equivalent; config-only rule not in oxlint       |
| `react-hooks/error-boundaries`            | `react/error-boundaries`            | **port**           | oxlint native react plugin                                 |
| `react-hooks/exhaustive-deps`             | `react/exhaustive-deps`             | **keep-in-ESLint** | React Compiler gap; compiler handles dependency tracking   |
| `react-hooks/gating`                      | —                                   | **keep-in-ESLint** | No oxlint equivalent                                       |
| `react-hooks/globals`                     | `react/globals`                     | **port**           | oxlint native react plugin                                 |
| `react-hooks/immutability`                | `react/immutability`                | **port**           | oxlint native react plugin                                 |
| `react-hooks/incompatible-library`        | `react/incompatible-library`        | **port**           | oxlint native react plugin                                 |
| `react-hooks/preserve-manual-memoization` | `react/preserve-manual-memoization` | **port**           | oxlint native react plugin                                 |
| `react-hooks/purity`                      | `react/purity` (off in config)      | **keep-in-ESLint** | React Compiler gap; also already off in `oxlint.config.ts` |
| `react-hooks/refs`                        | `react/refs`                        | **port**           | oxlint native react plugin                                 |
| `react-hooks/rules-of-hooks`              | `react/rules-of-hooks`              | **keep-in-ESLint** | React Compiler gap; compiler enforces hook rules           |
| `react-hooks/set-state-in-effect`         | `react/set-state-in-effect`         | **port**           | oxlint native react plugin                                 |
| `react-hooks/set-state-in-render`         | `react/set-state-in-render`         | **port**           | oxlint native react plugin                                 |
| `react-hooks/static-components`           | `react/static-components`           | **port**           | oxlint native react plugin                                 |
| `react-hooks/unsupported-syntax`          | `react/unsupported-syntax`          | **port**           | oxlint native react plugin                                 |
| `react-hooks/use-memo`                    | `react/use-memo`                    | **port**           | oxlint native react plugin                                 |

### import (1 rule)

| ESLint Rule                          | Oxlint Equivalent | Decision           | Reason                                                               |
| ------------------------------------ | ----------------- | ------------------ | -------------------------------------------------------------------- |
| `import/no-anonymous-default-export` | —                 | **keep-in-ESLint** | No oxlint equivalent; opt-in import plugin doesn't include this rule |

### jsx-a11y (6 rules)

| ESLint Rule                             | Oxlint Equivalent   | Decision           | Reason                                              |
| --------------------------------------- | ------------------- | ------------------ | --------------------------------------------------- |
| `jsx-a11y/alt-text`                     | `jsx_a11y/alt-text` | **port**           | oxlint jsx-a11y plugin (note: underscore separator) |
| `jsx-a11y/aria-props`                   | —                   | **keep-in-ESLint** | No oxlint equivalent; opt-in jsx-a11y plugin        |
| `jsx-a11y/aria-proptypes`               | —                   | **keep-in-ESLint** | No oxlint equivalent; opt-in jsx-a11y plugin        |
| `jsx-a11y/aria-unsupported-elements`    | —                   | **keep-in-ESLint** | No oxlint equivalent; opt-in jsx-a11y plugin        |
| `jsx-a11y/role-has-required-aria-props` | —                   | **keep-in-ESLint** | No oxlint equivalent; opt-in jsx-a11y plugin        |
| `jsx-a11y/role-supports-aria-props`     | —                   | **keep-in-ESLint** | No oxlint equivalent; opt-in jsx-a11y plugin        |

### @next/next (22 rules)

| ESLint Rule                             | Oxlint Equivalent | Decision           | Reason                                                                                                        |
| --------------------------------------- | ----------------- | ------------------ | ------------------------------------------------------------------------------------------------------------- |
| All @next/next rules (`@next/next/...`) | —                 | **keep-in-ESLint** | Next.js-specific rules; not covered by oxlint `@next/next` plugin (different from `@next/eslint-plugin-next`) |

### repo inline (3 rules)

| ESLint Rule       | Oxlint Equivalent | Decision           | Reason                                                               |
| ----------------- | ----------------- | ------------------ | -------------------------------------------------------------------- |
| `import/no-cycle` | —                 | **keep-in-ESLint** | No oxlint equivalent; import plugin opt-in doesn't include this rule |
| `import/order`    | —                 | **keep-in-ESLint** | No oxlint equivalent; import plugin opt-in doesn't include this rule |
| `no-else-return`  | —                 | **keep-in-ESLint** | No oxlint equivalent                                                 |

---

## Verification Against `oxlint.config.ts`

The audit aligns with the baseline `oxlint.config.ts` committed in ticket #9, ticket #14 dedup, and the Standards review fix in commit `a72c4234`:

- **25 rules enabled** at `"error"` in `oxlint.config.ts`: 23 `unicorn/*`, `import/no-namespace`, `oxc/const-comparisons`.
- **27 entries explicitly `"off"`** in `oxlint.config.ts`, each with an inline reason (dual-linter drift, intentional console use, skeleton placeholder, `vi.mock` scoping, CommonJS `require()`, and dedup against ESLint). These are deliberate final states, not pending suppressions.
- **ESLint-only rules stay in ESLint**: all 12 `eslint/*` entries and the 9 `eslint:recommended`-style rules are off in oxlint because `eslint.config.mjs` is their single source of truth.
- **`react/purity`** is off in `oxlint.config.ts`, consistent with marking `react-hooks/purity` as **keep-in-ESLint** due to React Compiler gap. (Deduped per #14: disabled in oxlint to avoid duplicate of ESLint's `react-hooks/purity`.)
- **`react/no-unknown-property`** is off in `oxlint.config.ts`. (Deduped per #14: disabled in oxlint to avoid duplicate of ESLint's `react/no-unknown-property` from `eslint-plugin-react`.)
- No `@next/next` rules appear in `oxlint.config.ts` because they have no oxlint equivalents (all marked keep-in-ESLint).
- `import/no-namespace` is **enabled** (`"error"`) in `oxlint.config.ts`; it has no ESLint counterpart, so it causes no drift. Our `import/no-anonymous-default-export` still has no oxlint equivalent → keep-in-ESLint.

---

## Mapping Summary Counts

- **port**: 26 rules → native oxlint equivalents exist; none of them are enumerated in `oxlint.config.ts` yet
- **keep-in-ESLint**: 39 rules → remain in `eslint.config.mjs`, no oxlint equivalent or Next.js-specific gaps
- **replace**: 0 rules → no oxlint alternative identified requiring replacement
- **config state after `a72c4234`**: 25 rules enabled at `"error"`, 27 entries `"off"` with inline reasons, `@nkzw/*` and `quality/*` omitted

---

## Next Steps

1. Decide whether to enumerate the 26 ported rules in `oxlint.config.ts` (they are mapped but not enforced today).
2. Do NOT re-enable the `eslint:recommended`-style or `eslint/*` rules turned off by `a72c4234`, and do NOT touch CI/pre-commit (#11/#12) per ticket boundaries.
3. This audit was merged from `ticket/10-audit` into `oxlint-adoption`, then into `dev` and `main`; no further branch work is needed.
