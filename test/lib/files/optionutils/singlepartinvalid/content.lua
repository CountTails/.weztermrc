return [===[
[typography]
base_font_size = 16.0
use_responsive_font_sizing = true
min_font_size_allowed = 12.0
max_font_size_allowed = 24.0
use_system_fonts_only = true
windows_font_dirs = ["C:\\Windows\\Fonts"]
macos_font_dirs = ["/System/Library/Fonts", "/Library/Fonts", "$HOME/Library/Fonts"]
linux_font_dirs = [
  "/usr/share/fonts",
  "/usr/local/share/fonts",
  "$HOME/.local/share/fonts",
  9000
]

[typography.font_book]
terminal = "CommitMono Nerd Font"
decorative = "Hurmit Nerd Font Mono"

[cursor]
glyph_style = "BlinkingBar"
blink_rate = 750
blink_ease_in_fn = "EaseIn"
blink_ease_out_fn = "Linear"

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
