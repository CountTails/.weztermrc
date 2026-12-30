--
-- FILE: config/lua/window/theme.lua
-- PURPOSE: configure the theming properties of the wezterm configuration
--

local wezterm = require("wezterm")
local platform = require("lua.utils.platform")
local tableutils = require("lua.utils.table")

local theme_key_prefix = "window.theme"
local picked_theme_schema = {
	type = "table",
	required = true,
	fields = {
		label = { type = "string", required = true },
		default = { type = "string", required = true },
		toggle = {
			type = "table",
			required = false,
			fields = { light = { type = "string", required = true }, dark = { type = "string", required = true } },
		},
	},
}

--- Determines whether a given value matches a 6 digit hex color code
---@param v any the value to match against a hex code pattern (if it is a string)
---@return boolean
local function is_hex_string(v)
	if type(v) == "string" then
		return v:match("^#%x%x%x%x%x%x$") ~= nil
	end
	return false
end

--- Resolves the given color key using the provided scheme to a hex color string
---@param key string the key to resolve
---@param scheme {colors: table} the resolution key
---@return string
local function dynamic_color_ref(key, scheme)
	local scheme_pattern = "^scheme:(.+)$"
	local color = tableutils.deep_idx(scheme.colors, key:match(scheme_pattern))

	if pcall(wezterm.color.parse, color) then
		return color
	end

	local err = string.format("[lua.window.theme.dynamic_color_ref]: unresolved dynamic color reference (%s)", key)
	wezterm.log_error(err)
	error(err)
end

--- Load a color scheme from wherever it can be found (builtin, file, etc.)
---@param src string
---@return {metadata: table, colors: table}
local function load_theme(src)
	local builtins = wezterm.color.get_builtin_schemes()
	if builtins[src] ~= nil then
		return {
			metadata = { name = src, author = "Builtin" },
			colors = builtins[src],
		}
	end

	local loaders = {
		wezterm.color.load_scheme,
		wezterm.color.load_base16_scheme,
		wezterm.color.load_terminal_sexy_scheme,
	}
	for _, loader in ipairs(loaders) do
		local ok, colors, metadata = pcall(loader, src)

		if ok then
			return {
				metadata = metadata,
				colors = colors,
			}
		end
	end

	local err = string.format("[lua.window.theme.load_theme]: %q could not be loaded from builtins or a file")
	wezterm.log_error(err)
	error(err)
end

--- Resolve the colorschemes table for the wezterm configuration
---@param opt OptionData
---@return table<string, any>
local function colorschemes(opt)
	local picked = opt:discovervalueas(opt:createkey({ theme_key_prefix, "colorscheme" }), picked_theme_schema)
	local lookup = picked.toggle == nil and picked.default
		or (platform.theme.is_dark_mode() and picked.toggle.dark or picked.toggle.light)

	local scheme = load_theme(lookup)
	return {
		colors = scheme.colors,
	}
end

--- Add additional directories to the color scheme dir lookup path
---@param opt OptionData
---@return table<string, any>
local function schemesdir(opt)
	local schemedirparts = opt:discovervalueas(
		opt:createkey({ theme_key_prefix, "schemedirparts" }),
		{ type = "table", required = true, elements = { type = "string", required = false } }
	)

	return {
		color_scheme_dirs = { platform.fs.joinpathparts(wezterm.config_dir, table.unpack(schemedirparts)) },
	}
end

--- Resolve the colors used for char select foreground and background
---@param opt OptionData
---@return table<string, any>
local function charselectcolors(opt)
	local scheme = colorschemes(opt)

	local fg = opt:discovervalueas(
		opt:createkey({ theme_key_prefix, "charselectcolors", "fg_color" }),
		{ type = "string", required = true }
	)
	local bg = opt:discovervalueas(
		opt:createkey({ theme_key_prefix, "charselectcolors", "bg_color" }),
		{ type = "string", required = true }
	)

	return {
		char_select_bg_color = is_hex_string(bg) and bg or dynamic_color_ref(bg, scheme),
		char_select_fg_color = is_hex_string(fg) and fg or dynamic_color_ref(fg, scheme),
	}
end

--- Resolve the colors used for the command palette foreground and background
---@param opt OptionData
---@return table<string, any>
local function cmdpalettecolors(opt)
	local scheme = colorschemes(opt)

	local fg = opt:discovervalueas(
		opt:createkey({ theme_key_prefix, "commandlistcolors", "fg_color" }),
		{ type = "string", required = true }
	)
	local bg = opt:discovervalueas(
		opt:createkey({ theme_key_prefix, "commandlistcolors", "bg_color" }),
		{ type = "string", required = true }
	)

	return {
		command_palette_bg_color = is_hex_string(bg) and bg or dynamic_color_ref(bg, scheme),
		command_palette_fg_color = is_hex_string(fg) and fg or dynamic_color_ref(fg, scheme),
	}
end

---@type {opts: ConfigOption[], helpers: function}
return {
	opts = { schemesdir, colorschemes, charselectcolors, cmdpalettecolors },
}
