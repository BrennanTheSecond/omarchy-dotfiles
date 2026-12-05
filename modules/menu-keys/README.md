# menu-keys

Puts the app launcher on the easy key and the Omarchy menu on a dedicated key.

| Key | Stock Omarchy | With this module |
|---|---|---|
| `SUPER+SPACE` | Omarchy menu | Apps |
| `SUPER+ALT+SPACE` | Apps | Omarchy menu (backup) |
| Copilot key | — | Omarchy menu |
| Menu key | — | Omarchy menu |

Most keyboards have either a Copilot key or a Menu key. Both are always bound,
and a binding for a key your keyboard lacks does nothing, so there's no setup.
`SUPER+ALT+SPACE` opens the Omarchy menu on keyboards with neither.

## Install

```sh
./install.sh          # or ./install.sh --copy
./uninstall.sh
```

## Notes

- The Copilot key sends `SUPER+SHIFT+F23`, which is what gets bound.
- Binding the Menu key means it no longer opens right-click menus in apps.
  Delete that line from `menu-keys.lua` if you want it back.
