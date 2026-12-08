--
-- FILE: test/unit/utils/math.lua
-- PURPOSE: unit tests for additional math utilities for the wezterm configuration
--

local luaunit = require("luaunit")
local mathutils = require("lua.utils.math")

function TestClampInBetweenRangeReturnsPreferredValue()
	local min = 5
	local preferred = 7
	local max = 10

	luaunit.assertEquals(mathutils.clamp(preferred, min, max), preferred)
end

function TestClampBelowRangeReturnsMinValue()
	local min = 5
	local preferred = 4
	local max = 10

	luaunit.assertEquals(mathutils.clamp(preferred, min, max), min)
end

function TestClampAboveRangeReturnsMaxvalue()
	local min = 5
	local preferred = 12
	local max = 10

	luaunit.assertEquals(mathutils.clamp(preferred, min, max), max)
end

function TestClampRealNonNegativeWithPositiveReturnsPreferredValue()
	local preferred = 50

	luaunit.assertEquals(mathutils.clamp_to_real_nonnegative(preferred), preferred)
end

function TestClampRealNonNegativeWithZeroReturnsPreferredValue()
	local preferred = 0

	luaunit.assertEquals(mathutils.clamp_to_real_nonnegative(preferred), preferred)
end

function TestClampRealNonNegativeWithNegativeReturnsZeroFloor()
	local preferred = -50

	luaunit.assertEquals(mathutils.clamp_to_real_nonnegative(preferred), 0)
end
