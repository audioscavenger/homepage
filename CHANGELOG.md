# Changelog

## [3.1.0] - 2026-12-01

### New

- Install the changelog package, adapted to the sweep
- The Release body is the changelog, generated from commits
- Rename to Homepage Reborn
- Default to 256 MiB, measured on a real container
- Alpine 3.24 container, 1 CPU / 512 MiB / 1 GiB, fork-owned update

### Fixes

- Show the fork's own banner
- A fresh install has no /opt/homepage yet
- Portable timestamp and native check that cannot pass silently
- Keep the skeleton out of the workflow
- Stop shipping a duplicated src/skeleton in the bundle

### Misc

- One Proxmox LXC story instead of three
- Document the 9Router widget
- Point every self-reference at the fork
- Cache the pnpm store for both builds
- Commit the MCP issue-tracker surface
- Publish the fork's image to ghcr.io, from released refs only
- Note that raw caches branch paths
- Name the update shim and the release line; drop systemd unit

## [3.0.2] - 2026-11-30

### Fixes

- Print which installer loaded
- Install the prebuilt bundle from the fork, on Node.js 26

### Misc

- Push dev in this fork, never main or origin
- Record the inlined installer decision and correct the engine notes
- Vendor community-scripts engine snapshot for reference

## [3.0.1] - 2026-11-30

### Misc

- Embed version metadata in release build

## [3.0.0] - 2026-11-30

First **Homepage Reborn** release. The application is upstream Homepage 3.0.0 unchanged; what the fork adds is a Proxmox LXC installer that deploys a prebuilt release bundle instead of building from source in the container.

### New

- Proxmox LXC installer that installs a published release bundle, with no toolchain and no source build on the container side.
- Debian and Alpine container creation through the community-scripts engine, with the fork supplying its own container-side install.
- An updater at `/usr/bin/update` that installs published releases and rolls back if the new bundle does not start.
- A 9Router service widget: provider, model, combo and active-request counts from a 9Router instance.

### Misc

- Fork deployment notes, glossary and tooling documentation under `wiki/` and `scripts/community-scripts/`.
