local luaunit = require("luaunit")

local function assertListCountainsValueExactTimes(l, v, expectedAppearances)
	local count = 0
	for _, e in ipairs(l) do
		if e == v then
			count = count + 1
		end
	end
	luaunit.assertEquals(expectedAppearances, count)
end

local tableutils = require("lua.utils.table")

function TestDeepIdxSingleLayer()
	local v = { a = 1, b = 2 }
	luaunit.assertEquals(tableutils.deep_idx(v, "a"), 1)
	luaunit.assertEquals(tableutils.deep_idx(v, "b"), 2)
end

function TestDeepIdxMultipleLayers()
	local v = {
		name = "Alice",
		address = {
			street_number = 123,
			street_name = "some street",
			city = "this city",
			country = "that country",
		},
	}
	luaunit.assertEquals(tableutils.deep_idx(v, "address.city"), "this city")
	luaunit.assertEquals(tableutils.deep_idx(v, "address.country"), "that country")
end

function TestDeepIdxFoundNilValue()
	local v = { a = 1, b = 2 }
	luaunit.assertNil(tableutils.deep_idx(v, "c"))
end

function TestDeepIndexFoundNilInnerValue()
	local v = {
		name = "Bob",
		address = {
			street_number = 456,
			street_name = "another road",
			city = "far far away city",
			country = "opposite side of the world land",
		},
	}
	luaunit.assertNil(tableutils.deep_idx(v, "address.zip_code"))
end

function TestWalkForStringsInTable()
	local event = {
		level = "debug",
		type = "view",
		ip = "253.4.31.92",
		data = {
			page = "/dolor/adipiscing",
			referrer = "facebook.com",
			duration = 6492,
		},
		metadata = {
			version = "3.3.9",
			env = "production",
			site = "facebook.com",
		},
	}

	local strings = tableutils.walk(event, function(v)
		return type(v) == "string"
	end)

	luaunit.assertEquals(#strings, 8)
	assertListCountainsValueExactTimes(strings, "facebook.com", 2)
end

function TestWalkForUniqueStringsInTable()
	local event = {
		level = "debug",
		type = "view",
		ip = "253.4.31.92",
		data = {
			page = "/dolor/adipiscing",
			referrer = "facebook.com",
			duration = 6492,
		},
		metadata = {
			version = "3.3.9",
			env = "production",
			site = "facebook.com",
		},
	}

	local strings = tableutils.walk(event, function(v)
		return type(v) == "string"
	end, nil, true, nil)

	luaunit.assertEquals(#strings, 7)
	assertListCountainsValueExactTimes(strings, "facebook.com", 1)
end

function TestWalkForStringsMatchingPatternInTable()
	local style = {
		border = {
			top = "#676869",
			left = "red",
			right = "red",
			bottom = "#676869",
		},
	}
	local pattern = "^#%x%x%x%x%x%x$"
	local strings = tableutils.walk(style, function(v)
		return type(v) == "string" and string.match(v, pattern) ~= nil
	end)
	luaunit.assertEquals(#strings, 2)
	for _, s in pairs(strings) do
		luaunit.assertStrMatches(s, pattern)
	end
end

function TestWalkForUniqueStringsMatchingPatternInTable()
	local style = {
		border = {
			top = "#676869",
			left = "red",
			right = "red",
			bottom = "#676869",
		},
	}
	local pattern = "^#%x%x%x%x%x%x$"
	local strings = tableutils.walk(style, function(v)
		return type(v) == "string" and string.match(v, pattern) ~= nil
	end, nil, true, nil)

	luaunit.assertEquals(#strings, 1)
	for _, s in pairs(strings) do
		luaunit.assertStrMatches(s, pattern)
	end
end

function TestWalkForNumbersInTableExceptNonNumericalSubvalues()
	local style = {
		font_size = 15,
		font_rules = {
			weight = "strong",
			italic = false,
		},
		font_shaping = {
			min_size = 12,
			max_size = 20,
		},
	}
	local numbers = tableutils.walk(style, function(v)
		return type(v) == "number"
	end)
	luaunit.assertEquals(#numbers, 3)
end

function TestWalkForNumbersInTableExceptExplicitlySkipped()
	local style = {
		font_size = 15,
		font_rules = {
			weight = "strong",
			italic = false,
		},
		font_shaping = {
			min_size = 12,
			max_size = 20,
		},
	}
	local numbers = tableutils.walk(style, function(v)
		return type(v) == "number"
	end, nil, false, { "font_shaping" })
	luaunit.assertEquals(#numbers, 1)
end

function TestWalkForNumbersInTableAfterSquaringThem()
	local style = {
		font_size = 15,
		font_rules = {
			weight = "strong",
			italic = false,
		},
		font_shaping = {
			min_size = 12,
			max_size = 20,
		},
	}
	local numbers = tableutils.walk(style, function(v)
		return type(v) == "number"
	end, function(x)
		return x * x
	end, false, { "font_shaping" })
	luaunit.assertEquals(#numbers, 1)
	luaunit.assertEquals(numbers[1], 15 * 15)
	luaunit.assertEquals(style.font_size, 15 * 15)
end

function TestMergeFlatTablesUniqueKeys()
	local a = {
		a = 1,
		b = 2,
	}
	local b = {
		c = 3,
		d = 4,
	}
	local dst = {}
	local expected = {
		a = 1,
		b = 2,
		c = 3,
		d = 4,
	}

	tableutils.merge(dst, a)
	luaunit.assertEquals(dst, a)

	tableutils.merge(dst, b)
	luaunit.assertEquals(dst, expected)
end

function TestMergeFlatTablesWithDuplicateKeysOverwritesExistingKeys()
	local a = {
		a = 1,
		b = 2,
	}
	local b = {
		b = 3,
		c = 4,
	}
	local dst = {}
	local expected = { a = 1, b = 3, c = 4 }

	tableutils.merge(dst, a)
	luaunit.assertEquals(dst, a)

	tableutils.merge(dst, b)
	luaunit.assertEquals(dst, expected)
end

function TestValidateValuePassesWithSimpleValueAndRule()
	local ok, err = tableutils.validate(5, { type = "number", required = true }, "intval")
	luaunit.assertTrue(ok)
	luaunit.assertNil(err)
end

function TestValidateValueFailsWithSimpleValueAndBrokenRule()
	local expected_err = { got = "intval had type string", expected = "intval should be of type number" }
	local ok, err = tableutils.validate("five", { type = "number", required = true }, "intval")
	luaunit.assertFalse(ok)
	luaunit.assertNotNil(err)
	luaunit.assertEquals(err, expected_err)
end

function TestValidateSimpleMapValuePassesWithSimpleValuesAndRules()
	local v = {
		name = "Alice",
		age = 25,
		settings = {
			theme = "dark mode",
			font_size = 20,
		},
	}
	local r = {
		type = "table",
		required = true,
		fields = {
			name = { type = "string", required = true },
			age = { type = "number", required = true },
			settings = {
				type = "table",
				required = false,
				fields = {
					theme = { type = "string", required = false },
					font_size = { type = "number", required = false },
				},
			},
		},
	}

	local ok, err = tableutils.validate(v, r, "user")
	luaunit.assertTrue(ok)
	luaunit.assertNil(err)
end

function TestValidateSimpleArrayValuePassesWithSimpleValuesAndRule()
	local v = {
		title = "Lorem ipsum dolor sit amet.",
		content = "Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas. Iaculis massa nisl malesuada lacinia integer nunc posuere. Ut hendrerit semper vel class aptent taciti sociosqu. Ad litora torquent per conubia nostra inceptos himenaeos.",
		tags = { "Lorem", "vitae", "semper" },
	}
	local r = {
		type = "table",
		required = true,
		fields = {
			title = { type = "string", required = true },
			content = { type = "string", required = false },
			tags = {
				type = "table",
				required = false,
				elements = { type = "string", required = false },
			},
		},
	}

	local ok, err = tableutils.validate(v, r, "post")
	luaunit.assertTrue(ok)
	luaunit.assertNil(err)
end

function TestValidateSimpleMapValueFailsWithSimpleValuesAndBrokenRule()
	local v = {
		name = "Alice",
		age = 25,
		settings = {
			theme = "dark mode",
			font_size = 20.5,
		},
	}
	local r = {
		type = "table",
		required = true,
		fields = {
			name = { type = "string", required = true },
			age = { type = "number", required = true },
			settings = {
				type = "table",
				required = false,
				fields = {
					theme = { type = "string", required = false },
					font_size = { type = "integer", required = false },
				},
			},
		},
	}

	local ok, err = tableutils.validate(v, r, "user")
	luaunit.assertFalse(ok)
	luaunit.assertNotNil(err)
	luaunit.assertEquals(err.got, "user.settings.font_size had type number")
	luaunit.assertEquals(err.expected, "user.settings.font_size should be of type integer")
end

function TestValidateSimpleArrayValueFailsWithSimpleValuesAndBrokenRule()
	local v = {
		title = "Lorem ipsum dolor sit amet.",
		content = "Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas. Iaculis massa nisl malesuada lacinia integer nunc posuere. Ut hendrerit semper vel class aptent taciti sociosqu. Ad litora torquent per conubia nostra inceptos himenaeos.",
		tags = { "Lorem", "vitae", "semper" },
	}
	local r = {
		type = "table",
		required = true,
		fields = {
			title = { type = "string", required = true },
			content = { type = "string", required = false },
			tags = {
				type = "table",
				required = false,
				elements = { type = "number", required = false },
			},
		},
	}

	local ok, err = tableutils.validate(v, r, "post")
	luaunit.assertFalse(ok)
	luaunit.assertNotNil(err)
	luaunit.assertEquals(err.got, "post.tags[1] had type string")
	luaunit.assertEquals(err.expected, "post.tags[1] should be of type number")
end
