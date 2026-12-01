#!/usr/bin/env bash
# Copyright (c) 2026 audioscavenger
# License: MIT
# Source: https://gethomepage.dev/ | Github: https://github.com/audioscavenger/homepage-reborn
#
# Homepage fork update script: the only implementation of "deploy a prebuilt
# bundle". A fresh install and a later `update` both run this file - the
# installer fetches it through the Update shim, so there is no second copy to
# drift.
#
# It installs released artifacts only: the tag comes from the GitHub releases
# API and the bundle is that release's asset. Nothing here reads a branch.
#
# Runs inside the container, as root, under OpenRC.
#
# Usage: homepage-update.sh [--check]

set -euo pipefail

HP_REPO="${HP_REPO:-audioscavenger/homepage-reborn}"
HP_NODE_MAJOR="${HP_NODE_MAJOR:-26}"
HP_ASSET="${HP_ASSET:-homepage-linux-x64.tar.gz}"

APP_DIR=/opt/homepage
OLD_DIR=/opt/homepage.old
TAG_FILE=/root/.homepage
SERVICE=homepage
FAILURE_FILE="$APP_DIR/.update-failure.json"

msg() { printf '  \033[33m>\033[0m %s\n' "$*"; }
ok() { printf '  \033[1;92m+\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*" >&2; }
err() { printf '  \033[01;31mx\033[0m %s\n' "$*" >&2; }

CHECK_ONLY=0
for arg in "$@"; do
  case "$arg" in
  --check) CHECK_ONLY=1 ;;
  -h | --help)
    printf 'Usage: %s [--check]\n\n  --check   report installed and latest tag, change nothing\n' "${0##*/}"
    exit 0
    ;;
  *)
    err "unknown argument: $arg"
    exit 2
    ;;
  esac
done

# ------------------------------------------------------------------------------
# Preconditions
# ------------------------------------------------------------------------------
[[ -f /etc/alpine-release ]] || {
  err "This fork targets Alpine only; this container is not Alpine."
  err "Recreate the container with the fork installer instead of updating it."
  exit 1
}

command -v node >/dev/null 2>&1 || {
  err "node is missing; the container was not installed by this fork's installer."
  exit 1
}

node_major="$(node -v | sed 's/^v//; s/\..*//')"
[[ "$node_major" == "$HP_NODE_MAJOR" ]] || {
  err "node $node_major is installed; the bundle is built for Node.js $HP_NODE_MAJOR."
  err "Install nodejs-current matching that major, then run this again."
  exit 1
}

command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 && command -v tar >/dev/null 2>&1 || {
  err "curl, jq and tar are required; install them with: apk add curl jq tar"
  exit 1
}

# No installation yet is the normal case on a fresh install: this script is what
# creates /opt/homepage, so it must not require it to exist.

# ------------------------------------------------------------------------------
# Which tag is installed, and which is latest
# ------------------------------------------------------------------------------
installed="$(cat "$TAG_FILE" 2>/dev/null || true)"
latest="$(curl -fsSL --connect-timeout 10 --retry 3 --retry-connrefused \
  "https://api.github.com/repos/${HP_REPO}/releases/latest" 2>/dev/null |
  jq -r '.tag_name // empty' 2>/dev/null || true)"

[[ -n "$latest" ]] || {
  err "Could not read the latest release of ${HP_REPO}."
  err "The GitHub API was unreachable or rate-limited; try again later."
  exit 1
}
latest="${latest#v}"

if ((CHECK_ONLY)); then
  printf '  installed: %s\n' "${installed:-none}"
  printf '  latest:    %s\n' "$latest"
  [[ "$installed" == "$latest" ]] && exit 0
  exit 0
fi

if [[ "$installed" == "$latest" ]]; then
  ok "Homepage ${latest} is up to date"
  exit 0
fi

if [[ -z "$installed" ]]; then
  msg "Installing Homepage ${latest}"
else
  msg "Updating Homepage ${installed} -> ${latest}"
fi

# ------------------------------------------------------------------------------
# Download and unpack beside the current bundle, so a failed download leaves the
# running installation untouched.
# ------------------------------------------------------------------------------
work="$(mktemp -d)" || {
  err "Could not create a temporary directory"
  exit 1
}
cleanup() { rm -rf "$work" "${APP_DIR}.new"; }
trap cleanup EXIT

url="https://github.com/${HP_REPO}/releases/download/v${latest}/${HP_ASSET}"
msg "Downloading ${HP_ASSET}"
curl -fsSL --connect-timeout 10 --retry 3 --retry-connrefused -o "$work/$HP_ASSET" "$url" || {
  err "Could not download ${url}"
  exit 1
}

msg "Unpacking"
rm -rf "${APP_DIR}.new"
mkdir -p "${APP_DIR}.new"
tar -xzf "$work/$HP_ASSET" -C "${APP_DIR}.new" || {
  err "Could not unpack ${HP_ASSET}"
  exit 1
}

[[ -f "${APP_DIR}.new/server.js" ]] || {
  err "The bundle has no server.js; refusing to install it"
  exit 1
}

# ------------------------------------------------------------------------------
# Swap, keeping the previous bundle for rollback
# ------------------------------------------------------------------------------
msg "Stopping service"
rc-service "$SERVICE" stop >/dev/null 2>&1 || true

# Nothing to move aside on a fresh install, which is why the swap is conditional.
rm -rf "$OLD_DIR"
if [[ -d "$APP_DIR" ]]; then
  mv "$APP_DIR" "$OLD_DIR"
fi
mv "${APP_DIR}.new" "$APP_DIR"

# Config and .env belong to the operator, not to the release.
if [[ -d "$OLD_DIR/config" ]]; then
  rm -rf "$APP_DIR/config"
  cp -a "$OLD_DIR/config" "$APP_DIR/config"
fi
if [[ -f "$OLD_DIR/.env" ]]; then
  cp -a "$OLD_DIR/.env" "$APP_DIR/.env"
fi

# Seed only what is missing. The bundle carries src/skeleton (Next's file tracer
# includes it), so this needs no network and never overwrites an edited file.
mkdir -p "$APP_DIR/config"
cp -n "$APP_DIR/src/skeleton/"* "$APP_DIR/config/" 2>/dev/null || true

# .env belongs to the operator too: written once, then preserved by the copy above.
if [[ ! -f "$APP_DIR/.env" ]]; then
  msg "Creating .env"
  _ip="$(ip -4 addr show eth0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -1)"
  [[ -n "$_ip" ]] || _ip="$(hostname -I 2>/dev/null | awk '{print $1}')"
  cat >"$APP_DIR/.env" <<EOF
HOMEPAGE_ALLOWED_HOSTS=localhost:3000,${_ip}:3000
## Optional Authentication
# HOMEPAGE_AUTH_ENABLED=true
# HOMEPAGE_AUTH_SECRET=<generate with: openssl rand -base64 32>
# HOMEPAGE_EXTERNAL_URL=<your-external-url>
## Uncomment below and use strong, unique password for password login
# HOMEPAGE_AUTH_PASSWORD=
## Uncomment and fill in below for OIDC login
# HOMEPAGE_OIDC_ISSUER=
# HOMEPAGE_OIDC_CLIENT_ID=
# HOMEPAGE_OIDC_CLIENT_SECRET=
# HOMEPAGE_OIDC_SCOPE=openid email profile
# HOMEPAGE_OIDC_NAME=
EOF
  chmod 600 "$APP_DIR/.env"
fi

# ------------------------------------------------------------------------------
# Start, and roll back if it does not stay up
# ------------------------------------------------------------------------------
msg "Starting service"
rc-service "$SERVICE" start >/dev/null 2>&1 || true

started=0
for _ in $(seq 1 30); do
  if rc-service "$SERVICE" status >/dev/null 2>&1; then
    started=1
    break
  fi
  sleep 0.5
done

if ((started == 0)); then
  err "Homepage ${latest} did not start"
  if [[ -d "$OLD_DIR" ]]; then
    rm -rf "$APP_DIR"
    mv "$OLD_DIR" "$APP_DIR"
    rc-service "$SERVICE" start >/dev/null 2>&1 || true
    err "Rolled back to ${installed}"
  else
    err "This was a fresh install; there is no previous bundle to roll back to"
  fi
  mkdir -p "$APP_DIR"
  cat >"$FAILURE_FILE" <<JSON
{"tag":"v${latest}","timestamp":"$(date -u +%Y-%m-%dT%H:%M:%S%z)","error":"service failed to start"}
JSON
  err "See /var/log/homepage.log. /api/update-status reports this failure."
  exit 1
fi

printf '%s' "$latest" >"$TAG_FILE"
rm -rf "$OLD_DIR"
rm -f "$FAILURE_FILE"
ok "Updated to Homepage ${latest}"
