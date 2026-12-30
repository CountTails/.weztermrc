--
-- FILE: config/lua/window/cursor.lua
-- PURPOSE: customize the appearance of the cursor
--

local cursor_settings_prefix = "window.cursor"

--- Resolves the cursor block style for the wezterm session
---@param opt OptionData
---@return table<string, any>
local function cursor_style(opt)
	local style =
		opt:discovervalueas(opt:createkey({ cursor_settings_prefix, "style" }), { type = "string", required = true })

	return {
		default_cursor_style = style,
	}
end

--- Resolve the blinking animation settings for the wezterm session
---@param opt OptionData
---@return table<string, any>
local function cursor_animation(opt)
	local blink_in_fn = opt:discovervalueas(
		opt:createkey({ cursor_settings_prefix, "blink_ease_in" }),
		{ type = "string", required = true }
	)

	local blink_out_fn = opt:discovervalueas(
		opt:createkey({ cursor_settings_prefix, "blink_ease_out" }),
		{ type = "string", required = true }
	)
	local blink_rate = opt:discovervalueas(
		opt:createkey({ cursor_settings_prefix, "blink_rate" }),
		{ type = "number", required = true }
	)

	return {
		cursor_blink_ease_in = blink_in_fn,
		cursor_blink_ease_out = blink_out_fn,
		cursor_blink_rate = blink_rate,
	}
end

---@type {opts: ConfigOption[], helpers: function}
return {
	opts = { cursor_style, cursor_animation },
}
