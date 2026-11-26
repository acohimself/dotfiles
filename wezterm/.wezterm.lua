local wezterm = require("wezterm")
local config = {}

-- config.enable_tab_bar = false
config.color_scheme = "Catppuccin Mocha"

-- Let left Option type layout characters ({ } [ ] | @ $ \ on Danish) instead of
-- acting as Alt/Meta. Right Option already does this by default.
config.send_composed_key_when_left_alt_is_pressed = true

return config
