--
-- FILE: test/lib/mocks/fs.lua
-- PURPOSE: mocking a virtual filestyem and its operations for unit testing the wezterm configuration
--

---@class MockFile
---@field private data string
local MockFile = {}
MockFile.__index = MockFile

--- Constructs a mock file instance with the provided contents to read from
---@param contents string
---@return MockFile
function MockFile:new(contents)
	return setmetatable({ data = contents }, self)
end

--- Mocks File:read()
---@param mode '*a'|'*n'|'*l'|'*L'
---@return string
function MockFile:read(mode)
	if mode ~= "*a" then
		error(string.format("this mock does not support reading in %q mode", mode))
	end
	return self.data
end

--- Mocks File:close()
---@return boolean
function MockFile:close()
	return true
end

---@class VirtualFile
---@field raw string the raw file contents
---@field toml table? the lua table reflecting decoded raw contents (if applicable)
---@field err string? the error message to send when attempting to read
local VirtualFile = {}
VirtualFile.__index = VirtualFile

--- Construacts a virtual file with the given contents and parsed value (if applicable)
---@param contents string the files raw contents
---@param parsed table? the parsed toml value (if applicable)
---@param err string? the error message to report as a read failure
---@return VirtualFile
function VirtualFile:new(contents, parsed, err)
	return setmetatable({ raw = contents, toml = parsed, err = err }, self)
end

--- Mocks a read-only file systems where paths map to virtual files
local mock_filesystem = {
	["/var/tmp/hello.txt"] = VirtualFile:new(require("files.platformutils.readall.hello.contents")),
	["/var/tmp/cantreadme.txt"] = VirtualFile:new(
		require("files.platformutils.readall.hello.contents"),
		nil,
		"Permission denied"
	),
	["/var/test/singlepartvalid/options.toml"] = VirtualFile:new(
		require("files.optionutils.singlepartvalid.content"),
		require("files.optionutils.singlepartvalid.parsed"),
		nil
	),
	["/var/test/singlepartinvalid/options.toml"] = VirtualFile:new(
		require("files.optionutils.singlepartinvalid.content"),
		nil,
		nil
	),
	["/var/test/multipartvalid/themes.toml"] = VirtualFile:new(
		require("files.optionutils.multipartvalid.themes.content"),
		require("files.optionutils.multipartvalid.themes.parsed"),
		nil
	),
	["/var/test/multipartvalid/cursor.toml"] = VirtualFile:new(
		require("files.optionutils.multipartvalid.cursor.content"),
		require("files.optionutils.multipartvalid.cursor.parsed"),
		nil
	),
	["/var/test/multipartvalid/typography.toml"] = VirtualFile:new(
		require("files.optionutils.multipartvalid.typography.content"),
		require("files.optionutils.multipartvalid.typography.parsed"),
		nil
	),
	["/var/test/multipartinvalid/themes.toml"] = VirtualFile:new(
		require("files.optionutils.multipartinvalid.themes.content"),
		require("files.optionutils.multipartinvalid.themes.parsed"),
		nil
	),
	["/var/test/multipartinvalid/cursor.toml"] = VirtualFile:new(
		require("files.optionutils.multipartinvalid.cursor.content"),
		require("files.optionutils.multipartinvalid.cursor.parsed"),
		nil
	),
	["/var/test/multipartinvalid/typography.toml"] = VirtualFile:new(
		require("files.optionutils.multipartinvalid.typography.content"),
		nil,
		nil
	),
	["/var/test/config/valid/options.toml"] = VirtualFile:new(
		require("files.configutils.validoptions.content"),
		require("files.configutils.validoptions.parsed"),
		nil
	),
}

--- Temporarily mocks the `io.open` function to simulate file operations without requiring real disk operations
---@param tmpdisk table<string, VirtualFile> the mock file system that io functions will operate on
---@param callback function the code to execute with the mock filesystem in effect
local function mock_open(tmpdisk, callback, ...)
	local original = io.open
	local args = { ... }

	--#region mocked io.open
	io.open = function(filename, mode)
		if tmpdisk[filename] == nil then
			return nil, "No such file or directory (os error 2)"
		end
		if mode ~= "r" then
			return nil, string.format("this mock does not support opening in %q mode", mode)
		end
		if tmpdisk[filename].err ~= nil then
			return nil, tmpdisk[filename].err
		end
		return MockFile:new(tmpdisk[filename].raw), nil
	end

	local ok, err = pcall(function()
		callback(table.unpack(args))
	end)
	--#endregion mocked io.open
	io.open = original
	if not ok or err ~= nil then
		print(err)
		error(err)
	end
end

return {
	mockopen = mock_open,
	testdisk = mock_filesystem,
}
