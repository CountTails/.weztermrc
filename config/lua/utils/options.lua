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

	local ok, verr = this:validate()
	if not ok and verr then
		local err =
			string.format("[OptionData:init]: validation failed (got: %s, expected: %s)", verr.got, verr.expected)
		wezterm.log_error(err)
		error(err)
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

--- Validates the internal options data table against a given schema
---@return boolean ok true if the validation succeeds and false otherwise
---@return ValidationError|nil
---@private
function OptionData:validate()
	return tableutils.validate(self.data, require("lua.utils.optschema"), "config")
end

--- Retrieves the value specified by the given qualified name if it exists
---@param qname string the qualified name to lookup
---@return any
function OptionData:get_value(qname)
	return tableutils.deep_idx(self.data, qname)
end

return OptionData
