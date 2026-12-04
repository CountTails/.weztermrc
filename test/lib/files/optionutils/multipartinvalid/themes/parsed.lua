return {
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
