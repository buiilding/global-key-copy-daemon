#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_DIR="$HOME/.config/systemd/user"
SERVICE_FILE="$SERVICE_DIR/keycopy-daemon.service"

mkdir -p "$SERVICE_DIR"

if [ ! -d "$PROJECT_DIR/.venv" ]; then
  python3 -m venv "$PROJECT_DIR/.venv"
fi

# shellcheck disable=SC1091
source "$PROJECT_DIR/.venv/bin/activate"
pip install -r "$PROJECT_DIR/requirements.txt"

sed "s|__PROJECT_DIR__|$PROJECT_DIR|g" "$PROJECT_DIR/systemd/keycopy-daemon.service" > "$SERVICE_FILE"

systemctl --user daemon-reload
systemctl --user enable --now keycopy-daemon.service
systemctl --user restart keycopy-daemon.service
systemctl --user status keycopy-daemon.service --no-pager

echo
echo "Installed and started keycopy-daemon.service"
echo "Logs: journalctl --user -u keycopy-daemon.service -f"
