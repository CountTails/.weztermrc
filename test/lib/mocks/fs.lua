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
local VirtualFile = {}
VirtualFile.__index = VirtualFile

--- Construacts a virtual file with the given contents and parsed value (if applicable)
---@param contents string the files raw contents
---@param parsed table? the parsed toml value (if applicable)
---@return VirtualFile
function VirtualFile:new(contents, parsed)
	return setmetatable({ raw = contents, toml = parsed }, self)
end

--- Mocks a read-only file systems where paths map to virtual files
local mock_filesystem = {
	["/tmp/bad.toml"] = VirtualFile:new("Badly formatted"),
}

--- Mocks the `io.open` function to avoid the filesystem
---@param filename string path to the file to the open (index to the `files` table)
---@param mode string the mode to open the "file" in
---@return MockFile|nil
---@return string|nil
local function mock_open(filename, mode)
	if mock_filesystem[filename] == nil then
		return nil, "No such file or directory (os error 2)"
	end
	if mode ~= "r" then
		return nil, string.format("this mock does not support opening in %q mode", mode)
	end
	return MockFile:new(mock_filesystem[filename].raw), nil
end

return {
	mockopen = mock_open,
	testdisk = mock_filesystem,
}
