-- ~/.config/hypr/config/general.lua

hl.config({
    general = {

        ------------------
        -- Layout
        ------------------

        layout = "dwindle",

        ------------------
        -- Gaps
        ------------------

        gaps_in = 5,
        gaps_out = 20,

        ------------------
        -- Borders
        ------------------

        border_size = 2,

        col = {
            active_border = {
                colors = {
                    "rgba(33ccffee)",
                    "rgba(00ff99ee)"
                },
                angle = 45,
            },

            inactive_border = "rgba(595959aa)",
        },

        ------------------
        -- Behaviour
        ------------------

        resize_on_border = false,
        allow_tearing = false,
    },
})
