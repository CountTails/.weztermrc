--
-- FILE: test/lib/wezterm/serde.lua
-- PURPOSE: mock the wezterm.serde components utilized in the wezterm configuration
--

local mockfs = require("mocks.fs")

local M = {}

--- Mock for the wezterm.serde.toml_decode function
---@param data string the data that will be "decoded"
---@return table
M.toml_decode = function(data)
	for _, file in pairs(mockfs.testdisk) do
		if file.raw == data and file.toml ~= nil then
			return file.toml
		end
	end
	error("TOML decode error")
end

return M
