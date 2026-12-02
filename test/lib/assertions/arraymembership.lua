--
-- FILE: test/lib/assertions/arraymembership.lua
-- PURPOSE: additional assertions build on top of the ones provided by luaunit to assist with array membership assertions
--

local luaunit = require("luaunit")

local M = {}

--- Simple check for membership of a given value in the specified array
---@param v any the value to check for having membership
---@param arr any[] the array to check for membership
M.assertInArray = function(v, arr)
	local count = 0
	for _, e in ipairs(arr) do
		if v == e then
			count = count + 1
		end
	end

	luaunit.assertTrue(count > 0)
end

return M
