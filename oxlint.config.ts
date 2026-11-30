import type { OxlintConfig } from "oxlint";

// Self-contained oxlint config: no external package imports, so the
// pre-commit hook (language: node, additional_dependencies: oxlint only)
// can load it in CI where repo node_modules are not installed.
//
// Rules enabled here are genuine anti-slop rules (unicorn/*, quality/*,
// import/*, typescript/*, oxc/*). eslint:recommended-style rules
// (eqeqeq, curly, no-unused-vars, etc.) are deliberately OFF: they are
// not enforced by the repo's eslint.config.mjs, and enabling them only
// in oxlint would create dual-linter drift.
// Repo is JS-only (no .ts/.tsx), so type-aware rules are disabled.
const config: OxlintConfig = {
  options: {
    typeAware: false,
  },
  ignorePatterns: [".next", "node_modules", "coverage", "config", "site", "dist", "build", "jsconfig.json"],
  rules: {
    // @nkzw/* and quality/* rules come from Cloudflare preset plugins that
    // are unavailable in this self-contained config, so they stay omitted.
    //
    // eslint:recommended rules left OFF to avoid dual-linter drift with
    // eslint.config.mjs, which does not enforce them:
    eqeqeq: "off",
    curly: "off",
    "no-unused-vars": "off",
    "no-useless-assignment": "off",
    "prefer-promise-reject-errors": "off",
    "object-shorthand": "off",
    "prefer-object-has-own": "off",
    "no-extra-boolean-cast": "off",
    "no-accumulating-spread": "off",
    // Console diagnostics are intentional in error boundary, auth failures, tests.
    "no-console": "off",
    // Intentional empty skeleton placeholder at src/skeleton/custom.js.
    "unicorn/no-empty-file": "off",
    "unicorn/no-new-array": "error",
    "unicorn/no-useless-fallback-in-spread": "error",
    "unicorn/catch-error-name": "error",
    "unicorn/numeric-separators-style": "error",
    // Test mocks declared inside vi.mock factories must stay local.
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
    // CommonJS require() is required by next.config.js, tailwind.config.js, .prettierrc.js.
    "typescript/no-require-imports": "off",
    // React Compiler gap; duplicate of ESLint's react-hooks/purity (keep-in-ESLint).
    "react/purity": "off",
    // Duplicate of ESLint's react/no-unknown-property (from eslint-plugin-react).
    "react/no-unknown-property": "off",
    // Duplicate of ESLint rules (keep-in-ESLint):
    "eslint/prefer-arrow-callback": "off",
    "eslint/no-dupe-keys": "off",
    "eslint/no-useless-escape": "off",
    "eslint/no-global-assign": "off",
    "eslint/prefer-const": "off",
    "eslint/no-prototype-builtins": "off",
    "eslint/no-case-declarations": "off",
    "eslint/no-promise-executor-return": "off",
    "eslint/no-var": "off",
    "eslint/preserve-caught-error": "off",
    "eslint/no-constant-binary-expression": "off",
    "eslint/no-empty": "off",
    "oxc/const-comparisons": "error",
  },
};

export default config;
