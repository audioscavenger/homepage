# Guidance for AI agents

Read [CONTRIBUTING.md](CONTRIBUTING.md) before working on this repository, especially [Use of AI Tools](CONTRIBUTING.md#use-of-ai-tools). These rules apply to all agent-assisted work.

## Working in this fork

This checkout is `audioscavenger/homepage-reborn`, a deployment fork, not the upstream project. The upstream rules below still apply to anything intended for upstream; the fork's own tooling under `scripts/` and `wiki/` is ours.

- **Push `dev` yourself.** After committing to `dev`, run `git push fork dev` without asking. The fork's `dev` is what installers and raw URLs read, so an unpushed commit looks like broken code to whoever runs it.
- Do not push `main`. It is published at release time only, and `scripts/homepage.sh` stays off it until the installer works end to end.
- `origin` is `gethomepage/homepage` (read-only for us); `fork` is ours. Never push to `origin`.

### Releasing is one operation

"Release" here means a **Release sweep** (`GLOSSARY.md`), not `git push` and not a tag on its own. Whole procedure, every time:

1. `bash scripts/release-notes.sh <tag>` prints the changelog: every commit since the previous tag, grouped by type. Read it; it is what the Release will say.
2. Merge `dev` into `main` (`git merge --no-ff dev`).
3. Bump `package.json` to the tag's version and commit it on `main` as just the number, e.g. `3.1.0`.
4. `git tag vX.Y.Z`, then push `main` and the tag.
5. The tag's workflow builds the tarball and publishes the Release with that changelog as its body. Check it published, and that the body is not empty.

A Release with an empty body is a defect, not a shortcut. Nothing publishes a Release that only carries a tag.

## Contribution boundaries

- Do not open or submit pull requests, including "on behalf of" a human. Prepare local changes for a human to review, verify, and submit personally.
- The project does not accept PRs that are entirely or mostly AI-derived. Human submission and disclosure do not override this rule.
- AI-generated content must be clearly disclosed. When handing work back to a human, identify what was generated or changed with AI assistance so they can disclose it accurately.

## Ideas matter more than code

Homepage is simple by design. It is modular, and most changes — a new service widget, for example — are small and self-contained. There are already well over a hundred widgets that all follow the same shape, so producing another is easy, and an LLM makes it easier still.

That is exactly the problem. When writing the code is cheap, the scarce and valuable thing is a well-described idea that someone actually wants:

- The bottleneck is not implementation. It is whether a feature is wanted, fits the project, and can be maintained. A generated PR shifts all of that cost onto maintainers.
- New features and enhancements should almost always target an existing feature request with real community interest and discussion. Do not generate a widget or feature nobody has asked for.
- Help contributors describe the problem, their use case, the behavior they want, and who would benefit. An implementation is not required for a valuable contribution — and a flawed one can bury a good idea under arguments about the generated code before anyone discusses whether the idea is useful.
- Encourage first-time contributors to open a discussion before preparing a PR, especially for anything large or involving AI-generated code.

## Issue and security reports

- Before opening a support discussion or suggesting a new feature, search existing issues and discussions, including closed discussions. If the topic has already been covered, link the relevant thread and add any new observations there when possible.
- Issue reports must describe observed behavior only: what happened, how to reproduce it, and the relevant logs. Do not add speculative root causes, code analysis, or proposed fixes to agent-generated reports.
- AI-assisted security reports must meet the requirements in [SECURITY.md](SECURITY.md#ai-assisted-reports). A human must reproduce a real Homepage code path, with realistic prerequisites and impact, before submission. Scanner output, affected dependency versions, or concerns without a demonstrated, reachable exploit do not meet this threshold. Disclose AI assistance and use the private reporting channel in [SECURITY.md](SECURITY.md#reporting-a-vulnerability).

## Working on changes

- Read the relevant code, tests, and documentation before editing. Follow the existing patterns — for widgets, mirror a comparable widget in `src/widgets/` rather than inventing a new shape.
- Keep changes focused on the requested work. Avoid unrelated refactoring, formatting, or dependency changes.
- Add or update tests for behavior changes. Do not weaken tests or checks to make a change pass.
- Update the docs in `docs/` when behavior or setup changes.
- Keep credentials and private config out of commits, fixtures, logs, and examples.

## Repository and validation

- `src/widgets/`: service widgets (one directory each).
- `src/components/`: shared React components.
- `src/pages/`: Next.js pages and API routes.
- `src/utils/`: shared logic (config loading, proxies, helpers).
- `docs/`: documentation published to [gethomepage.dev](https://gethomepage.dev).
- `config/`: example and schema config.

This is a Next.js app managed with `pnpm`. Common checks:

- `pnpm lint` — ESLint.
- `pnpm test` — Vitest.
- Pre-commit hooks handle formatting: run `pre-commit run --files <changed-files>` from the repository root.

See the [development documentation](https://gethomepage.dev/widgets/authoring/getting-started/) for setup and the [service widget guidelines](https://gethomepage.dev/widgets/authoring/getting-started/#service-widget-guidelines).

When handing work back, summarize the changes, the checks you actually ran and their results, and any remaining uncertainty. Clearly state when a check could not be run; do not claim verification that did not happen. The human contributor must understand and independently verify the contribution before submitting it.

## Agent skills

### Issue tracker

Issues live in GitHub Issues (audioscavenger/homepage-reborn) via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

State roles: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`; category roles: `bug`, `enhancement`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` + `docs/adr/` at repo root. See `docs/agents/domain.md`.

## Engineering Principles, Coder Pool & Stack Craft Routing

Before planning, writing, or reviewing code in this repository, read the applicable skills in `.agents/skills/`:

### Phase 1: Planning & Architecture (`to-spec`, `to-tickets`, `chief-of-staff`)

- `.agents/skills/principle-subtract-before-you-add/SKILL.md` — delete or simplify existing layers before adding anything new.
- `.agents/skills/principle-outcome-oriented-execution/SKILL.md` & `.agents/skills/principle-model-the-domain/SKILL.md` — define domain types, interfaces, and invariants first.
- `.agents/skills/principle-type-system-discipline/SKILL.md` & `.agents/skills/principle-boundary-discipline/SKILL.md` — parse external data at boundaries and make illegal states unrepresentable.
- `.agents/skills/principle-foundational-thinking/SKILL.md` — design around core data structures and change seams.

### Phase 2: Implementation (`implement-spec`, `chief-of-staff` & Coder Pool `coder-heavy-1..3`, `coder-standard-1..2`)

- **Coder Pool Rotation:** Always dispatch implementation tickets across the 5 general-purpose coder subagents (`coder-heavy-1`, `coder-heavy-2`, `coder-heavy-3`, `coder-standard-1`, `coder-standard-2`) using strict round-robin slot assignment.
- **Heavy or standard:** `coder-heavy-*` hold Models with a million tokens of context; `coder-standard-*` hold 200k and up. Use a heavy coder when the ticket reads or writes enough to strain a 200k window: several large files, a repo-wide sweep, a long session that accumulates context. Use a standard coder for everything else; the work is the same, the context is smaller, and the Models behind it are cheaper and quicker. When in doubt, start standard and move the ticket to a heavy coder if it runs out of room.
- **Why the rotation matters:** each bin is a different set of Models over four or five providers, so a parallel batch that gives every ticket a different bin spreads the requests instead of queueing them behind one provider's rate limit. Two tickets in the same batch never share a bin, and a batch never reuses a bin it already used for a running ticket.
- **Load, not technology:** never pick a coder by the language or stack of the ticket; the stack is the craft skill's job. Pick by context need and by which bin is free.

- `.agents/skills/principle-minimize-reader-load/SKILL.md` & `.agents/skills/principle-fix-root-causes/SKILL.md` — keep functions shallow, state local, and fix root causes instead of adding silent guards.
- For stateful scripts, retries, or shared state: `.agents/skills/principle-make-operations-idempotent/SKILL.md` & `.agents/skills/principle-separate-before-serializing-shared-state/SKILL.md`.
- Load the matching stack craft skill for the ticket's target stack tag:
  - `.agents/skills/node-commonjs-craft/SKILL.md` (`[node]`)
  - `.agents/skills/shell-craft/SKILL.md` (`[shell]`)
  - `.agents/skills/react-craft/SKILL.md` (`[react]`)
  - `.agents/skills/ecs-craft/SKILL.md` (`[ecs]`)

### Phase 3: Review & Final Audit

- `.agents/skills/no-comments/SKILL.md` — strip redundant/narrating comments and enforce stack craft Hard Bans (no hardcoded literals, no scattered `process.env`, no chained test assertions).
