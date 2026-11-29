# Fork deployment decisions

Decisions taken 2026-11-29 during planning of `audioscavenger/homepage` deployment. This page is historical; verify against current code before acting.

## Repository identity

On 2026-11-29 the user decided **not** to rename the fork. The URL `audioscavenger/homepage` stays. Reason: avoid blast radius from repo rename (remotes, workflow gates, docs links, script URL).

## Branch flow

On 2026-11-29 the user decided to copy upstream's flow: work lands on `dev`; a manual merge to `main` happens at release time; a version bump commit follows; a `vX.Y.Z` tag is created; a GitHub Release is published. Source: upstream git history inspected 2026-11-29 (`f92a67b9` merge, `08a0c1df` v2.8.0 tag).

On 2026-11-29 the user chose plain merge commits from upstream into `dev` (no mirror branch) and deletion of `lxc-maintenance` after merging into `dev`.

## Build location

On 2026-11-29 the user ruled out Docker on the LXC and local builds (Windows host, ~8GB RAM constraint). GitHub Actions builds a standalone bundle on manual `vX.Y.Z` tag push; the LXC downloads a Release tarball. Node v26 chosen for both CI and LXC.

## Release ownership

On 2026-11-29 the user decided the changelog script owns tags and version bumps; the build workflow owns Release creation and tarball attachment. Changelog tooling modification is out of scope for the current spec.

## Deployment payload

On 2026-11-29 the user decided config and `.env` are preserved on update; public assets ship in the bundle. One previous bundle kept for rollback. Failure status file written by updater; banner shown under `div#information-widgets` only when file exists; success deletes it. No new widget type.

## Sources

- 2026-11-29 conversation: grilling rounds Q1-Q20, spec synthesis.
- 2026-11-29 research: `update.fork`, `.github/workflows/docker-publish.yml`, `Dockerfile`, `next.config.js`, upstream release history via `gh release list`.
