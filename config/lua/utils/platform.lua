--
-- FILE: config/lua/utils/platform.lua
-- PURPOSE: utilities for managing platform differences in wezterm runtime environment

local wezterm = require("wezterm")
local os = require("os")

local M = {}

--- Returns a boolean value indicating whether the current OS running wezterm is windows
---@return boolean
local function is_win()
	return string.find(wezterm.target_triple, "windows") ~= nil
end

--- Returns a boolean value indicating whether the current OS running wezterm is macOS
---@return boolean
local function is_mac()
	return string.find(wezterm.target_triple, "apple") ~= nil
end

--- Returns a boolean value indicating whether the current OS running wezterm is Linux
---@return boolean
local function is_linux()
	return string.find(wezterm.target_triple, "linux") ~= nil
end

M.os = {
	is_win = is_win,
	is_mac = is_mac,
	is_linux = is_linux,
}

--- Returns a boolean value indicating whether the current OS theme is dark mode
---@return boolean
local function dark_theme_active()
	if wezterm.gui then
		return wezterm.gui.get_appearance():find("Dark") ~= nil
	end
	return true
end

--- Returns a boolean value indicating whether the current OS theme is light mode
---@return boolean
local function light_theme_active()
	if wezterm.gui then
		return wezterm.gui.get_appearance():find("Light") ~= nil
	end
	return false
end

M.theme = {
	is_dark_mode = dark_theme_active,
	is_light_mode = light_theme_active,
}

--- Returns the platform path separator
---@return string
local function get_path_separator()
	return package.config:sub(1, 1)
end

--- Returns the concatenated path components
---@param ... string the list of path components to be joined
---@return string
local function join_paths(...)
	local sep = get_path_separator()
	return table.concat({ ... }, sep)
end

--- Returns the given path with ~ or $HOME resolved to the full path
---@param path string the path with ~ of $HOME to resolve
---@return string
local function expand_user(path)
	local home = wezterm.home_dir or os.getenv("HOME")
	if home == nil then
		wezterm.log_error("home directory cannot be determined")
		error("expanduser: home directory is not defined")
	end

	if path == "~" or path:sub(1, 2) == "~/" then
		return home .. path:sub(2)
	end

	return (path:gsub("$HOME", function()
		return home
	end))
end

--- Returns the contents of the given file as a string
---@param path string the path of the file to read
---@return string
local function read_full_file(path)
	local file, open_err = io.open(path, "r")
	if not file then
		local err = string.format("[platform.fs.readall]: could not open file: %s", open_err)
		wezterm.log_error(err)
		error(err)
	end

	local contents, read_err = file:read("*a")
	file:close()
	if not contents then
		local err = string.format("[platform.fs.readall]: could not read file contents: %s", read_err)
		wezterm.log_error(err)
		error(err)
	end

	return contents
end

M.fs = {
	pathsep = get_path_separator,
	joinpathparts = join_paths,
	expanduser = expand_user,
	readall = read_full_file,
}

return M
