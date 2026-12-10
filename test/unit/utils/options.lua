--
-- FILE: test/unit/util/options.lua
-- PURPOSE: unit tests for option utilities for the wezterm configuration

local luaunit = require("luaunit")
local mockfs = require("mocks.fs")
local optutils = require("lua.utils.options")

function TestSinglePartValidOptions()
	local function test()
		local optdir = "/var/test/singlepartvalid"
		local ok, opts_or_err = pcall(function()
			return optutils:init(optdir)
		end)

		luaunit.assertTrue(ok)
		luaunit.assertIsTable(opts_or_err)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestMultiPartValidOptions()
	local function test()
		local optdir = "/var/test/multipartvalid"
		local ok, opts_or_err = pcall(function()
			return optutils:init(optdir)
		end)

		luaunit.assertTrue(ok)
		luaunit.assertIsTable(opts_or_err)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestSinglPartInvalidOptions()
	local function test()
		local optdir = "/var/test/singlepartinvalid"
		local err = "TOML decode error"
		luaunit.assertErrorMsgContains(err, optutils.init, optutils, optdir)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestMultiPartInvalidOptions()
	local function test()
		local optdir = "/var/test/multipartinvalid"
		local err = "TOML decode error"
		luaunit.assertErrorMsgContains(err, optutils.init, optutils, optdir)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end
