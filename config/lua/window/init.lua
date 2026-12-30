--
-- FILE: config/lua/window/init.lua
-- PURPOSE: gather submodules in this directory
--

return {
	typography = require("lua.window.typography"),
	theme = require("lua.window.theme"),
	cursor = require("lua.window.cursor"),
	frame = require("lua.window.frame"),
}
