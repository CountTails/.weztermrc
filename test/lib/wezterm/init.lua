local M = {}

---@type string[]
M.log_capture = {}

M.home_dir = "/tmp/weztermrctest"
M.target_triple = "unknown-unknown-unknown"

M.log_error = function(msg, ...)
	local args = { ... }
	table.insert(M.log_capture, string.format("ERROR >> %s", string.format(msg, table.unpack(args))))
end

M.logs_contain = function(msg)
	for _, record in ipairs(M.log_capture) do
		if record:find(msg, 1, true) ~= nil then
			return true
		end
	end

	return false
end

M.config_builder = function()
	local builder = {}
	local this = {
		__newindex = function(tbl, key, value)
			if key == "font_size" or key == "color_scheme" then
				rawset(tbl, key, value)
			else
				error(string.format("%s is not a valid Config field", key))
			end
		end,
	}
	return setmetatable(builder, this)
end

M.color = require("wezterm.color")
M.serde = require("wezterm.serde")
M.gui = require("wezterm.gui")

return M
