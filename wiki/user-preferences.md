# User preferences

Stated preferences from 2026-11-29 that constrain future work.

## No rename

On 2026-11-29 the user rejected renaming `audioscavenger/homepage` to `homepage-lxc`. Reason given: blast radius of IFs. Use existing URL in scripts and docs.

## No Docker

On 2026-11-29 the user refused to install Docker on the LXC. Deployment must run as a systemd unit from a downloaded prebuilt bundle.

## Own the flow

On 2026-11-29 the user stated "I am taking charge moving forward" and chose plain upstream merges over a mirror branch. Future decisions should default to minimal process, not upstream-style ceremony.

## Node version

On 2026-11-29 the user required Node v26 everywhere: CI workflow and LXC installer (`NODE_VERSION="26"`).

## Simplicity

On 2026-11-29 the user chose a banner as an extra child of `div#information-widgets` rather than a new widget type. Prefer smallest change that works.
