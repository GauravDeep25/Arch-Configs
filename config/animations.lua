-- ~/.config/hypr/config/animations.lua

------------------------------------------------
-- Enable animations
------------------------------------------------

hl.config({

    animations = {
        enabled = true,
    }

})

------------------------------------------------
-- Curves
------------------------------------------------

hl.curve("easeOutQuint",
{
    type = "bezier",
    points = {
        {0.23,1},
        {0.32,1}
    }
})

hl.curve("easeInOutCubic",
{
    type = "bezier",
    points = {
        {0.65,0.05},
        {0.36,1}
    }
})

hl.curve("linear",
{
    type = "bezier",
    points = {
        {0,0},
        {1,1}
    }
})

hl.curve("almostLinear",
{
    type = "bezier",
    points = {
        {0.5,0.5},
        {0.75,1}
    }
})

hl.curve("quick",
{
    type = "bezier",
    points = {
        {0.15,0},
        {0.1,1}
    }
})

hl.curve("easy",
{
    type = "spring",

    mass = 1,

    stiffness = 238.1191,

    dampening = 24.21279333,
})

------------------------------------------------
-- Animation Rules
------------------------------------------------

local animations = {

    { "global",        true, 10,   "default"          },
    { "border",        true, 5.39, "easeOutQuint"     },
    { "fade",          true, 3.03, "quick"            },
    { "fadeIn",        true, 1.73, "almostLinear"     },
    { "fadeOut",       true, 1.46, "almostLinear"     },
    { "layers",        true, 3.81, "easeOutQuint"     },
    { "fadeLayersIn",  true, 1.79, "almostLinear"     },
    { "fadeLayersOut", true, 1.39, "almostLinear"     },
    { "workspaces",    true, 1.94, "almostLinear"     },
    { "workspacesIn",  true, 1.21, "almostLinear"     },
    { "workspacesOut", true, 1.94, "almostLinear"     },
    { "zoomFactor",    true, 7,    "quick"            },

}

for _, anim in ipairs(animations) do

    hl.animation({

        leaf = anim[1],

        enabled = anim[2],

        speed = anim[3],

        bezier = anim[4],

    })

end

------------------------------------------------
-- Special animations
------------------------------------------------

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4.79,
    spring = "easy",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4.1,
    spring = "easy",
    style = "popin 87%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 1.49,
    bezier = "linear",
    style = "popin 87%",
})

hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 4,
    bezier = "easeOutQuint",
    style = "fade",
})

hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 1.5,
    bezier = "linear",
    style = "fade",
})
