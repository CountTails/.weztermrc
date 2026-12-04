--
-- FILE: test/unit/utils/configmanager.lua
-- PURPOSE: unit tests for the configmanager datatype
--

local luaunit = require("luaunit")
local configmanager = require("lua.utils.configmanager")

local function set_font_size(sz)
	return function(v)
		v.font_size = sz
	end
end

local function set_colors(colors)
	return function(v)
		v.color_scheme = colors
	end
end

local function set_wrong_field(bool)
	return function(v)
		v.wrong = bool
	end
end

function TestSettingValidOptionsWithCallablesAreReflectedInConfigTable()
	local font_size = 14
	local colors = "Batman"
	local config = configmanager:init():with(set_font_size(font_size)):with(set_colors(colors)):configure()

	luaunit.assertEquals(config.font_size, font_size)
	luaunit.assertEquals(config.color_scheme, colors)
end

function TestSettingInvalidOptionsWithCallableAreNotReflectedInConfigTable()
	local font_size = 14
	local colors = "Batman"
	local wrong = true
	local config = configmanager:init():with(set_font_size(font_size)):with(set_colors(colors))

	luaunit.assertFalse(pcall(config.with, set_wrong_field(wrong)))

	config = config:configure()
	luaunit.assertEquals(config.font_size, font_size)
	luaunit.assertEquals(config.color_scheme, colors)
	luaunit.assertNil(config.wrong)
end
