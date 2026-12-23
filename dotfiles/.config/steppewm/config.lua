-- ============================================================================
-- 1. THEME & APPEARANCE (Chicago95 / Vista / Win7)
-- ============================================================================
-- Run `icewm2steppewm.py --all` to convert IceWM themes into ~/.local/share/steppewm/themes/
-- Swap this string anytime to switch between your Win95, Vista, or Win7 themes:
theme = "Chicago95"

-- Taskbar settings (check default config.lua for exact key names)
bar_position = "bottom"
taskbar_all_workspaces = false

-- ============================================================================
-- 2. AUTOSTART
-- ============================================================================
-- Launches xwayland-satellite, dunst, polkit-gnome, pcmanfm-qt --desktop, & wlr-randr CRT mode
autostart = {
    os.getenv("HOME") .. "/.config/steppewm/autostart.sh",
}

-- ============================================================================
-- 3. KEYBINDINGS
-- ============================================================================
-- Note: Keep Mod1+F1 through Mod1+F4 UNBOUND here so apps keep their native Alt+F1..F4 behavior!
-- Use Super (Mod4) + 1..4 for workspace switching instead.

keys = {
    -- Core Window & Launcher Binds
    { mod = { "Super", "Shift" }, key = "q", action = "close" },
    { mod = { "Super" },          key = "d", spawn  = "rofi -show drun" },
    { mod = { "Super" },          key = "Return", spawn = "alacritty" },
    { mod = { "Super" },          key = "l", spawn  = "swaylock -f -c 008080" },

    -- Alt+Tab & Shift+Alt+Tab Window Switching
    { mod = { "Alt" },            key = "Tab", action = "focus_next" },
    { mod = { "Alt", "Shift" },   key = "Tab", action = "focus_prev" },

    -- Workspaces (Super + 1..4 instead of Alt + F1..F4)
    { mod = { "Super" }, key = "1", workspace = 1 },
    { mod = { "Super" }, key = "2", workspace = 2 },
    { mod = { "Super" }, key = "3", workspace = 3 },
    { mod = { "Super" }, key = "4", workspace = 4 },

    -- Volume Keys (PipeWire / wpctl)
    { mod = {}, key = "XF86AudioRaiseVolume", spawn = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+" },
    { mod = {}, key = "XF86AudioLowerVolume", spawn = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-" },
    { mod = {}, key = "XF86AudioMute",        spawn = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" },

    -- Dedicated Keyboard Shortcut Keys
    { mod = {}, key = "XF86Mail",       spawn = "thunderbird" },
    { mod = {}, key = "XF86HomePage",   spawn = "firefox" },
    { mod = {}, key = "XF86Calculator", spawn = "galculator" },
    { mod = {}, key = "XF86Tools",      spawn = "pcmanfm-qt" },
    { mod = {}, key = "XF86MyComputer", spawn = "pcmanfm-qt" },
}
