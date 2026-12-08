--
-- FILE: config/lua/utils/math.lua
-- PURPOSE: extra math functions useful for the wezterm configuration
--

local M = {}

--- Ensures that value falls between a minimum and a maximum, inclusively
---@param val number the value to clamp
---@param min number the minimum value allowed
---@param max number the maximum value allowed
---@return number
M.clamp = function(val, min, max)
	return math.max(min, math.min(max, val))
end

--- Ensure that a value is greater than or equal to 0
---@param val number the value to keep non-negative
---@return number
M.clamp_to_real_nonnegative = function(val)
	return math.max(0, val)
end

return M
