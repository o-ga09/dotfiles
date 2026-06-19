-- =============================================================================
-- WezTerm config (Windows)
-- macOS の Ghostty (.config/ghostty/config) と極力同じ挙動になるよう揃えている。
-- 設定の対応表は各セクションのコメントを参照。
-- =============================================================================

local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- =========================
-- Appearance
-- =========================
-- ghostty: font-size = 18
config.font_size = 18
-- WezTerm は Nerd Font Symbols を自動でフォールバックに含むのでアイコンは表示される。
-- 好みのフォントがあれば先頭に追加する。
config.font = wezterm.font_with_fallback({
  "JetBrainsMono Nerd Font",
  "JetBrains Mono",
  "Cascadia Code",
})

-- ghostty: theme = Tomorrow Night
config.color_scheme = "Tomorrow Night"
-- ghostty: palette = 8=#626880 （ANSI 8 = bright black を上書き）
-- WezTerm の brights は 8 色すべて指定が必要なので、配色スキームから取得して
-- 先頭(= ANSI 8)だけ差し替える。
local scheme = wezterm.color.get_builtin_schemes()["Tomorrow Night"]
if scheme then
  local brights = scheme.brights
  brights[1] = "#626880"
  config.colors = { brights = brights }
end

-- ghostty: cursor-style = block
config.default_cursor_style = "SteadyBlock"
-- ghostty: mouse-hide-while-typing = true
config.hide_mouse_cursor_when_typing = true

-- ghostty: window-padding-balance = true 相当（左右上下を均等に）
config.window_padding = { left = 8, right = 8, top = 8, bottom = 8 }

-- ghostty: window-save-state = always 相当
config.window_close_confirmation = "NeverPrompt"

-- =========================
-- 背景の不透明度 / ブラー
-- =========================
-- ghostty: background-opacity = 0.80
config.window_background_opacity = 0.80
-- ghostty: background-blur-radius = 20
-- Windows ではアクリル（すりガラス）でブラーを再現する。
config.win32_system_backdrop = "Acrylic"

-- タブバーは Ghostty に近いシンプルな見た目に
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.adjust_window_size_when_changing_font_size = false

-- =========================
-- Keybindings (Ghostty と対応)
-- =========================
config.keys = {
  -- Breakline: shift+enter=text:\x1b\r
  { key = "Enter", mods = "SHIFT", action = act.SendString("\x1b\r") },

  -- Word by word deletion: alt/shift+backspace=text:\x1b\x7f
  { key = "Backspace", mods = "ALT", action = act.SendString("\x1b\x7f") },
  { key = "Backspace", mods = "SHIFT", action = act.SendString("\x1b\x7f") },

  -- Pane navigation: ctrl+h/j/k/l=goto_split
  { key = "h", mods = "CTRL", action = act.ActivatePaneDirection("Left") },
  { key = "j", mods = "CTRL", action = act.ActivatePaneDirection("Down") },
  { key = "k", mods = "CTRL", action = act.ActivatePaneDirection("Up") },
  { key = "l", mods = "CTRL", action = act.ActivatePaneDirection("Right") },

  -- Pane splitting
  -- ctrl+shift+v=new_split:right （右に分割 = 縦の区切り線）
  { key = "v", mods = "CTRL|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  -- ctrl+shift+h=new_split:down （下に分割 = 横の区切り線）
  { key = "h", mods = "CTRL|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },

  -- Close pane: ctrl+x=close_surface
  { key = "x", mods = "CTRL", action = act.CloseCurrentPane({ confirm = false }) },

  -- Resize panes (ghostty: resize_split ...,10)
  { key = ",", mods = "CTRL", action = act.AdjustPaneSize({ "Left", 10 }) },
  { key = ".", mods = "CTRL", action = act.AdjustPaneSize({ "Right", 10 }) },
  { key = ";", mods = "CTRL", action = act.AdjustPaneSize({ "Down", 10 }) },
  { key = "'", mods = "CTRL", action = act.AdjustPaneSize({ "Up", 10 }) },

  -- scroll up/down: ctrl+shift+k / ctrl+shift+j = scroll_page_lines ∓3
  { key = "k", mods = "CTRL|SHIFT", action = act.ScrollByLine(-3) },
  { key = "j", mods = "CTRL|SHIFT", action = act.ScrollByLine(3) },

  -- Maximize window (non-fullscreen): super+shift+m=toggle_maximize
  -- Windows では SUPER = Windows キー。
  { key = "m", mods = "SUPER|SHIFT", action = act.EmitEvent("toggle-maximize") },
}

-- toggle_maximize 相当（WezTerm にはトグル用アクションが無いので自前で状態管理）
local maximized = {}
wezterm.on("toggle-maximize", function(window, _pane)
  local id = tostring(window:window_id())
  if maximized[id] then
    window:restore()
    maximized[id] = nil
  else
    window:maximize()
    maximized[id] = true
  end
end)

return config
