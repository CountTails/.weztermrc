local mockfs = require("mocks.fs")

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

M.glob = function(pattern)
	local wildcard = pattern:find("*", 1, true)
	if wildcard == nil then
		return {}
	end

	local prefix = pattern:sub(1, wildcard - 1)
	local suffix = pattern:sub(wildcard + 1)
	local matches = {}

	for item, _ in pairs(mockfs.testdisk) do
		if
			#item >= #prefix + #suffix
			and item:sub(1, #prefix) == prefix
			and (suffix == "" or item:sub(-#suffix) == suffix)
		then
			local wildcard_part = item:sub(#prefix + 1, #item - #suffix)
			if not wildcard_part:find("/", 1, true) then
				matches[#matches + 1] = item
			end
		end
	end

	return matches
end

M.color = require("wezterm.color")
M.serde = require("wezterm.serde")
M.gui = require("wezterm.gui")

return M
