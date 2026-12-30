#!/bin/bash
set -euo pipefail

export HOME=/config
# Agent context and skills stay in the runtime's agent home.
# Webtop's OpenCode settings remain in the desktop config directory.
export OPENCODE_CONFIG_DIR=/home/agent/.config/opencode
export OPENCODE_CONFIG=/config/.config/opencode/opencode.json
export SHELL=/bin/bash
export LC_ALL=C.UTF-8
export DISPLAY=:1
export XDG_RUNTIME_DIR="$HOME/.XDG"
export XAUTHORITY="$XDG_RUNTIME_DIR/Xauthority"
export PIXELFLUX_WAYLAND=false
export START_DOCKER=false
export SELKIES_ENABLE_BASIC_AUTH=false
export SELKIES_ALLOWED_ORIGINS='*'
export SELKIES_COMMAND_ENABLED=true
export SELKIES_UI_TITLE='Webtop'
export NO_GAMEPAD=true
export NO_WEBCAM=true

mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/ssl" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
touch "$XAUTHORITY"

exec selkies session \
  --runtime-dir="$XDG_RUNTIME_DIR" \
  --session="bash /defaults/startwm.sh" \
  --wayland-session="bash /defaults/startwm_wayland.sh" \
  --public \
  --port=3000 \
  --https-port=3001 \
  --https-cert="$HOME/ssl/cert.pem" \
  --https-key="$HOME/ssl/cert.key"