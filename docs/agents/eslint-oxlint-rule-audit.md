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

The audit aligns with the baseline `oxlint.config.ts` committed in ticket #9, plus ticket #14 dedup:

- **51 rules temporarily off** in `oxlint.config.ts` (eqeqeq, curly, no-unused-vars, etc.) are application-level suppressions, unrelated to the 65 active JS/JSX rules mapped here.
- **`react/purity`** is off in `oxlint.config.ts`, consistent with marking `react-hooks/purity` as **keep-in-ESLint** due to React Compiler gap. (Deduped per #14: disabled in oxlint to avoid duplicate of ESLint's `react-hooks/purity`.)
- **`react/no-unknown-property`** is off in `oxlint.config.ts`. (Deduped per #14: disabled in oxlint to avoid duplicate of ESLint's `react/no-unknown-property` from `eslint-plugin-react`.)
- No `@next/next` rules appear in `oxlint.config.ts` because they have no oxlint equivalents (all marked keep-in-ESLint).
- `import/no-namespace` is off in `oxlint.config.ts` but our `import/no-anonymous-default-export` has no oxlint equivalent → keep-in-ESLint.

---

## Mapping Summary Counts

- **port**: 26 rules → can be enabled in oxlint with minimal changes
- **keep-in-ESLint**: 39 rules → remain in `eslint.config.mjs`, no oxlint equivalent or Next.js-specific gaps
- **replace**: 0 rules → no oxlint alternative identified requiring replacement

---

## Next Steps

1. Enable 26 ported rules in `oxlint.config.ts` by removing their `off` entries (or leave as-is if repo prefers incremental rollout).
2. Do NOT enable anti-slop rules (#13) or touch CI/pre-commit (#11/#12) per ticket boundaries.
3. Commit and push branch `ticket/10-audit`; do NOT merge into integration branch.
