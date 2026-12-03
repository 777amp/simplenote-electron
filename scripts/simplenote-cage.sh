#!/bin/sh
# Launcher for Simplenote on Void Linux (aarch64 / Raspberry Pi 4B) under cage.
#
# Exit / kill controls:
#   - UI Quit button (top-right toolbar "X" or sidebar footer "Quit")
#   - Ctrl+Q        : graceful quit
#   - Ctrl+Shift+Q  : immediate force-quit
#   - SIGTERM/SIGINT: clean exit (e.g. `pkill -TERM simplenote`)
#
# GPU fallback:
#   SIMPLENOTE_DISABLE_GPU=1 ./simplenote-cage.sh

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
APP_BIN="${SCRIPT_DIR}/simplenote"

if [ ! -x "${APP_BIN}" ]; then
  echo "Error: simplenote binary not found or not executable at ${APP_BIN}" >&2
  exit 1
fi

# Void Linux (runit) does not set XDG_RUNTIME_DIR by default without elogind/pam_rundir;
# cage requires it for the Wayland socket.
if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
  XDG_RUNTIME_DIR="/tmp/xdg-runtime-$(id -u)"
  export XDG_RUNTIME_DIR
fi
if [ ! -d "${XDG_RUNTIME_DIR}" ]; then
  mkdir -p "${XDG_RUNTIME_DIR}"
  chmod 0700 "${XDG_RUNTIME_DIR}"
fi

set -- \
  --ozone-platform=wayland \
  --enable-features=WaylandWindowDecorations \
  --disable-smooth-scrolling \
  --disable-dev-shm-usage

# Fall back to --no-sandbox if unprivileged user namespaces are disabled
if [ -r /proc/sys/kernel/unprivileged_userns_clone ]; then
  if [ "$(cat /proc/sys/kernel/unprivileged_userns_clone)" = "0" ]; then
    set -- "$@" --no-sandbox
  fi
fi

if [ "${SIMPLENOTE_DISABLE_GPU:-0}" = "1" ]; then
  set -- "$@" --disable-gpu
fi

# If already inside a Wayland compositor (e.g. launched by cage), exec directly.
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
  exec "${APP_BIN}" "$@"
fi

if ! command -v cage >/dev/null 2>&1; then
  echo "Error: 'cage' is not installed. Install it on Void Linux with: sudo xbps-install -Sy cage" >&2
  exit 1
fi

exec cage -- "${APP_BIN}" "$@"
