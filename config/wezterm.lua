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
local windowsettings = require("lua.window")

local optionmapping = {
	fontsz = windowsettings.typography.resolve_font_size,
}

--- Look for *.toml settings files in wezterm.config_dir/settings
---@return OptionData
local function find_settings()
	return optionutils:init(wezterm.config_dir .. "/settings")
end

--- Create a config table for configuration initialization
---@return ConfigBuilder
local function build_config()
	return wezterm.config_builder()
end

return config:init(build_config, find_settings):with(optionmapping.fontsz):configure()
