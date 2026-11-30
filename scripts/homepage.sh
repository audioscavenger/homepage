#!/usr/bin/env bash
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://gethomepage.dev/ | Github: https://github.com/audioscavenger/homepage

APP="Homepage"
var_tags="${var_tags:-dashboard}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-4096}"
var_disk="${var_disk:-6}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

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

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:3000${CL}"
