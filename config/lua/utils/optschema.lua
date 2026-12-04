--
-- FILE: config/lua/utils/optschema.lua
-- PURPOSE: defines the schema used for validating the options table

---@type ValidationRule
return {
	type = "table",
	required = true,
	fields = {
		typography = {
			type = "table",
			required = true,
			fields = {
				base_font_size = { type = "number", required = true },
				use_responsive_font_sizing = { type = "boolean", required = true },
				min_font_size_allowed = { type = "number", required = false },
				max_font_size_allowed = { type = "number", required = false },
				use_system_fonts_only = { type = "boolean", required = true },
				windows_font_dirs = {
					type = "table",
					required = true,
					elements = { type = "string", required = false },
				},
				macos_font_dirs = {
					type = "table",
					required = true,
					elements = { type = "string", required = false },
				},
				linux_font_dirs = {
					type = "table",
					required = true,
					elements = { type = "string", required = false },
				},
				font_book = {
					type = "table",
					required = true,
					fields = {
						terminal = { type = "string", required = true },
						decorative = { type = "string", required = false },
					},
				},
			},
		},
		cursor = {
			type = "table",
			required = true,
			fields = {
				glyph_style = { type = "string", required = false },
				blink_rate = { type = "number", required = false },
				blink_ease_in_fn = { type = "string", required = false },
				blink_ease_out_fn = { type = "string", required = false },
			},
		},
		themes = {
			type = "table",
			required = true,
			fields = {
				initcolorsmethod = { type = "string", required = true },
				initcolorsidx = { type = "number", required = true },
				schemes = {
					type = "table",
					required = false,
					elements = {
						type = "table",
						required = true,
						fields = {
							label = { type = "string", required = true },
							variants = {
								type = "table",
								required = true,
								fields = {
									light = { type = "string", required = true },
									dark = { type = "string", required = true },
								},
							},
							extras = {
								type = "table",
								required = true,
								fields = {
									command_palette_bg_color = { type = "string", required = false },
									border_color = { type = "string", required = false },
								},
							},
						},
					},
				},
			},
		},
	},
}
