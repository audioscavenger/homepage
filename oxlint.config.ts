import type { OxlintConfig } from "oxlint";

// Self-contained oxlint config: no external package imports, so the
// pre-commit hook (language: node, additional_dependencies: oxlint only)
// can load it in CI where repo node_modules are not installed yet.
//
// Baseline: Cloudflare anti-slop rules that fail on the existing codebase
// are left off with a reason. Enable them one at a time (ticket #13).
// Repo is JS-only (no .ts/.tsx), so type-aware rules add strictness noise
// and are disabled per spec.
const config: OxlintConfig = {
  options: {
    typeAware: false,
  },
  ignorePatterns: [".next", "node_modules", "coverage", "config", "site", "dist", "build", "jsconfig.json"],
  rules: {
    // Cloudflare rules that fail on existing codebase - temporarily disabled
    // for baseline (ticket #13 will re-enable one at a time).
    //
    // Note: @nkzw/* and quality/* rule names come from the
    // @cloudflare/oxlint-config preset plugins and are not oxlint built-ins,
    // so they are omitted here while disabled. Re-add when re-enabling via
    // the preset import in ticket #13.
    eqeqeq: "error",
    curly: "error",
    "no-unused-vars": "error",
    "no-useless-assignment": "error",
    "prefer-promise-reject-errors": "error",
    "object-shorthand": "error",
    "prefer-object-has-own": "error",
    "no-extra-boolean-cast": "error",
    // Console diagnostics are intentional in the error boundary, auth failures and tests.
    "no-console": "off",
    "no-accumulating-spread": "error",
    // Intentional empty skeleton placeholder at src/skeleton/custom.js.
    "unicorn/no-empty-file": "off",
    "unicorn/no-new-array": "error",
    "unicorn/no-useless-fallback-in-spread": "error",
    "unicorn/catch-error-name": "error",
    "unicorn/numeric-separators-style": "error",
    // Test mocks declared inside vi.mock factories and other scoped helpers must stay local.
    "unicorn/consistent-function-scoping": "off",
    "unicorn/prefer-optional-catch-binding": "error",
    "unicorn/prefer-number-properties": "error",
    "unicorn/prefer-dom-node-append": "error",
    "unicorn/prefer-string-replace-all": "error",
    "unicorn/prefer-node-protocol": "error",
    "unicorn/prefer-set-has": "error",
    "unicorn/prefer-array-flat-map": "error",
    "unicorn/no-useless-spread": "error",
    "unicorn/prefer-native-coercion-functions": "error",
    "unicorn/prefer-string-slice": "error",
    "unicorn/prefer-string-raw": "error",
    "unicorn/prefer-at": "error",
    "unicorn/no-typeof-undefined": "error",
    "unicorn/no-array-fill-with-reference-type": "error",
    "unicorn/prefer-single-call": "error",
    "unicorn/text-encoding-identifier-case": "error",
    "unicorn/no-unnecessary-slice-end": "error",
    "unicorn/prefer-array-some": "error",
    "unicorn/no-useless-promise-resolve-reject": "error",
    "import/no-namespace": "error",
    // CommonJS require() is required by next.config.js, tailwind.config.js and .prettierrc.js.
    "typescript/no-require-imports": "off",
    "react/purity": "error",
    "react/no-unknown-property": "error",
    "eslint/prefer-arrow-callback": "error",
    "eslint/no-dupe-keys": "error",
    "eslint/no-useless-escape": "error",
    "eslint/no-global-assign": "error",
    "eslint/prefer-const": "error",
    "eslint/no-prototype-builtins": "error",
    "eslint/no-case-declarations": "error",
    "eslint/no-promise-executor-return": "error",
    "eslint/no-var": "error",
    "eslint/preserve-caught-error": "error",
    "eslint/no-constant-binary-expression": "error",
    "eslint/no-empty": "error",
    "oxc/const-comparisons": "error",
  },
};

export default config;
