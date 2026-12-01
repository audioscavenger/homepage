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

## Installer: single file, inlined container script

On 2026-11-30 the user rejected forking into the community-scripts layout (`ct/` + `install/` published at a resolvable base) and rejected submitting the fork upstream. Decision: one self-contained `scripts/homepage.sh` that still uses the community-scripts engine for container creation but supplies its own container-side install.

`build_container` (engine `pve/backend.func`) runs `install/<name>.sh` from the SCRIPTS root. That root is derived from the calling script's path, which a `curl | bash` entry point cannot provide, so it fell back to `community-scripts/ProxmoxVE` and installed upstream Node 24 plus a source build. The fork now defines `_pve_fetch_install_script()` itself and returns an inline script: Node 26, `fetch_and_deploy_gh_release ... prebuild`, config seeded from `src/skeleton` at the release tag, `ExecStart=/usr/bin/node /opt/homepage/server.js`.

The standalone bundle already carries `src/skeleton` (Next's file tracer picks it up from `config.js`), and `checkAndCopyConfig` seeds a missing config file from there. The installer copies that directory into `config/` with `cp -n` first, matching the source install's `cp src/skeleton/*`. v3.0.2 shipped a redundant `src/skeleton/skeleton/` from a build step that has since been reverted.

## Alpine only, and the fork owns `update`

On 2026-11-30 the user set the target at 1 CPU, 512 MiB RAM, 1 GiB disk on `alpine-3.24-default`, and rejected keeping Debian beside it. A prebuilt bundle needs no toolchain, so the Debian path (`setup_nodejs`, pnpm, a systemd unit) went away rather than gaining an Alpine branch. Node.js comes from `nodejs-current` in Alpine's community repository (26.13.1 in 3.24; `main` carries 24.22.3), and the service is an OpenRC init script.

The same decision settled the update path. The engine writes `/usr/bin/update` with the community-scripts base and rewrites it on every update (`migrate_update_entrypoint`), so `update` ran upstream's Debian script. The fork now owns it end to end: `/usr/bin/update` is an **Update shim** that fetches `scripts/homepage-update.sh` from the **Release line** (`HP_REF`, default `main`), and that script is the only implementation of "deploy a bundle" - a fresh install writes the shim and runs it, so install and update cannot drift. `update_script()` rewrites the shim before using it, because the engine may have replaced it earlier in the same run.

Two smaller decisions came with it. `SCRIPT_SLUG` is set to `audioscavenger-homepage`, because community-scripts' deleted/disabled/breaking-change lookups key off that slug and must not be able to block a fork that is not submitted upstream. And the release tarball is built in a `node:26-alpine` container, so the artifact carries musl native dependencies instead of glibc ones the container cannot load.

## Release process

On 2026-12-01 the user defined "push and release" as one operation, a **Release sweep**: sweep every commit since the last release, merge all of `dev` to `main`, tag `vX.Y.Z`, and publish a Release whose **body is the changelog of all those changes**. The procedure lives in `AGENTS.md`.

Release Drafter was removed the same day (workflow and `.github/release-drafter.yml`). It resolves versions from **merged pull requests**, and this fork never merges any - `AGENTS.md` forbids opening them - so its draft could only ever have an empty body. That is why a dangling `v3.1.1` draft sat in the releases list with nothing in it, and why v3.0.x and v3.1.0 shipped with empty bodies.

The changelog is generated, not written: `scripts/release-notes.sh <tag> [from]` prints every commit since the previous tag, grouped by conventional-commit type and excluding merges and version bumps. The tag's workflow runs it into `release-notes.md` and passes that as the release body, so the body cannot drift from the commits. v3.0.0 through v3.1.0 had their bodies backfilled with the same script.

## Sources

- 2026-11-29 conversation: grilling rounds Q1-Q20, spec synthesis.
- 2026-11-30 conversation: installer failure diagnosis; engine files read from `scripts/community-scripts/`; Alpine switch and update ownership (issue #16).
- 2026-11-29 research: `update.fork`, `.github/workflows/docker-publish.yml`, `Dockerfile`, `next.config.js`, upstream release history via `gh release list`.
