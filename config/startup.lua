-- ~/.config/hypr/config/startup.lua

-------------------------------------------------
-- Startup Applications
-------------------------------------------------

local startup = {

    "waybar",
    "hyprpaper",
    "quickshell",

    -- "hypridle",
    -- "mako",

}

hl.on("hyprland.start", function()

    for _, app in ipairs(startup) do
        hl.exec_cmd(app)
    end

end)
