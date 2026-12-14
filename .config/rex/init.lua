local u = require("util")
local vim_keys, bind_all = u.vim_keys, u.bind_all

require("actions.tabs")
require("actions.panes")
require("actions.sesh")
require("actions.sessions")

bind_all({
	["ctrl+h"] = "pane.focus.left",
	["ctrl+j"] = "pane.focus.down",
	["ctrl+k"] = "pane.focus.up",
	["ctrl+l"] = "pane.focus.right",
})

bind_all({
	["cmd+."] = vim_keys(":Zen\r"),
	["cmd+9"] = "root_session",
	["cmd+["] = { "pane.send_key", { key = "ctrl+o" } },
	["cmd+]"] = { "pane.send_key", { key = "ctrl+i" } },
	["cmd+`"] = "client.tab.next",
	["cmd+shift+`"] = "client.tab.previous",
	["cmd+a"] = "claude_split",
	["cmd+b"] = "tab_build",
	["cmd+shift+b"] = "tab_sesh_build",
	["cmd+d"] = "tab_dev",
	["cmd+e"] = "editor_split",
	["cmd+f"] = vim_keys(":Grep\r"),
	["cmd+shift+f"] = vim_keys(":FindAndReplace\r"),
	["cmd+g"] = "lazygit_popup",
	["cmd+h"] = "hud_layer",
	["cmd+j"] = "agent_last_done",
	["cmd+k"] = "sesh_pick",
	["cmd+shift+k"] = "sesh_worktree_pick",
	["cmd+l"] = "sesh_last",
	["cmd+n"] = "pane.split.right",
	["cmd+shift+n"] = "pane.split.down",
	["cmd+o"] = "sesh_url",
	["cmd+shift+o"] = vim_keys(":GoToSymbol\r"),
	["cmd+p"] = vim_keys(":GoToFile\r"),
	["cmd+q"] = "kill_session",
	["cmd+shift+r"] = vim_keys("\27:source %\r"),
	["cmd+s"] = "client.sidebar.toggle",
	["cmd+t"] = "client.tab.new",
	["cmd+ctrl+t"] = "pane.move_to_tab",
	["cmd+u"] = "paste_browser_url",
	["cmd+w"] = "pane.close",
	["cmd+shift+w"] = "pane.close",
	["cmd+shift+y"] = "npm_script_split",
	["cmd+z"] = "pane.zoom",
})
