#!/usr/bin/env bash
# Install tsuzuri's T3 service without migrating any existing projects or state.
set -euo pipefail
[[ $(hostname -s) == tsuzuri && $EUID != 0 ]] || {
  echo 'Run this as jamesblair inside tsuzuri.' >&2
  exit 1
}
export PATH="$HOME/.local/bin:$PATH"
tailscale_ip=$(tailscale ip -4)
if ! command -v t3 >/dev/null; then
  curl -fsSL https://t3.codes/install.sh | sh
fi
mkdir -p "$HOME/.t3"
service_env="$HOME/.t3/service.env"
touch "$service_env"
chmod 600 "$service_env"
sed -i '/^T3CODE_HOST=/d' "$service_env"
printf 'T3CODE_HOST=%s\n' "$tailscale_ip" >> "$service_env"
sudo loginctl enable-linger "$USER"
XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_RUNTIME_DIR
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
t3 service install
t3 service status
