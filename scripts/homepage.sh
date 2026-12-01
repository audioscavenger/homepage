#!/usr/bin/env bash
# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://gethomepage.dev/ | Github: https://github.com/audioscavenger/homepage
#
# Fork of the community-scripts CT script. Container creation is still the
# community-scripts engine (start/build_container). The in-container install is
# not: upstream runs install/homepage-install.sh, which builds
# gethomepage/homepage from source on Node.js 24. This fork installs its own
# prebuilt bundle on Node.js 26, so a fresh install and `update` produce the
# same tree.
#
# Why the install is inlined here: build_container executes
# install/<name>.sh from the SCRIPTS root, resolved through
# COMMUNITY_SCRIPTS_ROOT/COMMUNITY_SCRIPTS_URL. A script fetched with
# `curl | bash` cannot be traced back to its repo, so both are empty and the
# base defaults to community-scripts/ProxmoxVE. Providing the script through
# _pve_fetch_install_script keeps this a single self-contained file.

_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

APP="Homepage"
var_tags="${var_tags:-dashboard}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-4096}"
var_disk="${var_disk:-6}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

# ------------------------------------------------------------------------------
# _pve_fetch_install_script()
#
# Replaces the engine's version, which downloads install/<name>.sh. build_container
# calls this and hands the result to lxc-attach, so the text below runs inside the
# container with the engine's container-side functions available through
# $FUNCTIONS_FILE_PATH (lxc/install.func).
#
# The heredoc is quoted: every $ and $( ) in it belongs to the container, not to
# this host shell.
# ------------------------------------------------------------------------------
_pve_fetch_install_script() {
  _install_script="$(cat <<'INSTALL_SCRIPT'
#!/usr/bin/env bash
source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

REPO="audioscavenger/homepage"

msg_info "Installing Dependencies"
$STD apt install -y jq curl
msg_ok "Installed Dependencies"

# The prebuilt bundle is produced with Node.js 26 (.github/workflows/build-tarball.yml).
NODE_VERSION="26" setup_nodejs

TAG="$(get_latest_github_release "$REPO" false)"
[[ -n "$TAG" ]] || { msg_error "Could not determine the latest Homepage release"; exit 1; }

msg_info "Installing Homepage ${TAG#v} (prebuilt bundle)"
fetch_and_deploy_gh_release "homepage" "$REPO" "prebuild" "latest" "/opt/homepage" "homepage-linux-x64.tar.gz" || {
  msg_error "Could not deploy the Homepage bundle"
  exit 1
}
msg_ok "Installed Homepage ${TAG#v}"

# The standalone bundle carries no src/skeleton, and checkAndCopyConfig exits the
# process when it cannot copy one, so seed the config from the release tag.
msg_info "Seeding config"
mkdir -p /opt/homepage/config
for cfg in bookmarks.yaml docker.yaml kubernetes.yaml proxmox.yaml services.yaml settings.yaml widgets.yaml; do
  [[ -f "/opt/homepage/config/$cfg" ]] && continue
  curl -fsSL "https://raw.githubusercontent.com/${REPO}/${TAG}/src/skeleton/${cfg}" -o "/opt/homepage/config/$cfg" ||
    msg_warn "Could not seed config/${cfg}"
done
: >/opt/homepage/config/custom.css
: >/opt/homepage/config/custom.js
msg_ok "Seeded config"

msg_info "Creating .env"
cat >/opt/homepage/.env <<EOF
HOMEPAGE_ALLOWED_HOSTS=localhost:3000,${LOCAL_IP}:3000
## Optional Authentication
# HOMEPAGE_AUTH_ENABLED=true
# HOMEPAGE_AUTH_SECRET="$(openssl rand -base64 32)"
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
chmod 600 /opt/homepage/.env
msg_ok "Created .env"

# systemd runs the bundle's own server.js; there is no pnpm or next binary to call.
msg_info "Creating Service"
cat >/etc/systemd/system/homepage.service <<UNIT
[Unit]
Description=Homepage
After=network.target
StartLimitIntervalSec=0

[Service]
Type=simple
Restart=always
RestartSec=1
User=root
WorkingDirectory=/opt/homepage/
Environment=CI=true
ExecStart=/usr/bin/node /opt/homepage/server.js

[Install]
WantedBy=multi-user.target
UNIT
systemctl enable -q --now homepage
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
INSTALL_SCRIPT
)"
  return 0
}

function update_script() {
  header_info
  check_container_storage
  check_container_resources
  if [[ ! -d /opt/homepage ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  NODE_VERSION="26" setup_nodejs
  ensure_dependencies jq

  if check_for_gh_release "homepage" "audioscavenger/homepage"; then
    msg_info "Stopping service"
    systemctl stop homepage
    msg_ok "Stopped service"

    create_backup /opt/homepage/.env
    BACKUP_DIR=/opt/homepage-assets.backup create_backup /opt/homepage/public/images /opt/homepage/public/icons

    # Keep one previous bundle for rollback.
    if [[ -d /opt/homepage ]]; then
      if [[ -d /opt/homepage.old ]]; then rm -rf /opt/homepage.old; fi
      mv /opt/homepage /opt/homepage.old
    fi

    msg_info "Updating Homepage (Patience)"
    RELEASE=$(get_latest_github_release "audioscavenger/homepage")

    if ! fetch_and_deploy_gh_release "homepage" "audioscavenger/homepage" "prebuild" "latest" "/opt/homepage" "homepage-linux-x64.tar.gz"; then
      msg_error "Failed to deploy Homepage bundle"
      if [[ -d /opt/homepage ]]; then rm -rf /opt/homepage; fi
      if [[ -d /opt/homepage.old ]]; then
        mv /opt/homepage.old /opt/homepage
      fi
      cat > /opt/homepage/.update-failure.json <<JSON
{"tag":"${RELEASE}","timestamp":"$(date -Iseconds)","error":"bundle deploy failed"}
JSON
      exit 1
    fi

    # Preserve config and .env across the update.
    if [[ -d /opt/homepage.old/config ]]; then
      if [[ -d /opt/homepage/config ]]; then rm -rf /opt/homepage/config; fi
      cp -a /opt/homepage.old/config /opt/homepage/config
    fi
    restore_backup

    # Ensure .env carries the auth block on first upgrade.
    if [[ -f /opt/homepage/.env ]] && ! grep -q 'AUTH' /opt/homepage/.env; then
      msg_info "Updating .env"
      cp /opt/homepage/.env /opt/homepage/env.bak
      cat <<EOF >>/opt/homepage/.env
## Optional Authentication
# HOMEPAGE_AUTH_ENABLED=true
# HOMEPAGE_AUTH_SECRET="$(openssl rand -base64 32)"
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
      msg_ok "Updated .env"
      rm -f /opt/homepage/env.bak
      chmod 600 /opt/homepage/.env
    fi

    # systemd runs node server.js from the prebuilt bundle.
    if [[ -f /etc/systemd/system/homepage.service ]]; then
      sed -i 's|^ExecStart=.*|ExecStart=/usr/bin/node /opt/homepage/server.js|' /etc/systemd/system/homepage.service
      if ! grep -q '^Environment=CI=true' /etc/systemd/system/homepage.service; then
        sed -i '/^ExecStart=/i Environment=CI=true' /etc/systemd/system/homepage.service
      fi
      systemctl daemon-reload
    fi

    BACKUP_DIR=/opt/homepage-assets.backup restore_backup

    msg_info "Starting service"
    systemctl start homepage
    if ! systemctl is-active --quiet homepage; then
      msg_error "Homepage failed to start; rolling back"
      if [[ -d /opt/homepage ]]; then rm -rf /opt/homepage; fi
      if [[ -d /opt/homepage.old ]]; then
        mv /opt/homepage.old /opt/homepage
      fi
      systemctl start homepage
      cat > /opt/homepage/.update-failure.json <<JSON
{"tag":"${RELEASE}","timestamp":"$(date -Iseconds)","error":"service failed to start"}
JSON
      exit 1
    fi

    if [[ -d /opt/homepage.old ]]; then rm -rf /opt/homepage.old; fi
    rm -f /opt/homepage/.update-failure.json
    msg_ok "Updated successfully!"
  fi
  exit
}

header_info "$APP"
variables
color
catch_errors

# Printed so a run identifies which installer it loaded: raw.githubusercontent
# serves a cached copy for a few minutes after a push, and a stale one looks
# exactly like a broken override.
msg_info "Fork installer: prebuilt bundle, Node.js 26"

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:3000${CL}"
