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
        ["col.active_border"] = "rgba(5B7BB8FF) rgba(b54c8dFF) 45deg",
        ["col.inactive_border"] = "rgba(595959CC)",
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
    { name = "1", monitor = "DP-1", default = true },
    { name = "2", monitor = "DP-1" },
    { name = "3", monitor = "DP-1" },
    { name = "4", monitor = "DP-1" },
    { name = "5", monitor = "DP-1" },
    { name = "6", monitor = "HDMI-A-1", default = true },
    { name = "7", monitor = "HDMI-A-1" },
    { name = "8", monitor = "HDMI-A-1" },
    { name = "9", monitor = "HDMI-A-1" },
    { name = "10", monitor = "HDMI-A-1" },
}

for _, ws in ipairs(workspaces) do
    hl.workspace(ws)
end

-- =========================================================================
-- KEYBINDINGS
-- =========================================================================
-- Applications
hl.bind(mod, "Return", hl.dsp.exec_cmd("wezterm"))

-- Window Management
hl.bind(mod .. " SHIFT", "K", hl.dsp.window.close)
hl.bind(mod, "F", function() hl.exec_cmd("hyprctl dispatch fullscreen") end)
hl.bind(mod, "Space", function() hl.exec_cmd("hyprctl dispatch togglefloating") end)
hl.bind(mod, "P", function() hl.exec_cmd("hyprctl dispatch pseudo") end)
hl.bind(mod, "O", function() hl.exec_cmd("hyprctl dispatch toggleopaque") end)

-- Workspaces & Movement
for i = 1, 9 do
    local key = tostring(i)
    hl.bind(mod, key, hl.dsp.focus({ workspace = key }))
    hl.bind(mod .. " SHIFT", key, function() hl.exec_cmd("hyprctl dispatch movetoworkspacesilent " .. key) end)
end

-- Fallback Arrow Navigation
hl.bind(mod, "right", function() hl.exec_cmd("hyprctl dispatch workspace e+1") end)
hl.bind(mod, "left", function() hl.exec_cmd("hyprctl dispatch workspace e-1") end)

-- Media Controls
hl.bind("", "XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bind("", "XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bind("", "XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))

-- Brightness Controls
hl.bind("", "XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"))
hl.bind("", "XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))

-- Lock Screen
hl.bind(mod, "L", hl.dsp.exec_cmd("loginctl lock-session"))

-- Screenshots
hl.bind(mod, "C", hl.dsp.exec_cmd("grimblast copy area"))

local screenshot_script = [[bash -c 'temp_file="/tmp/screenshot-$(date +%Y%m%d-%H%M%S).png"; if grimblast save area "$temp_file"; then imv "$temp_file" & imv_pid=$!; wait $imv_pid; filename=$(zenity --file-selection --save --filename="screenshot-$(date +%Y%m%d-%H%M%S).png" --file-filter="PNG files | *.png" --file-filter="All files | *" 2>/dev/null); if [ -n "$filename" ]; then mv "$temp_file" "$filename" && notify-send "Screenshot saved" "Saved to $filename"; else rm "$temp_file"; fi; fi']]
hl.bind(mod .. " SHIFT", "C", hl.dsp.exec_cmd(screenshot_script))

-- Caelestia Shell
hl.bind(mod, "N", function() hl.exec_cmd("hyprctl dispatch global caelestia:launcher") end)

local interrupt_btns = {
    "mouse:272", "mouse:273", "mouse:274", "mouse:275", "mouse:276", "mouse:277", "mouse_up", "mouse_down"
}
for _, btn in ipairs(interrupt_btns) do
    hl.bind(mod, btn, function() hl.exec_cmd("hyprctl dispatch global caelestia:launcherInterrupt") end)
end

-- Mouse Window Management
hl.bind(mod, "mouse:272", function() hl.exec_cmd("hyprctl dispatch movewindow") end)
hl.bind(mod, "mouse:273", function() hl.exec_cmd("hyprctl dispatch resizewindow") end)
