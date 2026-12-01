#!/usr/bin/env bash
# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://gethomepage.dev/ | Github: https://github.com/audioscavenger/homepage-reborn
#
# Fork of the community-scripts CT script. Container creation is still the
# community-scripts engine (start/build_container). Everything else is not.
#
# Why Alpine, and why the install is inlined here:
#   build_container runs install/<name>.sh from the SCRIPTS root, which is
#   derived from the calling script's path. A script fetched with `curl | bash`
#   cannot be traced back to its repo, so that root is empty and the base falls
#   back to community-scripts/ProxmoxVE - upstream's Debian-oriented script,
#   which builds gethomepage/homepage from source on Node.js 24. Supplying the
#   script through _pve_fetch_install_script keeps this a single self-contained
#   file, and it is Alpine-only because a prebuilt bundle needs no toolchain.
#
# Why the update path is not the engine's:
#   The engine writes /usr/bin/update pointing at community-scripts and
#   regenerates it on every update (migrate_update_entrypoint), so `update`
#   would run upstream's script. This file owns it instead: /usr/bin/update is
#   an Update shim that fetches scripts/homepage-update.sh from the fork, and
#   that script is the only implementation of "deploy a bundle" - a fresh
#   install runs it too.

_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")

# ------------------------------------------------------------------------------
# Fork identity
# ------------------------------------------------------------------------------
HP_REPO="${HP_REPO:-audioscavenger/homepage-reborn}"
# The Release line: the branch the fork ships from. `dev` is a work-in-progress
# branch; override only to test an unreleased change, and remember that the shim
# bakes whatever this resolves to.
HP_REF="${HP_REF:-main}"
# The major the release bundle is built with (.github/workflows/build-tarball.yml).
HP_NODE_MAJOR="${HP_NODE_MAJOR:-26}"

# Community-scripts looks this slug up in its database to decide whether a script
# is deleted, disabled or has a breaking change, and refuses to run when it is.
# The fork is not in that database: an empty record must not be able to block a
# repository that is not submitted upstream. Setting this also keeps fork
# installs from reporting themselves as upstream's `homepage`, and names the
# script page if this is ever submitted.
SCRIPT_SLUG="${SCRIPT_SLUG:-homepage-reborn}"

APP="Homepage Reborn"
var_tags="${var_tags:-dashboard}"
var_cpu="${var_cpu:-1}"
# Measured on a real container: 256 MiB runs the bundle with room to spare, and
# an install with 1 GiB disk is comfortable. The engine's floor is 128 MiB.
var_ram="${var_ram:-256}"
var_disk="${var_disk:-1}"
var_os="${var_os:-alpine}"
var_version="${var_version:-3.24}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

# ------------------------------------------------------------------------------
# _hp_shim_text()
#
# Prints /usr/bin/update: the Update shim, which fetches the Fork update script
# from the Release line and runs it. No deploy logic lives here, so a fix to the
# updater reaches this container on its next run.
#
# The same text is written by the inline install script, which runs in the
# container and cannot call this function. Both are built from one template, so
# they cannot drift: __HP_REPO__ and __HP_REF__ are the only substitutions.
# ------------------------------------------------------------------------------
_hp_shim_template() {
  cat <<'SHIM'
#!/usr/bin/env bash
# Homepage fork update shim (generated - do not edit by hand).
# Fetches the Fork update script from the Release line and runs it.
#
# raw.githubusercontent caches a branch path for a few minutes and ignores query
# strings, so a fresh commit can lag behind. Harmless for `main`; to test an
# unreleased change deterministically, pass the commit SHA as HP_REF.
set -uo pipefail
repo="${HP_REPO:-__HP_REPO__}"
ref="${HP_REF:-__HP_REF__}"
url="https://raw.githubusercontent.com/${repo}/${ref}/scripts/homepage-update.sh"
script="$(curl -fsSL --connect-timeout 10 --retry 3 --retry-connrefused "$url" 2>/dev/null)" || {
  echo "  x  Could not fetch $url" >&2
  echo "  !  This container follows '${ref}'. If that branch no longer carries" >&2
  echo "     the script, move it to the Release line from the Proxmox host:" >&2
  echo "     bash -c \"$(curl -fsSL https://raw.githubusercontent.com/${repo}/main/scripts/homepage.sh)\"" >&2
  exit 1
}
exec bash -c "$script" homepage-update "$@"
SHIM
}

_hp_shim_text() {
  local body
  body="$(_hp_shim_template)"
  body="${body//__HP_REPO__/$HP_REPO}"
  printf '%s\n' "${body//__HP_REF__/$HP_REF}"
}

_hp_write_shim() {
  _hp_shim_text >/usr/bin/update
  chmod +x /usr/bin/update
}

# ------------------------------------------------------------------------------
# _pve_fetch_install_script()
#
# Replaces the engine's version, which downloads install/<name>.sh. build_container
# calls this and hands the result to lxc-attach, so the text below runs inside the
# container with the engine's container-side functions in $FUNCTIONS_FILE_PATH.
#
# The heredoc is quoted, so the script reaches the container exactly as written;
# the three fork values are substituted afterwards, from the constants above.
# ------------------------------------------------------------------------------
_pve_fetch_install_script() {
  local body
  body="$(cat <<'INSTALL_SCRIPT'
#!/usr/bin/env bash
source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

[[ -f /etc/alpine-release ]] || {
  msg_error "This fork targets Alpine only; the container is not Alpine."
  exit 1
}

# The engine already installs bash, curl, openssh and jq for Alpine, and enables
# the community repository. They are named again so the install does not depend
# on that staying true; apk add is idempotent. nodejs-current carries Node.js 26
# (main has 24). iproute2 gives a real ip and ss, lsof is for debugging, tzdata
# lets the timezone be set below.
msg_info "Installing Dependencies"
$STD apk add --no-cache bash curl openssh jq nodejs-current iproute2 lsof tzdata
msg_ok "Installed Dependencies"

node_major="$(node -v | sed 's/^v//; s/\..*//')"
if [[ "$node_major" != "__HP_NODE_MAJOR__" ]]; then
  msg_error "nodejs-current is Node.js $node_major; the bundle is built for __HP_NODE_MAJOR__."
  exit 1
fi

if [[ -n "${tz:-}" && -e "/usr/share/zoneinfo/$tz" ]]; then
  ln -sf "/usr/share/zoneinfo/$tz" /etc/localtime
  echo "$tz" >/etc/timezone
fi

msg_info "Creating service"
cat >/etc/init.d/homepage <<'UNIT'
#!/sbin/openrc-run
name="homepage"
description="Homepage dashboard"
command="/usr/bin/node"
command_args="/opt/homepage/server.js"
command_user="root:root"
directory="/opt/homepage"
command_background="yes"
pidfile="/run/homepage.pid"
output_log="/var/log/homepage.log"
error_log="/var/log/homepage.log"
depend() {
  need net
  after firewall
}
UNIT
chmod +x /etc/init.d/homepage
rc-update add homepage default >/dev/null 2>&1
msg_ok "Created service"

msg_info "Creating update shim"
write_update_shim() {
  cat >/usr/bin/update <<'SHIM'
#!/usr/bin/env bash
# Homepage fork update shim (generated - do not edit by hand).
# Fetches the Fork update script from the Release line and runs it.
#
# raw.githubusercontent caches a branch path for a few minutes and ignores query
# strings, so a fresh commit can lag behind. Harmless for `main`; to test an
# unreleased change deterministically, pass the commit SHA as HP_REF.
set -uo pipefail
repo="${HP_REPO:-__HP_REPO__}"
ref="${HP_REF:-__HP_REF__}"
url="https://raw.githubusercontent.com/${repo}/${ref}/scripts/homepage-update.sh"
script="$(curl -fsSL --connect-timeout 10 --retry 3 --retry-connrefused "$url" 2>/dev/null)" || {
  echo "  x  Could not fetch $url" >&2
  echo "  !  This container follows '${ref}'. If that branch no longer carries" >&2
  echo "     the script, move it to the Release line from the Proxmox host:" >&2
  echo "     bash -c \"$(curl -fsSL https://raw.githubusercontent.com/${repo}/main/scripts/homepage.sh)\"" >&2
  exit 1
}
exec bash -c "$script" homepage-update "$@"
SHIM
  chmod +x /usr/bin/update
}
write_update_shim
msg_ok "Created update shim"

msg_info "Installing Homepage (prebuilt bundle)"
/usr/bin/update
msg_ok "Installed Homepage"

motd_ssh
customize
# customize() ends with the engine's write_update_entrypoint, which puts the
# community-scripts bootstrap back over ours. Write the shim last, or the
# container's `update` points at a script that does not exist.
write_update_shim
cleanup_lxc
INSTALL_SCRIPT
)"
  _install_script="${body//__HP_REPO__/$HP_REPO}"
  _install_script="${_install_script//__HP_REF__/$HP_REF}"
  _install_script="${_install_script//__HP_NODE_MAJOR__/$HP_NODE_MAJOR}"
  return 0
}

# ------------------------------------------------------------------------------
# update_script()
#
# Reached when this installer runs inside the container. The engine's
# migrate_update_entrypoint runs before this and may have replaced the shim, so
# the shim is written again here before it is used.
# ------------------------------------------------------------------------------
function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -f /etc/alpine-release ]]; then
    msg_error "This fork targets Alpine only; this container is not Alpine."
    msg_error "Recreate it with the installer instead of updating it."
    exit 1
  fi

  _hp_write_shim
  local rc=0
  /usr/bin/update "$@" || rc=$?
  exit "$rc"
}

# ------------------------------------------------------------------------------
# header_info()
#
# The engine's banner is fetched per script slug and falls back to the
# community-scripts attribution, so a fork showed someone else's name. This is
# the fork's own, and it needs no network.
# ------------------------------------------------------------------------------
header_info() {
  _cs_clear
  cat <<'BANNER'
  _   _  ___  __  __ _____ ____   _    ____ _____
 | | | |/ _ \|  \/  | ____|  _ \ / \  / ___| ____|
 | |_| | | | | |\/| |  _| | |_) / _ \| |  _|  _|
 |  _  | |_| | |  | | |___|  __/ ___ \ |_| | |___
 |_| |_|\___/|_|  |_|_____|_| /_/   \_\____|_____|
BANNER
  echo "  Reborn"
  echo
}

# ------------------------------------------------------------------------------
# description()
#
# The container notes Proxmox shows for this CTID. The engine's version links to
# https://community-scripts.org/scripts/<slug>, a page that does not exist for a
# fork; these notes point at the fork instead.
# ------------------------------------------------------------------------------
description() {
  IP=$(pct exec "$CTID" -- ip -4 addr show dev eth0 2>/dev/null | awk '/inet / {print $2}' | cut -d/ -f1 | head -n1 || true)
  [[ -n "$IP" ]] || IP=$(pct exec "$CTID" -- ip -6 addr show dev eth0 scope global 2>/dev/null | awk '/inet6 / {print $2}' | cut -d/ -f1 | head -n1 || true)

  local repo_url="https://github.com/${HP_REPO}"
  local notes
  notes=$(
    cat <<EOF
<div align='center'>
  <h2 style='font-size: 24px; margin: 20px 0;'>${APP} LXC</h2>

  <p style='margin: 16px 0;'>
    <a href='http://${IP}:3000' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>http://${IP}:3000</a>
  </p>

  <span style='margin: 0 10px;'>
    <i class="fa fa-github fa-fw" style="color: #f5f5f5;"></i>
    <a href='${repo_url}' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>
  </span>
  <span style='margin: 0 10px;'>
    <i class="fa fa-download fa-fw" style="color: #f5f5f5;"></i>
    <a href='${repo_url}/releases' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Releases</a>
  </span>
  <span style='margin: 0 10px;'>
    <i class="fa fa-exclamation-circle fa-fw" style="color: #f5f5f5;"></i>
    <a href='${repo_url}/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>
  </span>
</div>
EOF
  )
  pct set "$CTID" -description "$notes" || msg_warn "Could not write the container notes in Proxmox; the container itself is fine"
}

header_info "$APP"
variables
color
catch_errors

# Printed so a run identifies which installer it loaded: raw.githubusercontent
# serves a cached copy for a few minutes after a push, and a stale one looks
# exactly like a broken override.
msg_info "Fork installer: Alpine, prebuilt bundle, Node.js ${HP_NODE_MAJOR}, ref ${HP_REF}"

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:3000${CL}"
