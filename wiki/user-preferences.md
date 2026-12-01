# User preferences

Stated preferences from 2026-11-29 onward that constrain future work.

## Renamed: Homepage Reborn

On 2026-11-30 the user renamed the fork to `audioscavenger/homepage-reborn` and the project to **Homepage Reborn**, and renamed the local folder to `homepage-reborn`. Reason: `audioscavenger/homepage` reads as upstream's repo, and `audioscavenger-homepage` reads as upstream's script slug.

This replaces the 2026-11-29 decision, which only rejected renaming to `homepage-lxc` on blast-radius grounds.

## No Docker on the LXC

On 2026-11-29 the user refused to install Docker on the LXC. Deployment there runs from a downloaded prebuilt bundle under OpenRC (systemd until 2026-11-30).

## Own the flow

On 2026-11-29 the user stated "I am taking charge moving forward" and chose plain upstream merges over a mirror branch. Future decisions should default to minimal process, not upstream-style ceremony.

## Node version

On 2026-11-29 the user required Node v26 everywhere: CI workflow and LXC installer.

## Simplicity

On 2026-11-29 the user chose a banner as an extra child of `div#information-widgets` rather than a new widget type. Prefer smallest change that works.

## Released code only

On 2026-11-30 the user required every installer and updater to run released code: the fork's update script comes from the release branch, and the payload always from a published release tag. A `dev` ref is only ever a temporary, explicit override for testing.
