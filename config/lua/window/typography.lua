--
-- FILE: config/lua/window/typography.lua
-- PURPOSE: functional options for the typography configuration of the wezterm environment
--

local wezterm = require("wezterm")
local platform = require("lua.utils.platform")
local tableutils = require("lua.utils.table")
local mathutils = require("lua.utils.math")

local typographykeyprefix = "window.typography"

local fontschema = {
	type = "table",
	required = true,
	fields = {
		family = { type = "string", required = true },
		weight = { type = "string", required = false },
		stretch = { type = "string", required = false },
		style = { type = "string", required = false },
		harfbuzz_features = { type = "table", required = false, elements = { type = "string", required = false } },
		freetype_load_target = { type = "string", required = false },
		freetype_render_target = { type = "string", required = false },
		freetype_load_flags = { type = "string", required = false },
	},
}

--- Resolve the fonts utilized for the configuration (font, char_select_font, pane_select_font, command_palette_font)
---@param opt OptionData
---@return table<string, any>
local function fontsetup(opt)
	local primaryfontkey = opt:createkey({ typographykeyprefix, "primaryfont" })
	local selectfontkey = opt:createkey({ typographykeyprefix, "selectedfont" })
	local commandfontkey = opt:createkey({ typographykeyprefix, "commandlistfont" })

	return {
		font = wezterm.font(opt:discovervalueas(primaryfontkey, fontschema)),
		char_select_font = wezterm.font(opt:discovervalueas(selectfontkey, fontschema)),
		command_palette_font = wezterm.font(opt:discovervalueas(commandfontkey, fontschema)),
	}
end

--- Resolve the font lookup protocol used for the configuration (font_dirs, font_locator)
---@param opt OptionData
---@return table<string, any>
local function fontlookup(opt)
	local fontdirskey
	local fontdirslookup = opt:createkey({ typographykeyprefix, "use_system_fonts_only" })
	if platform.os.is_linux() then
		fontdirskey = opt:createkey({ typographykeyprefix, "linux_font_dirs" })
	elseif platform.os.is_mac then
		fontdirskey = opt:createkey({ typographykeyprefix, "macos_font_dirs" })
	elseif platform.os.is_win() then
		fontdirskey = opt:createkey({ typographykeyprefix, "windows_font_dirs" })
	else
		local err = string.format(
			"[lua.window.typography.fontlookup]: cannot determine platform from target triple (%s)",
			wezterm.target_triple
		)
		wezterm.log_error(err)
		error(err)
	end

	return {
		font_dirs = opt:discovervalueas(
			fontdirskey,
			{ type = "table", required = true, elements = { type = "string", required = false } }
		),
		font_locator = opt:discovervalueas(fontdirslookup, tableutils.commonrule.required_boolean) == false
				and "ConfigDirsOnly"
			or nil,
	}
end

--- Resolve font sizing across the wezterm configuration
---@param opt OptionData
---@return table<string, any>
local function fontsizing(opt)
	local fontsizeopts = {
		basesz = opt:discovervalueas(
			opt:createkey({ typographykeyprefix, "printsize", "base" }),
			tableutils.commonrule.required_number
		),
		maxsz = opt:discovervalueas(
			opt:createkey({ typographykeyprefix, "printsize", "max" }),
			tableutils.commonrule.required_number
		),
		minsz = opt:discovervalueas(
			opt:createkey({ typographykeyprefix, "printsize", "min" }),
			tableutils.commonrule.required_number
		),
		selectdiff = opt:discovervalueas(
			opt:createkey({ typographykeyprefix, "printsize", "select_diff" }),
			tableutils.commonrule.required_number
		),
		cmddiff = opt:discovervalueas(
			opt:createkey({ typographykeyprefix, "printsize", "command_diff" }),
			tableutils.commonrule.required_number
		),
	}

	return {
		font_size = mathutils.clamp(fontsizeopts.basesz, fontsizeopts.minsz, fontsizeopts.maxsz),
		char_select_font_size = mathutils.clamp(
			fontsizeopts.basesz + fontsizeopts.selectdiff,
			fontsizeopts.minsz,
			fontsizeopts.maxsz
		),
		command_palette_font_size = mathutils.clamp(
			fontsizeopts.basesz + fontsizeopts.cmddiff,
			fontsizeopts.minsz,
			fontsizeopts.maxsz
		),
	}
end

---@type {opts: ConfigOption[], helpers: table<string, function>}
return {
	opts = {
		fontlookup,
		fontsetup,
		fontsizing,
	},
}
