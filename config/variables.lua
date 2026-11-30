-- ~/.config/hypr/modules/variables.lua

local M = {}

------------------------
-- Applications
------------------------

M.apps = {
    terminal = "kitty",
    browser = "firefox",
    filemanager = "nautilus",
    launcher = "hyprlauncher",
}

------------------------
-- Modifier Keys
------------------------

M.keys = {
    mod = "SUPER",
}

------------------------
-- Cursor
------------------------

M.cursor = {
    size = 24,
}

return M
