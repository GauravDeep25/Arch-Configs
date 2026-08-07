-- ~/.config/hypr/config/decoration.lua

hl.config({

    decoration = {

        ------------------
        -- Rounded Corners
        ------------------

        rounding = 10,
        rounding_power = 2,

        ------------------
        -- Opacity
        ------------------

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        ------------------
        -- Shadows
        ------------------

        shadow = {

            enabled = true,

            range = 4,

            render_power = 3,

            color = 0xee1a1a1a,

        },

        ------------------
        -- Blur
        ------------------

        blur = {

            enabled = true,

            size = 3,

            passes = 1,

            vibrancy = 0.1696,

        },
    },
})
