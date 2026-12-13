--
-- FILE: config/lua/window/typography.lua
-- PURPOSE: functional options for the typography configuration of the wezterm environment
--

local M = {}

--- Resolve the font size used by wezterm instances
---@param opt OptionData
---@return table<string, any>
M.resolve_font_size = function(opt)
	return {
		font_size = opt:get_value("window.typography.font_size"),
	}
end

return M
