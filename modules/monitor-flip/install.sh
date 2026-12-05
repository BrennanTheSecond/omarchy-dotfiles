#!/usr/bin/env bash
# Installs the monitor-flip script and its SUPER + CTRL + M keybind.
MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$MODULE_DIR/../../lib/module.sh"

require_omarchy
install_file "$MODULE_DIR/monitor-flip" "$BIN_DIR/monitor-flip"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "$BIN_DIR is not on your PATH; the keybind won't find monitor-flip." ;;
esac
grep -qsE '"auto-(left|right)"' "$HYPR_DIR/monitors.lua" ||
  warn "No monitor in $HYPR_DIR/monitors.lua uses \"auto-left\"/\"auto-right\" yet; see the README."
install_module monitor-flip "$MODULE_DIR"
