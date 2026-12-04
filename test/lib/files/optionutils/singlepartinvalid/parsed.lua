return {
	typography = {
		base_font_size = 16,
		use_responsive_font_sizing = true,
		min_font_size_allowed = 12,
		max_font_size_allowed = 24,
		use_system_fonts_only = true,
		windows_font_dirs = { "C:\\Windows\\Fonts" },
		macos_font_dirs = { "/System/Library/Fonts", "/Library/Fonts", "$HOME/Library/Fonts" },
		linux_font_dirs = {
			"/usr/share/fonts",
			"/usr/local/share/fonts",
			"$HOME/.local/share/fonts",
			9000,
		},
		font_book = {
			terminal = "CommitMono Nerd Font",
			decorative = "Hurmit Nerd Font Mono",
		},
	},
	cursor = {
		glyph_style = "BlinkingBar",
		blink_rate = 750,
		blink_ease_in_fn = "EaseIn",
		blink_ease_out_fn = "Linear",
	},
	themes = {
		initcolorsmethod = "index",
		initcolorsidx = 1,
		schemes = {
			{
				label = "Cattpuccin",
				variants = { light = "Catppuccin Latte", dark = "Catppuccin Mocha" },
				extras = { command_palette_bg_color = "scheme:background", border_color = "scheme:tab_bar.background" },
			},
			{
				label = "My Base 16 custom",
				variants = {
					light = "custom/colors/base16-test-light.yaml",
					dark = "custom/colors/base16-test-dark.yaml",
				},
				extras = {},
			},
		},
	},
}
