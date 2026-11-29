# Tooling and triage setup

Facts recorded 2026-11-29 during setup of the engineering skills. Historical; verify against code before acting.

## Labels

On 2026-11-29 the following labels were confirmed present on `audioscavenger/homepage` (GitHub): `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`, `spec`, `implement`, `done`, wayfinder labels (`wayfinder:map`, `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`), plus repo defaults (`bug`, `enhancement`, etc.).

Source: `docs/agents/triage-labels.md`, `docs/agents/issue-tracker.md`; commits `1fb2ff58` (main) and `9657b498` (dev).

## Triage skill

On 2026-11-29 the `triage` skill was found on disk at the engineering skills directory and verified loadable by the Skill tool. It is manual-invocation only (`disable-model-invocation: true`), so it does not appear in automatic skill lists. No install was needed.

## Friction

On 2026-11-29 `pnpm lint` failed on `src/widgets/9router/component.jsx` with an auto-fixable `import/order` error introduced by the lxc-maintenance merge. Fixed on both branches: `dd7924d3` (main), `918c722c` (dev), `9657b498` cherry-pick carried docs. See [Fork deployment decisions](./fork-deployment.md) for the merge context.

On 2026-11-29 `gh issue create --label ready-for-agent` failed because the label did not exist yet; labels were created after issue creation and applied with `gh issue edit`. Source: ticket publish sequence for issues #2-#6.

## Sources

- 2026-11-29 commits: `dd7924d3`, `1fb2ff58`, `9657b498`, `918c722c` on `audioscavenger/homepage`.
- 2026-11-29 GitHub Issues #2-#6 (closed).
