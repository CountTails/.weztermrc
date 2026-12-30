--
-- FILE: config/wezterm.lua
-- PURPOSE: Initialize the wezterm configuration for new wezterm GUI sessions
--

-- Setup event handlers
--require("lua.events")

-- Resolve options to table that wezterm can understand
--return require("lua.utils.configmanager"):init():configure()

local wezterm = require("wezterm")
local optionutils = require("lua.utils.options")
local config = require("lua.utils.configmanager")
local platform = require("lua.utils.platform")

--- Look for *.toml settings files in wezterm.config_dir/settings
---@return OptionData
local function find_settings()
	return optionutils:init(platform.fs.joinpathparts(wezterm.config_dir, "settings"))
end

--- Create a config table for configuration initialization
---@return ConfigBuilder
local function build_config()
	return wezterm.config_builder()
end

local cfg = config:init(build_config, find_settings)

for _, optgroup in pairs(require("lua.window")) do
	for _, opt in ipairs(optgroup.opts) do
		cfg = cfg:with(opt)
	end
end

return cfg:configure()
