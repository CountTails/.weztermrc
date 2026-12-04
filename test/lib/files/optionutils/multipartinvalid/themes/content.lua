return [===[
[themes]
initcolorsmethod = "index"
initcolorsidx = 1

[[schemes]]
label = "Catppuccin"
# Allows for toggleable light/dark themes (setting both to the same source avoids theme toggling)
variants = { light = "Catppuccin Latte", dark = "Catppuccin Mocha" }
# Extras allows for other color components to be defined and utilized elsewhere (instead of raw colors)
extras = { command_palette_bg_color = "scheme:background", border_color = "scheme:tab_bar.background" }

[[schemes]]
label = "My Base 16 Custom"
variants = { light = "custom/colors/base16-test-light.yaml", dark = "custom/colors/base16-test-dark.yaml" }
extras = {}
]===]
