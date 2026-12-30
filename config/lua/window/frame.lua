--
-- FILE: config/lua/window/frame.lua
-- PURPOSE: settings for window frame for the wezterm GUI session
--

local tableutils = require("lua.utils.table")

local frame_options_prefix = "window.frame"

--- Resolve the basic frame flags for the GUI session
---@param opt OptionData
---@return table<string, any>
local function basicoptions(opt)
	return {
		adjust_window_size_when_changing_font_size = opt:discovervalueas(
			opt:createkey({ frame_options_prefix, "adjust_window_size_when_changing_font_size" }),
			tableutils.commonrule.required_boolean
		),
		enable_scroll_bar = opt:discovervalueas(
			opt:createkey({ frame_options_prefix, "enable_scroll_bar" }),
			tableutils.commonrule.required_boolean
		),
		enable_tab_bar = opt:discovervalueas(
			opt:createkey({ frame_options_prefix, "enable_tab_bar" }),
			tableutils.commonrule.required_boolean
		),
		status_update_interval = opt:discovervalueas(
			opt:createkey({ frame_options_prefix, "status_update_interval" }),
			{ type = "number", required = true }
		),
	}
end

---@type {opts: ConfigOption[], helpers: function}
return {
	opts = { basicoptions },
}
