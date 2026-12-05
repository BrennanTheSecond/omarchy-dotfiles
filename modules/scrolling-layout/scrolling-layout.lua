-- scrolling-layout (omarchy-dotfiles)
--
-- Makes Hyprland's scrolling layout the default and tunes it. Loaded from
-- ~/.config/hypr/hyprland.lua AFTER require("default.hypr.toggles"), so the
-- gaps toggle has already been applied when this reads it.
--
-- Everything below only affects workspaces whose tiled layout is "scrolling".
--
--   * Scrolling is the default layout for every workspace.
--   * One column -> full width.
--   * New columns open at the default width, which follows the gaps toggle
--     (SUPER + SHIFT + BACKSPACE):
--       gaps on  -> PEEK_WIDTH (0.49): a sliver of the next column shows
--       gaps off -> FULL_WIDTH (0.5): two columns fill the screen exactly
--   * SUPER + R / SUPER + SHIFT + R cycle the focused column through WIDTH_PRESETS.
--   * SUPER + [ / SUPER + ] pull the window into the neighbouring column, or
--     push it out into its own column when it shares one.
--   * Apps in APP_WIDTHS open at a fixed width.

local PEEK_WIDTH = 0.49
local FULL_WIDTH = 0.5

-- Widths SUPER + R cycles through. "default" is replaced with the width
-- picked from the gaps toggle above.
local WIDTH_PRESETS = { 0.34, "default", 0.66, 1.0 }

-- Window class regexes and the column width they open at. Find an app's class
-- with `hyprctl clients` while it's running.
local APP_WIDTHS = {
	-- Minecraft launcher, plus the game window it spawns ("Minecraft* 1.21.x").
	{ class = "^(minecraft-launcher|Minecraft.*)$", width = 1.0 },
	-- Valheim: native Linux build, or steam_app_892970 when run through Proton.
	{ class = "^(valheim.*|steam_app_892970)$", width = 1.0 },
	-- Palworld (always runs through Proton).
	{ class = "^steam_app_1623730$", width = 1.0 },
}

-- Gaps come back as a number or { top, right, bottom, left }; any non-zero side counts.
local function has_gaps(key)
	local gaps = hl.get_config(key)
	if type(gaps) == "number" then
		return gaps > 0
	end

	for _, side in pairs(gaps or {}) do
		if side > 0 then
			return true
		end
	end

	return false
end

-- The gaps toggle ends with `hyprctl reload`, which re-runs this file, so the
-- width is re-picked on every toggle. Columns already open keep their width.
local default_width = (has_gaps("general.gaps_in") or has_gaps("general.gaps_out")) and PEEK_WIDTH or FULL_WIDTH

local presets = {}
for _, width in ipairs(WIDTH_PRESETS) do
	table.insert(presets, width == "default" and default_width or width)
end

hl.config({
	general = {
		layout = "scrolling",
	},
	scrolling = {
		fullscreen_on_one_column = true,
		column_width = default_width,
		explicit_column_widths = table.concat(presets, ", "),
	},
})

-- scrolling_width only applies when a window first opens on a scrolling
-- workspace; moving it there later keeps whatever width it had.
for _, app in ipairs(APP_WIDTHS) do
	o.window(app.class, { scrolling_width = app.width })
end

o.bind("SUPER + R", "Cycle column width", hl.dsp.layout("colresize +conf"))
o.bind("SUPER + SHIFT + R", "Cycle column width backward", hl.dsp.layout("colresize -conf"))
-- code:34 / code:35 are the [ and ] keys.
o.bind("SUPER + code:34", "Consume into left column or expel", hl.dsp.layout("consume_or_expel prev"))
o.bind("SUPER + code:35", "Consume into right column or expel", hl.dsp.layout("consume_or_expel next"))
