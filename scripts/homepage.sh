#!/usr/bin/env bash
# scripts/homepage.sh
# Self-contained installer/updater for the audioscavenger/homepage fork.
# Run `install` once from Proxmox to create the LXC; cron `update` daily.
set -euo pipefail

REPO="audioscavenger/homepage"
APP_DIR="/opt/homepage"
CONFIG_DIR="$APP_DIR/config"
STATUS_FILE="$APP_DIR/.update-failure.json"
VERSION_FILE="$APP_DIR/.version"
NODE_VERSION="26"
SERVICE_NAME="homepage"
SYSTEMD_UNIT="/etc/systemd/system/${SERVICE_NAME}.service"
TARBALL="/tmp/homepage-bundle.tar.gz"
API="https://api.github.com/repos/${REPO}"

usage() {
  echo "Usage: $0 {install|update} [--tag vX.Y.Z]"
  echo "  install  Fresh install on an LXC (run once from Proxmox)."
  echo "  update   Download latest release bundle and apply it (cron-safe)."
  exit 1
}

cmd="${1:-}"
shift || true
TAG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag) TAG="$2"; shift 2 ;;
    *) shift ;;
  esac
done

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "missing: $1" >&2; exit 1; };
}

latest_tag() {
  curl -fsSL "${API}/releases/latest" | grep -m1 '"tag_name"' | cut -d'"' -f4
}

download_asset() {
  local tag="$1"
  local url
  url=$(curl -fsSL "${API}/releases/tags/${tag}" | grep -m1 'browser_download_url' | cut -d'"' -f4)
  curl -fsSL "$url" -o "$TARBALL"
  echo "$TARBALL"
}

install_node() {
  if command -v node >/dev/null 2>&1 && node -v | grep -q "^v${NODE_VERSION}\."; then
    echo "node ${NODE_VERSION} already present"
    return 0
  fi
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_VERSION}.x" | bash -
  DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs
}

apply_bundle() {
  local tag="$1"
  local tarball="$2"

  echo "Stopping service ${SERVICE_NAME}..."
  systemctl stop "${SERVICE_NAME}" 2>/dev/null || true

  # Rollback safety: keep previous bundle.
  if [[ -d "$APP_DIR" ]]; then
    rm -rf "${APP_DIR}.old"
    mv "$APP_DIR" "${APP_DIR}.old"
  fi

  mkdir -p "$APP_DIR"
  tar -xzf "$tarball" -C "$APP_DIR"

  # Preserve existing config and .env across updates.
  if [[ -d "${APP_DIR}.old/config" ]]; then
    rm -rf "$APP_DIR/config"
    cp -a "${APP_DIR}.old/config" "$APP_DIR/config"
  fi
  if [[ -f "${APP_DIR}.old/.env" ]]; then
    cp -a "${APP_DIR}.old/.env" "$APP_DIR/.env"
  fi

  echo "$tag" > "$VERSION_FILE"

  echo "Starting service ${SERVICE_NAME}..."
  systemctl start "${SERVICE_NAME}"

  if ! systemctl is-active --quiet "${SERVICE_NAME}"; then
    echo "service failed to start; rolling back" >&2
    rm -rf "$APP_DIR"
    mv "${APP_DIR}.old" "$APP_DIR"
    systemctl start "${SERVICE_NAME}"
    cat > "$STATUS_FILE" <<JSON
{"tag":"$tag","timestamp":"$(date -Iseconds)","error":"service failed to start"}
JSON
    exit 1
  fi

  rm -rf "${APP_DIR}.old"
  rm -f "$STATUS_FILE"
  echo "update applied: $tag"
}

cmd_install() {
  need_cmd curl
  need_cmd systemctl
  install_node

  local tag
  tag="${TAG:-$(latest_tag)}"
  echo "installing ${REPO} ${tag} into ${APP_DIR}"

  local tarball
  tarball=$(download_asset "$tag")
  apply_bundle "$tag" "$tarball"

  # Seed config from bundle skeleton on a fresh install.
  if [[ ! -d "$CONFIG_DIR" ]] && [[ -d "$APP_DIR/config" ]]; then
    cp -a "$APP_DIR/config" "$CONFIG_DIR"
  fi

  cat > "$SYSTEMD_UNIT" <<UNIT
[Unit]
Description=Homepage
After=network.target

[Service]
Type=simple
WorkingDirectory=${APP_DIR}
ExecStart=/usr/bin/node ${APP_DIR}/server.js
Environment=NODE_ENV=production
Environment=HOSTNAME=0.0.0.0
Environment=PORT=3000
Restart=always
User=root

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload
  systemctl enable "${SERVICE_NAME}"
  systemctl start "${SERVICE_NAME}"
  echo "install complete: ${tag}"
}

cmd_update() {
  need_cmd curl
  local tag
  tag="${TAG:-$(latest_tag)}"
  echo "checking update ${REPO} ${tag}"
  local tarball
  tarball=$(download_asset "$tag")
  apply_bundle "$tag" "$tarball"
}

case "$cmd" in
  install) cmd_install ;;
  update) cmd_update ;;
  *) usage ;;
esac
