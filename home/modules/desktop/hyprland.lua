-- Hyprland configuration (Lua API, Hyprland 0.57+)

hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

local mainMod = "SUPER"
local terminal = "ghostty"
local menu = "pkill -x wofi || wofi --show drun,run --prompt 'Search...'"

hl.config({
  xwayland = {
    force_zero_scaling = true,
  },

  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,

    -- Tokyo Night vibrant gradient borders
    col = {
      active_border = {
        colors = { "rgba(7aa2f7ee)", "rgba(bb9af7ee)" },
        angle = 45,
      },
      inactive_border = "rgba(414868aa)",
    },

    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },

  decoration = {
    rounding = 10,
    rounding_power = 2,
    active_opacity = 1.0,
    inactive_opacity = 0.96,

    shadow = {
      enabled = true,
      range = 15,
      render_power = 3,
      color = "rgba(00000055)",
      offset = { 0, 2 },
    },

    blur = {
      enabled = true,
      size = 6,
      passes = 3,
      new_optimizations = true,
      xray = false,
      brightness = 0.85,
      noise = 0.01,
      vibrancy = 0.35,
      vibrancy_darkness = 0.35,
      popups = true,
      special = true,
    },
  },

  group = {
    col = {
      border_active = {
        colors = { "rgba(7aa2f7ee)", "rgba(bb9af7ee)" },
        angle = 45,
      },
      border_inactive = "rgba(414868aa)",
    },

    groupbar = {
      font_size = 11,
      font_family = "JetBrainsMono Nerd Font",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      text_color = "rgb(c0caf5)",
      text_color_inactive = "rgba(c0caf590)",
      col = {
        active = "rgba(7aa2f7b3)",
        inactive = "rgba(24283b80)",
      },
      height = 22,
      indicator_height = 2,
      indicator_gap = 5,
      gaps_in = 5,
      gaps_out = 0,
      gradients = true,
      gradient_rounding = 6,
    },
  },

  animations = {
    enabled = true,
  },

  dwindle = {
    preserve_split = true,
    force_split = 2,
  },

  master = {
    new_status = "master",
  },

  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    disable_scale_notification = true,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    allow_session_lock_restore = true,
    initial_workspace_tracking = 0,
  },

  binds = {
    hide_special_on_workspace_change = true,
  },

  cursor = {
    hide_on_key_press = true,
    warp_on_change_workspace = true,
  },

  input = {
    kb_layout = "us",
    follow_mouse = 1,
    sensitivity = 0,
    repeat_rate = 40,
    repeat_delay = 250,

    touchpad = {
      natural_scroll = true,
      tap_to_click = true,
      scroll_factor = 0.4,
    },
  },
})

-- Curves & Animations (snappier Omarchy 4.0 animation timings)
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve(
  "easeInOutCubic",
  { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } }
)
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 4.31, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 3.03, bezier = "easeOutQuint" })
hl.animation({
  leaf = "windowsIn",
  enabled = true,
  speed = 3.28,
  bezier = "easeOutQuint",
  style = "popin 87%",
})
hl.animation({
  leaf = "windowsOut",
  enabled = true,
  speed = 1.19,
  bezier = "linear",
  style = "popin 87%",
})
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.38, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.17, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.42, bezier = "quick" })
hl.animation({ leaf = "fadeSwitch", enabled = false })
hl.animation({ leaf = "layers", enabled = true, speed = 3.05, bezier = "easeOutQuint" })
hl.animation({
  leaf = "layersIn",
  enabled = true,
  speed = 3.2,
  bezier = "easeOutQuint",
  style = "fade",
})
hl.animation({
  leaf = "layersOut",
  enabled = true,
  speed = 1.2,
  bezier = "linear",
  style = "fade",
})
hl.animation({
  leaf = "fadeLayersIn",
  enabled = true,
  speed = 1.43,
  bezier = "almostLinear",
})
hl.animation({
  leaf = "fadeLayersOut",
  enabled = true,
  speed = 1.11,
  bezier = "almostLinear",
})
hl.animation({
  leaf = "workspaces",
  enabled = true,
  speed = 2.0,
  bezier = "easeOutQuint",
  style = "slide",
})
hl.animation({
  leaf = "specialWorkspace",
  enabled = true,
  speed = 2.4,
  bezier = "easeOutQuint",
  style = "slidevert",
})
hl.animation({ leaf = "monitorAdded", enabled = false })

-- Applications & Shell
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exit())

-- Window Management
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(
  mainMod .. " + F",
  hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })
)
hl.bind(
  mainMod .. " + M",
  hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })
)
hl.bind(
  mainMod .. " + ALT + F",
  hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })
)
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("hypr-window-pop"))
hl.bind(
  mainMod .. " + Backspace",
  hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" })
)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + Backslash", hl.dsp.layout("togglesplit"))

-- Groups / Tabs
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
hl.bind(mainMod .. " + ALT + G", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mainMod .. " + ALT + Tab", hl.dsp.group.next())
hl.bind(mainMod .. " + ALT + SHIFT + Tab", hl.dsp.group.prev())

-- Directional Focus, Move, Resize & Group Join (Vi-keys & Arrows)
local directions = {
  { keys = { "H", "Left" }, dir = "left", dx = -40, dy = 0 },
  { keys = { "L", "Right" }, dir = "right", dx = 40, dy = 0 },
  { keys = { "K", "Up" }, dir = "up", dx = 0, dy = -40 },
  { keys = { "J", "Down" }, dir = "down", dx = 0, dy = 40 },
}

for _, d in ipairs(directions) do
  for _, key in ipairs(d.keys) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = d.dir }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = d.dir }))
    hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.window.move({ into_group = d.dir }))
    hl.bind(
      mainMod .. " + CTRL + " .. key,
      hl.dsp.window.resize({ x = d.dx, y = d.dy, relative = true }),
      { repeating = true }
    )
  end
end

-- Cycle Windows (keep floating z-order consistent when cycling backwards)
hl.bind("ALT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.bring_to_top())
end)

hl.bind("ALT + SHIFT + Tab", function()
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom" }))
  hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
end)

-- Scratchpad (Special Workspace)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("magic"))
hl.bind(
  mainMod .. " + SHIFT + S",
  hl.dsp.window.move({ workspace = "special:magic", follow = false })
)
hl.bind(
  mainMod .. " + SHIFT + grave",
  hl.dsp.window.move({ workspace = "special:magic", follow = false })
)

-- Workspaces 1-9 (switch, move, move silently)
for i = 1, 9 do
  hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
  hl.bind(
    mainMod .. " + SHIFT + ALT + " .. i,
    hl.dsp.window.move({ workspace = i, follow = false })
  )
end

-- Fast Workspace Navigation
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Screenshot, Notifications & Utilities
hl.bind("Print", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("pkill hyprpicker || hyprpicker -a"))
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd("makoctl dismiss"))
hl.bind(mainMod .. " + SHIFT + comma", hl.dsp.exec_cmd("makoctl dismiss --all"))

hl.bind(mainMod .. " + CTRL + Z", function()
  local current = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = current + 1 } })
end)

hl.bind(mainMod .. " + CTRL + ALT + Z", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

-- Media & Hardware Keys (Locked / Non-repeating)
hl.bind(
  "XF86AudioMute",
  hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
  { locked = true }
)
hl.bind(
  "XF86AudioMicMute",
  hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
  { locked = true }
)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Volume & Brightness (Repeating & Locked)
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("swayosd-client --output-volume +5 --max-volume 150"),
  { repeating = true, locked = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("swayosd-client --output-volume -5"),
  { repeating = true, locked = true }
)
hl.bind(
  "XF86MonBrightnessUp",
  hl.dsp.exec_cmd("brightnessctl set +5%"),
  { repeating = true, locked = true }
)
hl.bind(
  "XF86MonBrightnessDown",
  hl.dsp.exec_cmd("brightnessctl set 5%-"),
  { repeating = true, locked = true }
)

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Layer Rules
hl.layer_rule({
  name = "blur-shell-layers",
  match = { namespace = "^(waybar|wofi|notifications|swayosd)$" },
  blur = true,
  ignore_alpha = 0.3,
})

hl.layer_rule({
  name = "slurp-no-anim",
  match = { namespace = "selection" },
  no_anim = true,
})

-- Window Rules
hl.window_rule({
  name = "suppress-maximize",
  match = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "xwayland-drag-fix",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

hl.window_rule({
  name = "jetbrains-focus-fix",
  match = { class = "^(jetbrains-.*)$" },
  no_follow_mouse = true,
})

hl.window_rule({
  name = "pip-overlay",
  match = { title = "(Picture.?in.?[Pp]icture)" },
  float = true,
  pin = true,
  size = "600 338",
  keep_aspect_ratio = true,
  border_size = 0,
  move = "(monitor_w-window_w-40) (monitor_h*0.04)",
})

hl.window_rule({
  name = "google-meet-pip",
  match = {
    class = "^(google-chrome|chromium-browser|Chromium)$",
    title = "^Meet - .+",
    float = true,
  },
  pin = true,
  size = "600 338",
  keep_aspect_ratio = true,
  border_size = 0,
  move = "(monitor_w-window_w-40) (monitor_h-window_h-40)",
})

hl.window_rule({
  name = "float-pavucontrol",
  match = { class = "^(org\\.pulseaudio\\.)?pavucontrol$" },
  float = true,
  center = true,
  size = "875 600",
})

hl.window_rule({
  name = "float-portal",
  match = { class = "xdg-desktop-portal-gtk" },
  float = true,
  center = true,
  size = "875 600",
})

hl.window_rule({
  name = "float-file-dialogs",
  match = { title = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Choose.*)$" },
  float = true,
  center = true,
  size = "875 600",
})

hl.window_rule({
  name = "moneydance-popup-x",
  match = {
    class = "^Moneydance",
    title = "^win",
    float = true,
  },
  no_initial_focus = true,
})

hl.window_rule({
  name = "moneydance-popup-wayland",
  match = {
    class = "^Moneydance",
    title = "^$",
    float = true,
  },
  no_initial_focus = true,
})
