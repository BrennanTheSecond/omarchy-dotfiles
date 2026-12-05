-- menu-keys (omarchy-dotfiles)
--
-- Stock Omarchy: SUPER + SPACE opens the Omarchy menu, SUPER + ALT + SPACE opens apps.
-- With this module:
--   SUPER + SPACE        -> apps
--   SUPER + ALT + SPACE  -> Omarchy menu (backup, works on any keyboard)
--   Copilot key          -> Omarchy menu (it sends SUPER + SHIFT + F23)
--   Menu key             -> Omarchy menu
--
-- Both dedicated keys are always bound. Keyboards nearly always have one or
-- the other, and a binding for a key that isn't there does nothing.
-- Note: binding Menu means it no longer opens right-click menus in apps.

o.rebind("SUPER + SPACE", "Apps", { menu = "apps" })
o.rebind("SUPER + ALT + SPACE", "Omarchy menu", { menu = "root" })
o.rebind("SUPER + SHIFT + F23", "Omarchy menu (Copilot key)", { menu = "root" })
o.rebind("Menu", "Omarchy menu (Menu key)", { menu = "root" })
