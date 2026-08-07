-- ~/.config/hypr/config/theme.lua

local theme = {}

-------------------------------------------------
-- Borders
-------------------------------------------------

theme.border = {

    active = {

        "rgba(33ccffee)",

        "rgba(00ff99ee)",

    },

    inactive = "rgba(595959aa)",

}

-------------------------------------------------
-- Gaps
-------------------------------------------------

theme.gaps = {

    inner = 5,

    outer = 20,

}

-------------------------------------------------
-- Decoration
-------------------------------------------------

theme.rounding = 10

theme.border_size = 2

theme.opacity = {

    active = 1.0,

    inactive = 1.0,

}

return theme
