--
-- FILE: config/lua/utils/configmanager.lua
-- PURPOSE: manage the resolution of option data into wezterm config options

local wezterm = require("wezterm")

---@alias ConfigBuilder table<string, any>
---@alias ConfigOption fun(opts: ConfigBuilder): ...

---@class ConfigManager
---@field private options ConfigBuilder
local ConfigManager = {}
ConfigManager.__index = ConfigManager

--- Initialize the config builder
---@return ConfigManager
function ConfigManager:init()
	local config = setmetatable({ options = wezterm.config_builder() }, self)
	return config
end

--- Add an option to apply to the configuration
---@param opt ConfigOption
---@return ConfigManager
function ConfigManager:with(opt)
	opt(self.options)
	return self
end

--- Return the wezterm configuration builder under management
function ConfigManager:configure()
	return self.options
end

return ConfigManager
