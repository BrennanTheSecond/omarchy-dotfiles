# monitor-flip

`SUPER+CTRL+M` moves your external monitor(s) to the other side of the laptop,
for when a dock or a different desk puts them on the opposite side.

It swaps every `"auto-left"` and `"auto-right"` position in
`~/.config/hypr/monitors.lua`, then reloads Hyprland. Press it again to swap back.

## Requirements

Your `monitors.lua` must place external monitors with `auto-left` or `auto-right`, e.g.:

```lua
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.25 })
hl.monitor({ output = "DP-1",  mode = "preferred", position = "auto-left", scale = 1 })
```

If it finds neither, it shows a notification and changes nothing.

## Install

```sh
./install.sh          # or ./install.sh --copy
./uninstall.sh
```

Installs the `monitor-flip` script to `~/.local/bin` (which must be on your
`PATH`; it is on Omarchy) and the keybind. You can also run `monitor-flip` from a terminal.

`uninstall.sh` removes the script and keybind and leaves `monitors.lua` as it is.
