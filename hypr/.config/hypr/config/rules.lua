hl.workspace_rule({
	workspace = "w[tv1]",
	gaps_in = 0,
	gaps_out = 0,
	no_border = true,
	no_rounding = true,
})

-- Scratchpad inset. Replaces dwindle.special_scale_factor = 0.8, which 0.57
-- deprecated and turned into a no-op. Margins are ~0.8 on 2560x1440.
-- Declared after w[tv1] so its gaps_out wins on a single-window scratchpad.
hl.workspace_rule({
	workspace = "special:magic",
	gaps_out = { top = 72, right = 128, bottom = 72, left = 128 },
})

-- Claude usage report, opened by clicking the waybar module. Floating and
-- centred so it reads as a panel rather than reflowing the tiled layout.
-- Ghostty only honours --class when the value is a dotted app-id, and only
-- under --gtk-single-instance=false; otherwise the window inherits the class
-- of the already running instance. See the waybar package's claude-panel.sh.
hl.window_rule({
	name = "claude-panel",
	match = { class = "^(com\\.claude\\.panel)$" },

	float = true,
	size = { 620, 480 },
	center = true,
})

-- X11 menus are windows of their own, so blur fills their whole rectangle,
-- including the transparent shadow margin (visible box around Helium's menus).
-- Matched by xwayland, not class: X11 menus may have no class.
hl.window_rule({
	name = "xwayland-no-blur",
	match = { xwayland = true },

	no_blur = true,
})
