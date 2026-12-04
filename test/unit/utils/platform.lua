--
-- FILE: test/unit/utils/platform.lua
-- PURPOSE: unit tests for the platform utilities offered in the wezterm configuration
--

local wezterm = require("wezterm")
local luaunit = require("luaunit")
local arrayasserts = require("assertions.arraymembership")
local platform = require("lua.utils.platform")
local mocksys = require("mocks.os")
local mockfs = require("mocks.fs")

function TestGetPathSeparator()
	local expected = { "/", "\\" }
	arrayasserts.assertInArray(platform.fs.pathsep(), expected)
end

function TestPathConcatentationWithOnePart()
	local parts = { "tmp" }
	local expected = "tmp"

	luaunit.assertEquals(platform.fs.joinpathparts(table.unpack(parts)), expected)
end

function TestPathConcatentationWithTwoParts()
	local parts = { "tmp", "test" }
	local expected = string.format("%s%s%s", parts[1], platform.fs.pathsep(), parts[2])

	luaunit.assertEquals(platform.fs.joinpathparts(table.unpack(parts)), expected)
end

function TestPathConcatentationWithManyParts()
	local parts = { "tmp", "test", "config.toml" }
	local sep = platform.fs.pathsep()
	local expected = string.format("%s%s%s%s%s", parts[1], sep, parts[2], sep, parts[3])

	luaunit.assertEquals(platform.fs.joinpathparts(table.unpack(parts)), expected)
end

function TestExpandSoloTildeToUserHomeDir()
	local path = "~"
	local expected = wezterm.home_dir

	luaunit.assertEquals(platform.fs.expanduser(path), expected)
end

function TestPathPrefixedWithTildeToStartWithUserHomeDir()
	local path = "~/config"
	local expected = wezterm.home_dir .. path:sub(2)

	luaunit.assertEquals(platform.fs.expanduser(path), expected)
end

function TestReadCompleteFileSuccessfully()
	local function test()
		local path = "/var/tmp/hello.txt"
		local expected_contents = "Hello, world!"

		local ok, contents_or_err = pcall(platform.fs.readall, path)

		luaunit.assertTrue(ok)
		luaunit.assertEquals(contents_or_err, expected_contents)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestReadNonexistentFile()
	local function test()
		local path = "/var/tmp/hello2.txt"

		luaunit.assertErrorMsgContains("No such file or directory", platform.fs.readall, path)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestReadExistingFileFailure()
	local function test()
		local path = "/var/tmp/cantreadme.txt"

		luaunit.assertErrorMsgContains("Permission denied", platform.fs.readall, path)
	end

	mockfs.mockopen(mockfs.testdisk, test)
end

function TestIsWindowsIsTrueIfTargetTripleHasWindows()
	local function test()
		luaunit.assertTrue(platform.os.is_win())
	end

	mocksys.mock_target_triple(mocksys.windows_example, test)
end

function TestIsWindowsIsFalseIfTargetTripleDoesNotHaveWindows()
	local function test()
		luaunit.assertFalse(platform.os.is_win())
	end

	mocksys.mock_target_triple(mocksys.linux_example, test)
end

function TestIsMacIsTrueIfTargetTripleHasApple()
	local function test()
		luaunit.assertTrue(platform.os.is_mac())
	end

	mocksys.mock_target_triple(mocksys.macos_example, test)
end

function TestIsMacIsFalseIfTargetTripleDoesNotHaveApple()
	local function test()
		luaunit.assertFalse(platform.os.is_mac())
	end

	mocksys.mock_target_triple(mocksys.windows_example, test)
end

function TestIsLinuxIsTrueIfTargetTripleHasLinux()
	local function test()
		luaunit.assertTrue(platform.os.is_linux())
	end

	mocksys.mock_target_triple(mocksys.linux_example, test)
end

function TestIsLinuxIsFalseIfTargetTripleDoesNotHaveLinux()
	local function test()
		luaunit.assertFalse(platform.os.is_linux())
	end

	mocksys.mock_target_triple(mocksys.windows_example, test)
end

function TestDarkModeDetectedByPlatformAppearance()
	local function test()
		luaunit.assertTrue(platform.theme.is_dark_mode())
		luaunit.assertFalse(platform.theme.is_light_mode())
	end

	mocksys.mock_window_appearance(mocksys.appearances.light_on_dark, test)
end

function TestLightModeDetectedByPlatformAppearance()
	local function test()
		luaunit.assertFalse(platform.theme.is_dark_mode())
		luaunit.assertTrue(platform.theme.is_light_mode())
	end

	mocksys.mock_window_appearance(mocksys.appearances.dark_on_light, test)
end
