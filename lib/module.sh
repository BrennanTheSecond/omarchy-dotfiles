# Shared helpers for module install/uninstall scripts. Source this file; don't run it.
#
# Every module installs the same way:
#   1. its Lua file goes in ~/.config/hypr/dotfiles/<name>.lua (symlink, or a copy with --copy)
#   2. one marked line is added to ~/.config/hypr/hyprland.lua:
#        require("hypr.dotfiles.<name>") -- omarchy-dotfiles:<name>
#   3. Hyprland is reloaded and checked for config errors.

set -euo pipefail

HYPR_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
HYPRLAND_LUA="$HYPR_DIR/hyprland.lua"
MODULES_DIR="$HYPR_DIR/dotfiles"
BIN_DIR="$HOME/.local/bin"

COPY=0
for arg in "$@"; do
  case "$arg" in
    --copy) COPY=1 ;;
    -h | --help)
      echo "Usage: $(basename "$0") [--copy]"
      echo "  --copy  copy files instead of symlinking them to this repo"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die() {
  printf '\033[1;31mxx\033[0m %s\n' "$*" >&2
  exit 1
}

require_omarchy() {
  [[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."
  command -v omarchy >/dev/null || die "Omarchy not found. These modules are for Omarchy (https://omarchy.org)."
  [[ -f $HYPRLAND_LUA ]] || die "$HYPRLAND_LUA not found."
  grep -q 'require("default.hypr.omarchy")' "$HYPRLAND_LUA" ||
    die "$HYPRLAND_LUA doesn't look like Omarchy's Lua config (needs Omarchy 4 or later)."
}

# install_file <source> <destination>
# Symlinks (or copies with --copy). Anything else already at the destination is
# moved aside to <destination>.bak.<timestamp> first.
install_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"

  if [[ -L $dest && $(readlink -f "$dest") == "$(readlink -f "$src")" && $COPY -eq 0 ]]; then
    return 0
  fi

  if [[ -e $dest || -L $dest ]]; then
    if [[ ! -L $dest ]] && cmp -s "$src" "$dest"; then
      [[ $COPY -eq 1 ]] && return 0
    elif [[ -L $dest && $(readlink -f "$dest") == "$(readlink -f "$src")" ]]; then
      : # our own symlink, being swapped for a copy
    else
      local backup
      backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
      mv "$dest" "$backup"
      warn "Moved existing $dest to $backup"
    fi
    rm -f "$dest"
  fi

  if [[ $COPY -eq 1 ]]; then
    cp "$src" "$dest"
  else
    ln -s "$(readlink -f "$src")" "$dest"
  fi
  info "Installed $dest"
}

# remove_file <destination>: removes it only if it's a symlink or a file.
remove_file() {
  local dest="$1"
  if [[ -L $dest || -f $dest ]]; then
    rm -f "$dest"
    info "Removed $dest"
  fi
}

marker() { echo "-- omarchy-dotfiles:$1"; }

# add_require <name>: adds the module's require line to hyprland.lua, once.
# It goes right after require("default.hypr.toggles") so it runs after all of
# Omarchy's defaults and toggles, or at the end of the file if that line is missing.
add_require() {
  local name="$1" line
  line="require(\"hypr.dotfiles.$name\") $(marker "$name")"

  if grep -qF -e "$(marker "$name")" "$HYPRLAND_LUA"; then
    return 0
  fi

  local tmp
  tmp="$(mktemp)"
  # After the last module already installed, so modules load in install order.
  local anchor='require("default.hypr.toggles")'
  if grep -qF -e '-- omarchy-dotfiles:' "$HYPRLAND_LUA"; then
    anchor="$(grep -F -e '-- omarchy-dotfiles:' "$HYPRLAND_LUA" | tail -n 1)"
  fi

  if grep -qF -e "$anchor" "$HYPRLAND_LUA"; then
    awk -v anchor="$anchor" -v line="$line" '
      { lines[NR] = $0; if (index($0, anchor)) last = NR }
      END { for (i = 1; i <= NR; i++) { print lines[i]; if (i == last) print line } }
    ' "$HYPRLAND_LUA" >"$tmp"
  else
    cat "$HYPRLAND_LUA" >"$tmp"
    printf '\n%s\n' "$line" >>"$tmp"
  fi
  # Write in place so a symlinked hyprland.lua stays a symlink.
  cat "$tmp" >"$HYPRLAND_LUA"
  rm -f "$tmp"
  info "Added $name to $HYPRLAND_LUA"
}

# remove_require <name>: removes the module's marked line from hyprland.lua.
remove_require() {
  local name="$1"
  grep -qF -e "$(marker "$name")" "$HYPRLAND_LUA" || return 0

  local tmp
  tmp="$(mktemp)"
  grep -vF -e "$(marker "$name")" "$HYPRLAND_LUA" >"$tmp" || true
  cat "$tmp" >"$HYPRLAND_LUA"
  rm -f "$tmp"
  info "Removed $name from $HYPRLAND_LUA"
}

# reload_and_check: reloads Hyprland and returns non-zero if it reports config errors.
# Outside a Hyprland session it does nothing; the change applies at next login.
reload_and_check() {
  if [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || ! command -v hyprctl >/dev/null; then
    warn "Hyprland isn't running here; the change applies at next login."
    return 0
  fi

  hyprctl reload >/dev/null
  sleep 0.5
  local errors
  errors="$(hyprctl configerrors | sed '/^[[:space:]]*$/d')"
  if [[ -n $errors ]]; then
    warn "Hyprland reported config errors:"
    echo "$errors" >&2
    return 1
  fi
  info "Hyprland reloaded with no config errors."
}

# install_module <name>: the common install path for a module whose Lua file is
# modules/<name>/<name>.lua. Rolls back if Hyprland reports errors.
install_module() {
  local name="$1" module_dir="$2"
  require_omarchy
  install_file "$module_dir/$name.lua" "$MODULES_DIR/$name.lua"
  add_require "$name"
  if ! reload_and_check; then
    warn "Rolling back $name."
    remove_require "$name"
    remove_file "$MODULES_DIR/$name.lua"
    reload_and_check || true
    die "$name was not installed."
  fi
  info "$name installed."
}

uninstall_module() {
  local name="$1"
  require_omarchy
  remove_require "$name"
  remove_file "$MODULES_DIR/$name.lua"
  rmdir "$MODULES_DIR" 2>/dev/null || true
  reload_and_check || true
  info "$name uninstalled."
}
