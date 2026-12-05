# omarchy-dotfiles

Small, independent tweaks for [Omarchy](https://omarchy.org)'s Hyprland setup.
Pick the ones you want and install each on its own. They work in any combination.

| Module | What it does |
|---|---|
| [`scrolling-layout`](modules/scrolling-layout) | Makes the scrolling layout the default. Column width follows the gaps toggle, `SUPER+R` cycles width presets, `SUPER+[` / `SUPER+]` merge or split columns, and listed apps open at a fixed width. |
| [`monitor-flip`](modules/monitor-flip) | `SUPER+CTRL+M` moves your external monitor(s) to the other side of the laptop. |
| [`menu-keys`](modules/menu-keys) | `SUPER+SPACE` opens apps. The Copilot key or Menu key opens the Omarchy menu. |

## Install

Needs Omarchy 4 or later (the Lua Hyprland config).

```sh
git clone https://github.com/BrennanTheSecond/omarchy-dotfiles
cd omarchy-dotfiles
./modules/scrolling-layout/install.sh    # or any other module
```

Remove one with its `uninstall.sh`.

## How it works

Each module is one Lua file. `install.sh`:

1. symlinks it to `~/.config/hypr/dotfiles/<module>.lua`, so a `git pull` here
   updates it (pass `--copy` to copy it instead and keep no link to this folder)
2. adds one line to `~/.config/hypr/hyprland.lua`, after Omarchy's defaults and toggles:
   `require("hypr.dotfiles.<module>") -- omarchy-dotfiles:<module>`
3. reloads Hyprland, and undoes steps 1–2 if Hyprland reports config errors

Modules never edit `bindings.lua`, `looknfeel.lua` or anything in
`/usr/share/omarchy`, so `omarchy update` and your own config are left alone.
Running `install.sh` again does nothing new. Any file a module would replace
is first moved aside to `<file>.bak.<timestamp>`.

## License

[MIT](LICENSE)
