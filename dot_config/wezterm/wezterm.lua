local wezterm = require("wezterm")
local act = wezterm.action

local config = wezterm.config_builder()

-- 运行环境
if wezterm.target_triple:find("windows", 1, true) then
	config.default_prog = { "nu" }
end

-- 外观与布局
config.font_size = 10
config.initial_rows = 56
config.initial_cols = 248
config.color_scheme = "Gruvbox Dark (Gogh)"

-- 终端行为
config.scrollback_lines = 10000
config.canonicalize_pasted_newlines = "LineFeed"
config.audible_bell = "Disabled"

-- Quick Select 匹配规则
config.quick_select_patterns = {
	-- 带引号的 Windows 路径（支持空格）
	[["[A-Za-z]:[\\/][^"\r\n]+"]],
	[['[A-Za-z]:[\\/][^'\r\n]+']],
	-- 无引号的 Windows 绝对路径（不含空格与常见分隔符）
	[[[A-Za-z]:[\\/][^\s:*?"<>|()\[\]{}'`,;\r\n]+]],
	-- ~\、.\、..\ 开头的 Windows 路径（适配 Nushell / PowerShell 等）
	[[(?:~|\.\.?)[\\/][^\s:*?"<>|()\[\]{}'`,;\r\n]+]],
	-- 不带前缀的反斜杠相对路径（至少包含一级 \）
	[[[\w.-]+(?:\\[\w.-]+)+]],
	-- 匹配带扩展名的文件名
	[[\b[\w.-]+\.[A-Za-z0-9]{1,12}\b]],
}

-- 快捷键配置
config.leader = { key = "a", mods = "CTRL" }

config.keys = {
	-- 释放 Alt+Enter 给终端内应用（gitui / Nushell 等）
	{ key = "Enter", mods = "ALT", action = act.DisableDefaultAssignment },

	-- 发送原始 Ctrl+A
	{ key = "a", mods = "LEADER|CTRL", action = act.SendKey({ key = "a", mods = "CTRL" }) },

	-- Pane 分屏、关闭与缩放
	{ key = "v", mods = "LEADER", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "s", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "q", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
	{ key = "z", mods = "LEADER", action = act.TogglePaneZoomState },

	-- Pane 方向切换
	{ key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
	{ key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
	{ key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
	{ key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },

	-- Tab 新建、切换与关闭（tmux 风格）
	{ key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
	{ key = "n", mods = "LEADER", action = act.ActivateTabRelative(1) },
	{ key = "p", mods = "LEADER", action = act.ActivateTabRelative(-1) },
	{ key = "&", mods = "LEADER", action = act.CloseCurrentTab({ confirm = true }) },

	-- 进入 Pane 尺寸调整模式
	{ key = "a", mods = "LEADER", action = act.ActivateKeyTable({ name = "pane_adjust_mode", one_shot = false }) },

	-- 重命名当前 Tab
	{
		key = ",",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "Tab title",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					window:active_tab():set_title(line)
				end
			end),
		}),
	},
}

-- LEADER + 1~9 快速切换 Tab
for i = 1, 9 do
	table.insert(config.keys, { key = tostring(i), mods = "LEADER", action = act.ActivateTab(i - 1) })
end

config.key_tables = {
	pane_adjust_mode = {
		{ key = "h", action = act.AdjustPaneSize({ "Left", 1 }) },
		{ key = "l", action = act.AdjustPaneSize({ "Right", 1 }) },
		{ key = "k", action = act.AdjustPaneSize({ "Up", 1 }) },
		{ key = "j", action = act.AdjustPaneSize({ "Down", 1 }) },
		{ key = "H", action = act.AdjustPaneSize({ "Left", 5 }) },
		{ key = "L", action = act.AdjustPaneSize({ "Right", 5 }) },
		{ key = "K", action = act.AdjustPaneSize({ "Up", 5 }) },
		{ key = "J", action = act.AdjustPaneSize({ "Down", 5 }) },
		{ key = "Escape", action = "PopKeyTable" },
	},
}

return config
