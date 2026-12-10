-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │  ■ ● ▲  ROAMSA · Hyprland config (Lua, Hyprland 0.57+)                    │
-- │  designed & built by K S Pankaj                                          │
-- │                                                                          │
-- │  Colours, gaps, border size and animation speed come from Roamsa Studio  │
-- │  (saved in theme.lua next to this file) and update live via              │
-- │  `hyprctl eval "Roamsa.apply{...}"`. Edit keybinds freely below.         │
-- ╰──────────────────────────────────────────────────────────────────────────╯

local QS       = "/opt/roamsa/bin/qs -c roamsa"
local terminal = "kitty"
local files    = "roamsa-files"       -- Roamsa Files (falls back to Nautilus)

-- call the shell (see shell/modules/Ipc.qml for every command)
local function roamsa(cmd)
    return hl.dsp.exec_cmd(QS .. " ipc call roamsa " .. cmd)
end

----------------------------------------------------------------------------
-- saved look from Studio
----------------------------------------------------------------------------
local defaults = {
    c1 = "E5322D", c2 = "F7C21B", c3 = "1E4FD6", c4 = "14A37F",
    ink = "121212", hero = "1E4FD6", dark = false,
    gaps = 10, border = 3, motion = "play",
}
-- read theme.lua directly (not with `require`): Hyprland watches required files
-- and would do a full reload on every Studio change
local function loadSaved()
    local okHome, home = pcall(function() return os.getenv("HOME") end)
    if okHome and home and loadfile then
        local chunk = loadfile(home .. "/.config/roamsa/hypr/theme.lua")
        if chunk then
            local ok, t = pcall(chunk)
            if ok and type(t) == "table" then return t end
        end
        return {}
    end
    local ok, t = pcall(require, "theme")
    return (ok and type(t) == "table") and t or {}
end
local saved = loadSaved()
for k, v in pairs(defaults) do
    if saved[k] == nil then saved[k] = v end
end

----------------------------------------------------------------------------
-- monitors & environment
----------------------------------------------------------------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland,x11")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Roamsa")
hl.env("XDG_SESSION_TYPE", "wayland")

----------------------------------------------------------------------------
-- the Roamsa look
----------------------------------------------------------------------------
hl.config({
    general = {
        layout = "dwindle",
        resize_on_border = true,
        allow_tearing = false,
    },
    decoration = {
        rounding = 0,                       -- Bauhaus windows are square
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        blur = { enabled = false },         -- no frosted glass, ever
        shadow = {                          -- a hard printed shadow
            enabled = true,
            sharp = true,
            range = 0,
            render_power = 1,
            offset = { 8, 8 },
        },
    },
    animations = { enabled = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
        },
    },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        animate_manual_resizes = true,
        focus_on_activate = true,
        middle_click_paste = true,
        allow_session_lock_restore = true,  -- a restarted shell can take the lock back
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
})

-- easing curves
hl.curve("roamsaPop",    { type = "bezier", points = { {0.34, 1.56}, {0.64, 1} } })
hl.curve("roamsaSnap",   { type = "bezier", points = { {0.2, 0.9},   {0.1, 1}  } })
hl.curve("roamsaCalm",   { type = "bezier", points = { {0.25, 0.1},  {0.25, 1} } })
hl.curve("linear",       { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("roamsaSpring", { type = "spring", mass = 1, stiffness = 210, damping = 15 })
hl.curve("roamsaRubber", { type = "spring", mass = 1, stiffness = 260, damping = 7 })
hl.curve("roamsaSoft",   { type = "spring", mass = 1, stiffness = 140, damping = 24 })

Roamsa = {}

-- calm · play · crazy
function Roamsa.motion(level)
    local k      = (level == "calm" and 1.5) or 1.0
    local pop    = (level == "calm" and "roamsaCalm") or "roamsaPop"
    local spring = (level == "crazy" and "roamsaRubber") or (level == "calm" and "roamsaSoft") or "roamsaSpring"
    hl.animation({ leaf = "global",           enabled = true, speed = 8 * k,   bezier = "default" })
    hl.animation({ leaf = "windowsIn",        enabled = true, speed = 4.5 * k, spring = spring, style = (level == "crazy" and "popin 20%") or "popin 60%" })
    hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.4 * k, bezier = "roamsaSnap", style = "popin 70%" })
    hl.animation({ leaf = "windowsMove",      enabled = true, speed = 4 * k,   spring = spring })
    hl.animation({ leaf = "border",           enabled = true, speed = 6 * k,   bezier = "roamsaSnap" })
    hl.animation({ leaf = "borderangle",      enabled = true, speed = 80,      bezier = "linear", style = "loop" })
    hl.animation({ leaf = "fade",             enabled = true, speed = 3 * k,   bezier = "roamsaSnap" })
    hl.animation({ leaf = "layersIn",         enabled = true, speed = 3.5 * k, bezier = pop, style = "slide" })
    hl.animation({ leaf = "layersOut",        enabled = true, speed = 2 * k,   bezier = "roamsaSnap", style = "fade" })
    hl.animation({ leaf = "workspaces",       enabled = true, speed = 4.5 * k, bezier = pop, style = (level == "crazy" and "slidefadevert 30%") or "slidefade 20%" })
    hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4 * k,   bezier = pop, style = "slidevert" })
end

-- colours + gaps + border + motion in one go (Studio calls this live)
function Roamsa.apply(t)
    hl.config({
        general = {
            gaps_in = math.max(0, math.floor(t.gaps / 2)),
            gaps_out = t.gaps,
            border_size = t.border,
            col = {
                -- the focused window gets a slowly rotating tri-colour border
                active_border   = { colors = { "rgb(" .. t.c1 .. ")", "rgb(" .. t.c2 .. ")", "rgb(" .. t.c3 .. ")" }, angle = 45 },
                inactive_border = "rgb(" .. t.ink .. ")",
            },
        },
        decoration = {
            shadow = {
                color          = "rgb(" .. t.ink .. ")",
                color_inactive = "rgba(" .. t.ink .. "aa)",
            },
        },
        misc = {
            background_color = t.dark and "rgb(0F1013)" or "rgb(F1EFEA)",
        },
    })
    Roamsa.motion(t.motion)
end

Roamsa.apply(saved)

----------------------------------------------------------------------------
-- shell layers: the QML animates the overlays itself; bar + dock slide in
----------------------------------------------------------------------------
hl.layer_rule({
    name = "roamsa-self-animated",
    match = { namespace = "^roamsa-(launcher|power|control|notifications|osd|wallpaper|widgets)$" },
    no_anim = true,
})
hl.layer_rule({
    name = "roamsa-slide-in",
    match = { namespace = "^roamsa-(bar|dock)$" },
    animation = "slide",
})

----------------------------------------------------------------------------
-- window rules
----------------------------------------------------------------------------
hl.window_rule({
    name = "roamsa-pulse",
    match = { title = "^Roamsa Pulse$" },
    float = true, center = true, size = "1240 800",
})
hl.window_rule({
    name = "roamsa-studio",
    match = { title = "^Roamsa Studio$" },
    float = true, center = true, size = "1100 780",
})
hl.window_rule({
    name = "float-small-dialogs",
    match = { class = "^(pavucontrol|nm-connection-editor|blueman-manager|org.gnome.Calculator|xdg-desktop-portal-gtk)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float = true, pin = true,
})
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

----------------------------------------------------------------------------
-- keyboard: Windows-style shortcuts + Super shortcuts
----------------------------------------------------------------------------
local M = "SUPER"

-- the shell
hl.bind(M .. " + SUPER_L",          roamsa("launcher"), { release = true, description = "Launcher (tap Super)" })
hl.bind(M .. " + SPACE",            roamsa("launcher"), { description = "Launcher" })
hl.bind(M .. " + A",                roamsa("control"),  { description = "Control centre" })
hl.bind(M .. " + N",                roamsa("control"),  { description = "Notifications" })
hl.bind(M .. " + ESCAPE",           roamsa("power"),    { description = "Power menu" })
hl.bind(M .. " + L",                roamsa("lock"),     { description = "Lock" })
hl.bind("CTRL + SHIFT + ESCAPE",    roamsa("pulse"),    { description = "Roamsa Pulse (task manager)" })
hl.bind(M .. " + I",                roamsa("studio"),   { description = "Roamsa Studio (settings)" })
hl.bind(M .. " + X",                roamsa("sentinel"), { description = "Sentinel AI console" })
hl.bind(M .. " + H",                roamsa("hud"),      { description = "Show / hide the OVERCLOCK HUD" })
hl.bind(M .. " + W",                roamsa("shuffle"),  { description = "Shuffle wallpaper art" })
hl.bind(M .. " + SHIFT + D",        roamsa("dark"),     { description = "Day / night" })

-- apps
hl.bind(M .. " + RETURN",           hl.dsp.exec_cmd(terminal), { description = "Terminal" })
hl.bind(M .. " + T",                hl.dsp.exec_cmd(terminal), { description = "Terminal" })
hl.bind(M .. " + E",                hl.dsp.exec_cmd(files),    { description = "Files" })
hl.bind(M .. " + B",                hl.dsp.exec_cmd("gtk-launch $(xdg-settings get default-web-browser)"), { description = "Browser" })

-- windows
hl.bind(M .. " + Q",                hl.dsp.window.close(),                    { description = "Close window" })
hl.bind("ALT + F4",                 hl.dsp.window.close(),                    { description = "Close window" })
hl.bind(M .. " + F",                hl.dsp.window.fullscreen(),               { description = "Fullscreen" })
hl.bind(M .. " + V",                hl.dsp.window.float({ action = "toggle" }), { description = "Float / tile" })
hl.bind(M .. " + P",                hl.dsp.window.pseudo(),                   { description = "Pseudo-tile" })
hl.bind(M .. " + J",                hl.dsp.layout("togglesplit"),             { description = "Flip split" })
hl.bind(M .. " + left",             hl.dsp.focus({ direction = "left" }))
hl.bind(M .. " + right",            hl.dsp.focus({ direction = "right" }))
hl.bind(M .. " + up",               hl.dsp.focus({ direction = "up" }))
hl.bind(M .. " + down",             hl.dsp.focus({ direction = "down" }))
hl.bind(M .. " + SHIFT + left",     hl.dsp.window.move({ direction = "left" }))
hl.bind(M .. " + SHIFT + right",    hl.dsp.window.move({ direction = "right" }))
hl.bind(M .. " + SHIFT + up",       hl.dsp.window.move({ direction = "up" }))
hl.bind(M .. " + SHIFT + down",     hl.dsp.window.move({ direction = "down" }))
hl.bind("ALT + TAB",                hl.dsp.window.cycle_next())
hl.bind(M .. " + mouse:272",        hl.dsp.window.drag(),   { mouse = true })
hl.bind(M .. " + mouse:273",        hl.dsp.window.resize(), { mouse = true })

-- workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind(M .. " + " .. key,             hl.dsp.focus({ workspace = i }))
    hl.bind(M .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end
hl.bind(M .. " + CTRL + right",     hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + CTRL + left",      hl.dsp.focus({ workspace = "e-1" }))
hl.bind(M .. " + mouse_down",       hl.dsp.focus({ workspace = "e+1" }))
hl.bind(M .. " + mouse_up",         hl.dsp.focus({ workspace = "e-1" }))
hl.bind(M .. " + S",                hl.dsp.workspace.toggle_special("scratch"), { description = "Scratchpad" })
hl.bind(M .. " + ALT + S",          hl.dsp.window.move({ workspace = "special:scratch" }))
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- screenshots (saved to ~/Pictures/Screenshots and copied)
hl.bind("PRINT",                    hl.dsp.exec_cmd("~/.local/bin/roamsa-shot full"),   { description = "Screenshot" })
hl.bind(M .. " + SHIFT + S",        hl.dsp.exec_cmd("~/.local/bin/roamsa-shot area"),   { description = "Screenshot an area" })

-- hardware keys go through the shell so the on-screen display shows up
hl.bind("XF86AudioRaiseVolume",     roamsa("volume 0.05"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",     roamsa("volume -0.05"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",            roamsa("mute"),         { locked = true })
hl.bind("XF86AudioMicMute",         roamsa("mic"),          { locked = true })
hl.bind("XF86MonBrightnessUp",      roamsa("brightness 0.05"),  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",    roamsa("brightness -0.05"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay",            roamsa("media toggle"),   { locked = true })
hl.bind("XF86AudioPause",           roamsa("media toggle"),   { locked = true })
hl.bind("XF86AudioNext",            roamsa("media next"),     { locked = true })
hl.bind("XF86AudioPrev",            roamsa("media previous"), { locked = true })

----------------------------------------------------------------------------
-- start-up
----------------------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd(QS)                                         -- the whole Roamsa shell
    hl.exec_cmd("/usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("~/.local/bin/roamsa-welcome")              -- first-login hello (runs once)
end)
