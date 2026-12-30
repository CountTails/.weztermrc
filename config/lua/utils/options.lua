--
-- FILE: config/lua/utils/options.lua
-- PURPOSE: utilities for reading and validating configuration data values

local wezterm = require("wezterm")
local tableutils = require("lua.utils.table")
local platform = require("lua.utils.platform")

---@class OptionData
---@field private data table the lua table reflecting the loaded options
local OptionData = {}
OptionData.__index = OptionData

--- Initializes the options from the discoverable sources
---@param dir string path of the directory that should be globbed for config files
---@param optext? string patttern to glob for under the directory search path
---@return OptionData
function OptionData:init(dir, optext)
	local this = setmetatable({ data = {} }, self)

	optext = optext or "*.toml"
	local glob = platform.fs.joinpathparts(dir, optext)
	for _, file in ipairs(wezterm.glob(glob)) do
		this:load(file)
	end

	return this
end

--- Loads the given path as TOML and merges the resulting table into the internal options data table
---@param path string the file to load
---@private
function OptionData:load(path)
	local ok, contents_or_err, data_or_err
	ok, contents_or_err = pcall(platform.fs.readall, path)
	if not ok then
		print(contents_or_err)
		local err = string.format("[OptionData:load]: could not read option file data: %s", tostring(contents_or_err))
		wezterm.log_error(err)
		error(err)
	end

	ok, data_or_err = pcall(wezterm.serde.toml_decode, contents_or_err)
	if not ok then
		local err =
			string.format("[OptionData:load]: could not parse options file contents as TOML: %s", tostring(data_or_err))
		wezterm.log_error(err)
		error(err)
	end

	tableutils.merge(self.data, data_or_err)
end

--- Concatenates the given string array into a dot-notation key
---@param parts string[] the string parts to create a key from
---@param sep string? the separator to join the parts as
---@return string
function OptionData:createkey(parts, sep)
	local splitter = sep or "."
	return table.concat(parts, splitter)
end

--- Retrieves the value specified by the given qualified name if it exists and validates its structure if a rule is specified
---@param qname string the qualified name to lookup
---@param rule? ValidationRule the optional rule validating the discovered option value
---@return any
function OptionData:discovervalueas(qname, rule)
	local data = tableutils.deep_idx(self.data, qname)

	if data == nil then
		local err = string.format("Nothing found for key: %q", qname)
		wezterm.log_error(err)
		error(err)
	end

	if rule == nil then
		return data
	end

	local _, err = tableutils.validate(data, rule, "options")

	if err == nil then
		return data
	else
		local errmsg = string.format("Validation failed: %s (%s)", err.got, err.expected)
		wezterm.log_error(errmsg)
		error(errmsg)
	end
end

return OptionData
