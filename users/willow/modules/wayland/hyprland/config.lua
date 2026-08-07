-- =========================================================================
-- VARIABLES & ENVIRONMENT
-- =========================================================================
local mod = "SUPER"

hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("WLR_DRM_NO_ATOMIC", "1")

-- =========================================================================
-- CORE SETTINGS
-- =========================================================================
hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
    },
    general = {
        gaps_in = 1,
        gaps_out = 1,
        border_size = 6,
        layout = "dwindle",
        resize_on_border = true,
        extend_border_grab_area = 15,
        hover_icon_on_border = true,
    },
    decoration = {
        rounding = 0,
    },
    animations = {
        enabled = true,
        bezier = { "myBezier, 0.05, 0.9, 1, 1.1" },
        animation = {
            "windows, 1, 7, myBezier",
            "windowsOut, 1, 7, default, popin 80%",
            "fade, 1, 7, default",
            "workspaces, 1, 6, default",
            "border, 1, 10, default",
            "borderangle, 1, 8, default",
        },
    },
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_on_top = true,
    }
})

-- =========================================================================
-- MONITORS & WORKSPACES
-- =========================================================================
hl.monitor({ output = "DP-1", mode = "2560x1440@120", position = "0x0", scale = "1" })
hl.monitor({ output = "DP-2", mode = "1920x1080@60", position = "2560x0", scale = "1" })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })

local workspaces = {
    { workspace = "1", monitor = "DP-1", default = true },
    { workspace = "2", monitor = "DP-1" },
    { workspace = "3", monitor = "DP-1" },
    { workspace = "4", monitor = "DP-1" },
    { workspace = "5", monitor = "DP-1" },
    { workspace = "6", monitor = "HDMI-A-1", default = true },
    { workspace = "7", monitor = "HDMI-A-1" },
    { workspace = "8", monitor = "HDMI-A-1" },
    { workspace = "9", monitor = "HDMI-A-1" },
    { workspace = "10", monitor = "HDMI-A-1" },
}

for _, workspace in ipairs(workspaces) do
    hl.workspace_rule(workspace)
end

-- =========================================================================
-- KEYBINDINGS
-- =========================================================================
-- Applications
hl.bind(mod .. " + Return", hl.dsp.exec_cmd("wezterm"))

-- Window Management
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + Space", hl.dsp.window.float())

-- Workspaces & Movement
for i = 1, 9 do
    local key = tostring(i)
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = key }))
    hl.bind(mod .. " +  SHIFT + " .. key, function() hl.exec_cmd("hyprctl dispatch movetoworkspacesilent " .. key) end)
end

-- Lock Screen
hl.bind(mod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))

-- Screenshots
hl.bind(mod .. " + C", hl.dsp.exec_cmd("grimblast copy area"))

local screenshot_script = [[bash -c 'temp_file="/tmp/screenshot-$(date +%Y%m%d-%H%M%S).png"; if grimblast save area "$temp_file"; then imv "$temp_file" & imv_pid=$!; wait $imv_pid; filename=$(zenity --file-selection --save --filename="screenshot-$(date +%Y%m%d-%H%M%S).png" --file-filter="PNG files | *.png" --file-filter="All files | *" 2>/dev/null); if [ -n "$filename" ]; then mv "$temp_file" "$filename" && notify-send "Screenshot saved" "Saved to $filename"; else rm "$temp_file"; fi; fi']]
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd(screenshot_script))

-- Caelestia Shell
hl.bind(mod .. " + N", hl.dsp.exec_cmd("caelestia shell drawers toggle launcher"))

-- Mouse Window Management
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), {mouse = true})
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), {mouse = true})
