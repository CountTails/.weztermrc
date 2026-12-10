local wezterm = require("wezterm")
local M = {}

--- Resolve the primary font from the configuration settings
---@param cfg OptionData
---@return 'wezterm.Font'
M.resolve_font = function(cfg)
	local font_key = "typograhy.scaling.font"
	local font_entry = cfg:get_value(font_key) --- typography.fonts.terminal
	local font_opts = cfg:get_value(font_entry)

	return wezterm.font({ font_opts })
end

return M
