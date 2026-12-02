--
-- FILE: test/lib/wezterm/gui.lua
-- PURPOSE: stubs for the wezterm.gui functions used in the wezterm configuration
--

local M = {}

--- Stores the current "active" GUI appearance value
---@type string
M.__appearance = "Light"

--- Retrives the window environement's "active" GUI theme
M.get_appearance = function()
	return M.__appearance
end

return M
