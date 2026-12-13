--
-- FILE: config/lua/utils/configmanager.lua
-- PURPOSE: manage the resolution of option data into wezterm config options

local wezterm = require("wezterm")
local tableutils = require("lua.utils.table")
local optionutils = require("lua.utils.options")

---@alias ConfigBuilder table<string, any>
---@alias ConfigOption fun(opts: OptionData): table<string, any>

--- A default implementation of reading external options from disk into config
---@return OptionData
local function default_option_data_reader()
	return optionutils:init(wezterm.config_dir)
end

--- A default implementation of creating a configuration table
---@return ConfigBuilder
local function default_config_table_factory()
	return {}
end

---@class ConfigManager
---@field private config ConfigBuilder
---@field private options OptionData
local ConfigManager = {}
ConfigManager.__index = ConfigManager

--- Initialize the config builder
---@param configbuilder? fun(): ConfigBuilder
---@param optionresource? fun(): OptionData
---@return ConfigManager
function ConfigManager:init(configbuilder, optionresource)
	local buildcfg = configbuilder or default_config_table_factory
	local readopts = optionresource or default_option_data_reader
	local this = setmetatable({
		config = buildcfg(),
		options = readopts(),
	}, self)
	return this
end

--- Add an option to apply to the configuration
---@param opt ConfigOption
---@return ConfigManager
function ConfigManager:with(opt)
	tableutils.merge(self.config, opt(self.options))
	return self
end

--- Return the wezterm configuration builder under management
---@return ConfigBuilder
function ConfigManager:configure()
	return self.config
end

return ConfigManager
