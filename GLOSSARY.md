# Homepage fork

Vocabulary for this fork's deployment work. Definitions were agreed on 2026-11-29 from repo evidence; see `wiki/fork-deployment.md`.

## Widgets

**Service widget**:
A widget under `src/widgets/<name>/` that renders one backend app's status and stats from its API.
_Avoid_: integration, app widget.

**Information widget**:
A widget defined in `widgets.yaml` that shows system or environment information at the top of the page.
_Avoid_: info provider, utility widget, top widget.

## Deployment

**Config directory**:
The mounted `config/` directory holding `services.yaml`, `widgets.yaml`, `settings.yaml`, and related files.
_Avoid_: config volume, data dir.

**Prebuilt bundle**:
CI-built app contents (standalone server, static files, public assets) downloaded as a Release tarball by the **Fork update script**.
_Avoid_: artifact, release image.

**Fork update script**:
The LXC-side script that downloads a **Prebuilt bundle**, preserves the **Config directory** and `.env`, swaps bundle directories, and restarts the app.
_Avoid_: deploy script, updater.

**Update shim**:
The small `/usr/bin/update` entrypoint that fetches the **Fork update script** from the **Release line** and runs it. It holds no logic of its own.
_Avoid_: wrapper, bootstrap.

**Release line**:
The branch the fork ships from: released code, never a work-in-progress branch. A container remembers the line it was installed from.
_Avoid_: channel, track.

**Changelog**:
The change list a **Release** carries as its body. It is built from the commits that **Release** contains, so the repository keeps no second copy.
_Avoid_: release notes, CHANGELOG.md.

**Tag**:
The `vX.Y.Z` name that identifies the one commit a **Release** is published from.
_Avoid_: version (when the tag itself is meant).

**Release**:
The published GitHub Release for a **Tag**, whose body is the **Changelog** of everything that changed since the previous **Release**.
_Avoid_: publish, deploy.

**Draft release**:
A GitHub release that is unpublished and untagged, so it is not a **Release** and carries nothing anyone can install.
_Avoid_: pending release, next release.

**Release sweep**:
The procedure that turns everything on `dev` into one **Release**: collect the changes since the last **Release**, merge `dev` into the **Release line**, bump the version, create the **Tag**, and publish the **Release** with that **Changelog** as its body.
_Avoid_: push and release, cut a release (when only tagging is meant).

**OpenRC init script**:
The `/etc/init.d/homepage` entry that starts the app under OpenRC. Distinct from a **Service widget** configured in `services.yaml`.
_Avoid_: service (when referring to the host process), systemd unit.

## Sources

- 2026-11-29 repo inspection: `README.md`, `AGENTS.md`, `docs/`, `update.fork`, `Dockerfile`, `next.config.js`.
