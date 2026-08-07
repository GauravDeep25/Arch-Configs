-- ~/.config/hypr/modules/environment.lua

local vars = require("config.variables")

-------------------------------------------------
-- Cursor
-------------------------------------------------

hl.env("XCURSOR_SIZE", tostring(vars.cursor.size))
hl.env("HYPRCURSOR_SIZE", tostring(vars.cursor.size))

-------------------------------------------------
-- NVIDIA / Hyprland
-------------------------------------------------

-- Fix disappearing cursor on some NVIDIA systems
hl.env("AQ_NO_HARDWARE_CURSORS", "1")

-- Recommended for NVIDIA
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GL_VRR_ALLOWED", "1")
