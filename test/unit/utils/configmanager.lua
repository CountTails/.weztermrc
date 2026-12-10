--
-- FILE: test/unit/utils/configmanager.lua
-- PURPOSE: unit tests for the configmanager datatype
--

local luaunit = require("luaunit")
local configmanager = require("lua.utils.configmanager")
local optionsutils = require("lua.utils.options")
local mockfs = require("lib.mocks.fs")

---@param options OptionData
local function set_font_size(options)
	return {
		font_size = options:get_value("appearance.font_size"),
	}
end

---@param options OptionData
local function set_colors(options)
	return {
		color_scheme = options:get_value("appearance.colors"),
	}
end

local function set_wrong_field(_)
	return {
		wrong = true,
	}
end

local function reader()
	return optionsutils:init("/var/test/config/valid")
end

function TestSettingValidOptionsWithCallablesAreReflectedInConfigTable()
	local function test()
		local font_size = 14
		local colors = "Batman"

		local config = configmanager:init(nil, reader):with(set_font_size):with(set_colors)
		print(luaunit.prettystr(config))

		config = config:configure()
		luaunit.assertEquals(config.font_size, font_size)
		luaunit.assertEquals(config.color_scheme, colors)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestSettingInvalidOptionsWithCallableAreNotReflectedInConfigTable()
	local function test()
		local font_size = 14
		local colors = "Batman"
		local config = configmanager:init(nil, reader):with(set_font_size):with(set_colors)
		local ok = pcall(config.with, set_wrong_field)
		print(luaunit.prettystr(config))

		config = config:configure()
		luaunit.assertFalse(ok)
		luaunit.assertEquals(config.font_size, font_size)
		luaunit.assertEquals(config.color_scheme, colors)
		luaunit.assertNil(config.wrong)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end
