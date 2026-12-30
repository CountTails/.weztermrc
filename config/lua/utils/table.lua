local M = {}

--- The identity function, used as a default for tranformation functions
---@param v any
---@return any
local function identity(v)
	return v
end

--- The nofilter function, used as a default for filter functions
---@param _ any
---@return boolean
local function nofilter(_)
	return true
end

--- Creates a lookup table of skipkeys mapping them to a boolean value from a list of strings keys to skip
---@param keys string[]
---@return table<string, boolean>
local function note_keys_to_skip(keys)
	local skip = {}
	for _, s in pairs(keys) do
		skip[s] = true
	end
	return skip
end

--- Indexes a given table recursively using key (which is a dot notation formatted string) until nil is returned or the key parts are exhausted
---@param tbl table <string|integer, any> the value to resolve a nested index for
---@param key string sequence of indexes separated by dots
---@return any
M.deep_idx = function(tbl, key)
	local v = tbl
	for idx in key:gmatch("([^%.]+)") do
		if type(v) ~= "table" then
			--- value is not index-able but we still have an index to try
			return nil
		end

		v = v[idx]
	end

	return v
end

--- Walks a given table and gathers the values that pass a given filter function
---@param val table the table to walk
---@param filter? fun(v: any): boolean the predicate that determines if the discovered value is included in the result set
---@param transform? fun(v: any): any the transformation function that modify discovered values
---@param unique? boolean switch to keep the result set unique
---@param skip? string[] list of keys to avoid recursively walking
---@return any[]
M.walk = function(val, filter, transform, unique, skip)
	---@type any[]
	local found = {}
	---@type table<any, boolean>
	local seen = {}
	---@type table<any, boolean>
	local visited = {}

	local filterfn = filter or nofilter
	local mutatefn = transform or identity
	local skipkeys = note_keys_to_skip(skip or {})

	--- Iterates through the given value, recursively
	---@param v any
	---@return string|number|boolean|nil
	local function iter(v)
		if filterfn(v) then
			if unique and seen[v] then
				return nil
			end
			seen[v] = true
			found[#found + 1] = mutatefn(v)
			return found[#found]
		end

		if type(v) ~= "table" or visited[v] then
			return nil
		end

		visited[v] = true

		for key, value in pairs(v) do
			if not skip or not skipkeys[key] then
				local newv = iter(value)
				if newv ~= nil then
					v[key] = newv
				end
			end
		end
		return v
	end

	iter(val)
	return found
end

--- Merges the given source table into one "super" table containing all keys from both tables (last assignment wins with duplicates)
---@param dst table the destination table to merge into
---@param src table the source table to merge from
M.merge = function(dst, src)
	for k, v in pairs(src) do
		if type(dst[k]) == "table" and type(v) == "table" then
			M.merge(dst[k], v)
		else
			dst[k] = v
		end
	end
end

---@alias ValidationRule {type:string, required:boolean, fields:{string:ValidationRule}, elements:ValidationRule}
---@alias ValidationError {got:string, expected:string}
--- Validates the structure of a given table as specified by a given schema
---@param value any the value to validate
---@param rule ValidationRule the rules for validation, expressed as a JSON-like schema object
---@param path string|nil the qualified name of the value being validated
---@return boolean ok
---@return ValidationError|nil err
M.validate = function(value, rule, path)
	local qname = path or "value"
	if type(value) ~= rule.type then
		return false,
			{
				got = string.format("%s had type %s", qname, type(value)),
				expected = string.format("%s should be of type %s", qname, rule.type),
			}
	end

	if rule.type == "table" then
		if rule.elements ~= nil then
			-- Treat table as an array and validate using element rule
			for idx, element in ipairs(value) do
				local ok, err = M.validate(element, rule.elements, qname .. string.format("[%d]", idx))
				if not ok then
					return false, err
				end
			end
		end
		if rule.fields ~= nil then
			-- Treat table as a map and validate using the field rules
			for key, fieldRule in pairs(rule.fields) do
				local fieldVal = value[key]
				local fieldPath = qname .. "." .. key

				if fieldVal == nil then
					if fieldRule.required then
						return false,
							{
								got = string.format("%s is nil", fieldPath),
								expected = string.format("%s is required", fieldPath),
							}
					end
				else
					local ok, err = M.validate(fieldVal, fieldRule, fieldPath)
					if not ok then
						return false, err
					end
				end
			end
		end
	end

	return true, nil
end

--- A set of common validation rules that are useful throughout the configuration
---@type table<string, ValidationRule>
M.commonrule = {
	required_number = { type = "number", required = true },
	optional_number = { type = "number", required = false },
	required_boolean = { type = "boolean", required = true },
	optional_boolean = { type = "boolean", required = false },
}

return M
