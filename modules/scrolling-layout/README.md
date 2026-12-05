# scrolling-layout

Makes Hyprland's [scrolling layout](https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/)
the default for every workspace and tunes it.

- **Default width follows the gaps toggle** (`SUPER+SHIFT+BACKSPACE`): new
  columns open at 0.49 with gaps on (a sliver of the next column shows), or
  0.5 with gaps off (two columns fill the screen exactly). Columns already
  open keep their width.
- **One column fills the screen.**
- **Width presets:** `SUPER+R` / `SUPER+SHIFT+R` cycle the focused column
  through 0.34, the default width, 0.66 and 1.0.
- **Merge and split columns:** `SUPER+[` / `SUPER+]` move the window into the
  column on the left/right, or into its own column if it already shares one.
- **Per-app widths:** apps in `APP_WIDTHS` open at a fixed width. It ships with
  Minecraft, Valheim and Palworld at full width.

## Install

```sh
./install.sh          # or ./install.sh --copy
./uninstall.sh
```

## Settings

Edit the top of `scrolling-layout.lua`:

- `PEEK_WIDTH` / `FULL_WIDTH`: default width with gaps on / off
- `WIDTH_PRESETS`: the widths `SUPER+R` cycles through
- `APP_WIDTHS`: add `{ class = "^my-app$", width = 1.0 }`. Find an app's
  class with `hyprctl clients` while it's running.

With the default symlink install, editing the file in this repo changes your
setup directly. With `--copy`, edit `~/.config/hypr/dotfiles/scrolling-layout.lua`.

## Notes

- This loads after `looknfeel.lua`, so it overrides any `layout` set there.
  `SUPER+L` still switches a single workspace to another layout.
- Per-app widths only apply when a window opens on a scrolling workspace.
