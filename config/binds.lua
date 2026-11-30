-- ~/.config/hypr/config/binds.lua

local vars = require("config.variables")

-------------------------------------------------
-- Helper
-------------------------------------------------

local MOD = vars.keys.mod

local function bind(key, dispatcher, opts)
    opts = opts or {}
    hl.bind(MOD .. " + " .. key, dispatcher, opts)
end

local function bindShift(key, dispatcher, opts)
    opts = opts or {}
    hl.bind(MOD .. " + SHIFT + " .. key, dispatcher, opts)
end

-------------------------------------------------
-- Applications
-------------------------------------------------

bind("Q", hl.dsp.exec_cmd(vars.apps.terminal))
bind("F",      hl.dsp.exec_cmd(vars.apps.browser))      -- Firefox
bind("E",      hl.dsp.exec_cmd(vars.apps.filemanager))
bind("R",      hl.dsp.exec_cmd(vars.apps.launcher))

-------------------------------------------------
-- Window Management
-------------------------------------------------

bind("X", hl.dsp.window.close())
bind("V", hl.dsp.window.float({ action = "toggle" }))
bind("P", hl.dsp.window.pseudo())
bind("J", hl.dsp.layout("togglesplit"))

bind("M",
   	
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"
    )
)

-------------------------------------------------
-- Focus
-------------------------------------------------

local directions = {
    left = "left",
    right = "right",
    up = "up",
    down = "down",
}

for key, dir in pairs(directions) do
    bind(key, hl.dsp.focus({ direction = dir }))
end

-------------------------------------------------
-- Workspaces
-------------------------------------------------

for i = 1, 10 do
    local key = tostring(i % 10)

    bind(
        key,
        hl.dsp.focus({ workspace = i })
    )

    bindShift(
        key,
        hl.dsp.window.move({ workspace = i })
    )
end

-------------------------------------------------
-- Special Workspace
-------------------------------------------------

bind("S", hl.dsp.workspace.toggle_special("magic"))

bindShift(
    "S",
    hl.dsp.window.move({ workspace = "special:magic" })
)

-------------------------------------------------
-- Mouse
-------------------------------------------------

hl.bind(
    MOD .. " + mouse_down",
    hl.dsp.focus({ workspace = "e+1" })
)

hl.bind(
    MOD .. " + mouse_up",
    hl.dsp.focus({ workspace = "e-1" })
)

hl.bind(
    MOD .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind(
    MOD .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)
