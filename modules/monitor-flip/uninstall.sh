#!/usr/bin/env bash
# Removes the monitor-flip keybind and script. monitors.lua is left as it is.
MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$MODULE_DIR/../../lib/module.sh"

uninstall_module monitor-flip
remove_file "$BIN_DIR/monitor-flip"
