-- ~/.config/hypr/config/rules.lua

-------------------------------------------------
-- Ignore Maximize
-------------------------------------------------

hl.window_rule({

    name = "suppress-maximize",

    match = {

        class = ".*",

    },

    suppress_event = "maximize",

})

-------------------------------------------------
-- XWayland Drag Fix
-------------------------------------------------

hl.window_rule({

    name = "fix-xwayland-drags",

    match = {

        class = "^$",

        title = "^$",

        xwayland = true,

        float = true,

        fullscreen = false,

        pin = false,

    },

    no_focus = true,

})

-------------------------------------------------
-- Hyprland Run
-------------------------------------------------

hl.window_rule({

    name = "move-hyprland-run",

    match = {

        class = "hyprland-run",

    },

    move = "20 monitor_h-120",

    float = true,

})
