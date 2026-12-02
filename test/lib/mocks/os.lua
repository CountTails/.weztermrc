--
-- FILE: test/lib/mocks/os.lua
-- PURPOSE: manage the wezterm target triple value to simulate different OS environments
--

local wezterm = require("wezterm")

local M = {}

--- Temporarily mocks the target triple to contain temp value so that the answers of platform.os functions are influenced accordingly
---@param tmptargettriple string the temporary target triple to use to influence the platform predicate functions
---@param callback function the code to execute while the target triple is mocked
---@param ... any the sequence of arguments to pass to the callback parameter
M.mock_target_triple = function(tmptargettriple, callback, ...)
	local orignal = wezterm.target_triple
	local args = { ... }
	--#region mocked wezterm.target_triple
	wezterm.target_triple = tmptargettriple

	local ok, err = pcall(function()
		callback(table.unpack(args))
	end)

	--#endregion mocked wezterm.target_triple
	wezterm.target_triple = orignal
	if not ok or err ~= nil then
		error(err)
	end
end

--- Temporarily mocks the window environment to contain a temp value so that the answers of wezterm.gui.get_appearance is influenced accordingly
---@param tmptheme string the temporary appearance value to use to influence the get_appearance function
---@param callback function the code to execute while the get_appearance value is mocked
M.mock_window_appearance = function(tmptheme, callback, ...)
	local original = wezterm.gui.__appearance
	local args = { ... }
	--#region mocked wezterm.gui.get_appearance() behavior
	wezterm.gui.__appearance = tmptheme
	local ok, err = pcall(function()
		callback(table.unpack(args))
	end)

	--#endregion mocked wezterm.gui.get_appearance() behavior
	wezterm.gui.__appearance = original
	if not ok or err ~= nil then
		error(err)
	end
end

M.windows_example = "x86_64-pc-windows-msvc"
M.linux_example = "x86_64-unknown-linux-gnu"
M.macos_example = "aarch64-apple-darwin"
M.appearances = {
	dark_on_light = "Light",
	light_on_dark = "Dark",
	hc_dark_on_light = "LightHighContrast",
	hc_light_on_dark = "DarkHighContrast",
}

return M
