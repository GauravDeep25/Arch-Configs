-- ~/.config/hypr/config/helpers.lua

local vars = require("config.variables")

local M = {}

-------------------------------------------------
-- Bind Helpers
-------------------------------------------------

function M.bind(key, dispatcher, opts)
    hl.bind(vars.keys.mod .. " + " .. key, dispatcher, opts or {})
end

function M.bindShift(key, dispatcher, opts)
    hl.bind(vars.keys.mod .. " + SHIFT + " .. key, dispatcher, opts or {})
end

function M.bindCtrl(key, dispatcher, opts)
    hl.bind(vars.keys.mod .. " + CTRL + " .. key, dispatcher, opts or {})
end

function M.bindAlt(key, dispatcher, opts)
    hl.bind(vars.keys.mod .. " + ALT + " .. key, dispatcher, opts or {})
end

-------------------------------------------------
-- Execute Helpers
-------------------------------------------------

function M.exec(command)
    return hl.dsp.exec_cmd(command)
end

-------------------------------------------------
-- Notification Helper
-------------------------------------------------

function M.notify(title, message)

    return hl.dsp.exec_cmd(

        string.format(

            [[notify-send "%s" "%s"]],

            title,

            message

        )

    )

end

return M
