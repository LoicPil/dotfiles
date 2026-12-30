-- ==================================================
--  KoolDots (2026)
--  Project URL: https://github.com/LinuxBeginnings
--  License: GNU GPLv3
--  SPDX-License-Identifier: GPL-3.0-or-later
-- ==================================================
-- User decorations overrides template.
-- Keep this repo copy as comments only; put active custom values in:
--   ~/.config/hypr/UserConfigs/user_decorations.lua
--
-- Uncomment and edit examples below if you want defaults in the repo template.

-- Example general overrides:
hl.config({
  general = {
    border_size = 1,
    gaps_in = 4,
    gaps_out = 6,
  },
})

-- Example decoration overrides:
hl.config({
  decoration = {
    rounding = 10,
    active_opacity = 1.0,
    inactive_opacity = 0.95,
    fullscreen_opacity = 1.0,
    dim_inactive = true,
    dim_strength = 0.1,
    dim_special = 0.8,
    shadow = {
      enabled = true,
      range = 2,
      render_power = 1,
      color = "rgba(8db4ffff)",
      color_inactive = "rgba(5f6578ff)",
    },
    blur = {
      enabled = true,
      size = 6,
      passes = 3,
      new_optimizations = true,
      xray = false,
      ignore_opacity = true,
      special = true,
      popups = true,
    },
  },
})

-- Example group styling:
hl.config({
  group = {
    col = {
      border_active = "rgba(ffffffff)",
    },
    groupbar = {
      col = {
        active = "rgba(0f111aff)",
      },
    },
  },
})

-- kooldots-patch: blur-variant-block
-- Blur variants (Hyprland 0.57+). A fresh user_decorations.lua ships this block;
-- existing installs keep their own file, so patches/92-blur-variant-block.sh
-- adds it here.
--
-- Values for `variant`: kawase (default), frost, ripple, drops, water,
-- fluid_jar, prism, heat_shimmer, acrylic, aurora, haze.
-- frost and prism read decoration.blur.glass. Every variant also has its own
-- table (haze = { intensity, iridescence }, ripple = { duration, radius,
-- strength, width }, drops = { speed }, ...); the animated ones cost GPU time.
-- Only the keys below are written, and an older compositor skips the block.
local kd_has_option = function(key)
  if type(hl) ~= "table" or type(hl.get_config) ~= "function" then
    return false
  end
  local ok, value = pcall(hl.get_config, key)
  return ok and value ~= nil
end

if kd_has_option("decoration.blur.variant") then
  hl.config({
    decoration = {
      blur = {
        variant = "kawase",
      },
    },
  })
end

-- kooldots-patch: wobble-block
-- Window wobble (Hyprland 0.57+), the same table a fresh install carries.
-- SUPER SHIFT X or scripts/ToggleWobble.sh rewrites the `enabled` value below
-- in place, matching the keys by name, so reformat this freely.
-- Physics: upstream defaults are mesh 12, stiffness 200, damping 12. These are
-- stiffer, so the window settles instead of swinging (damping ratio ~0.52).
local kd_has_option = function(key)
  if type(hl) ~= "table" or type(hl.get_config) ~= "function" then
    return false
  end
  local ok, value = pcall(hl.get_config, key)
  return ok and value ~= nil
end

if kd_has_option("decoration.wobble.enabled") then
  hl.config({
    decoration = {
      wobble = {
        enabled = true,
        mesh = 12,
        stiffness = 240,
        damping = 16,
        mass = 1,
        intensity = 0.25,
        value_epsilon = 0.25,
        velocity_epsilon = 2,
      },
    },
  })
end
