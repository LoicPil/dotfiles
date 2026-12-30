-- ==================================================
--  KoolDots (2026)
--  Project URL: https://github.com/LinuxBeginnings
--  License: GNU GPLv3
--  SPDX-License-Identifier: GPL-3.0-or-later
-- ==================================================
-- User settings overrides template.
-- Add your personal hl.config(...) values here.

-- Example:
-- hl.config({
--   general = {
--     gaps_in = 4,
--     gaps_out = 8,
--     border_size = 1,
--   },
-- })
--

-- Disable cursor being centered when swap workspaces
--
-- hl.config({
-- 	cursor = {
-- 		no_warps = true,
-- 		warp_on_change_workspace = 0,
-- 	},
-- })
hl.config({
	input = {
    kb_layout = "be",
    kb_variant = "iso-alternate",
    kb_model = "pc105",
		kb_options = "grp:alt_shift_toggle",
		resolve_binds_by_sym = true,
	},
})

-- kooldots-patch: fullscreen-delay-block
-- Fullscreen video blanks the screen for a few seconds (2K and above).
-- Added by patches/95-fullscreen-delay-block.sh for installs that predate it.
--
-- Opening a video fullscreen could leave the display blank for several seconds
-- while it renegotiated its picture mode. Hyprland asks the display to do that
-- in two ways: it reports what is on screen, which lets the monitor switch its
-- own profile, and it switches into HDR mode when a fullscreen app is HDR.
--
-- Both options below turn one of those off. Each costs a feature, which is why
-- the block ships commented out: nothing changes until you uncomment it.
--
--   render.send_content_type = false   stops the monitor profile autoswitch
--   render.cm_auto_hdr       = 0       stops automatic HDR switching
--
-- On an HDR display, `cm_auto_hdr` is the one worth keeping. Set only
-- `send_content_type` first: it is the narrower of the two, because it stops the
-- profile switch without giving up HDR mode.
--
-- `render.direct_scanout` and `misc.vrr` are already 0 by default, so there is
-- nothing to set for them here.
--
-- Run scripts/Toggle-FullScreen-delay.sh to switch it on: it uncomments the
-- block below and reloads Hyprland. `--disable` comments it back out, which is
-- what to run after a hardware change such as a new HDR display.
--
-- The block between the sentinels is managed by that script and is rewritten on
-- every run; the sentinels are only there so it can find the block again. Edit
-- the block by hand instead if you prefer.
--
-- kooldots: fullscreen-delay begin
-- hl.config({
--   render = {
--     send_content_type = false,
--     cm_auto_hdr = 0,
--   },
-- })
-- kooldots: fullscreen-delay end
