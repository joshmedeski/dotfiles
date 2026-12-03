-- >>> resh >>>
do
	local result = rex.exec({ "/opt/homebrew/opt/resh/libexec/resh", "print-rex-startup-lua" }, { timeout = 5 })
	if result and result.ok then
		local startup, err = loadstring(result.stdout, "@resh startup")
		if startup then
			startup()
		elseif type(err) == "string" then
			rex.log("warn", err)
		end
	end
end
-- <<< resh <<<

local home = os.getenv("HOME")
local sex_bin = home .. "/.local/share/mise/installs/github-rtuszik-sex/latest/sex"
local tool_path = table.concat(
	{ "/opt/homebrew/bin", "/usr/local/bin", home .. "/go/bin", home .. "/.local/bin", "/usr/bin", "/bin", home .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS" },
	":"
)
local terminal = "com.superlogical.terminal"
local shell = "com.superlogical.terminal.shell"

-- require("sex").setup({ bin = sex_bin })
-- rex.bind("ctrl+b>shift+t", "sex_pick")
-- rex.bind("ctrl+b>shift+l", "sex_last")
-- rex.bind("ctrl+b>shift+a", "sex_activity")
-- rex.bind("ctrl+b>t", "sex_pick_palette")
-- rex.bind("ctrl+b>a", "sex_activity_palette")

local function check(result, err)
	if result == nil then
		error(err, 0)
	end
	return result
end

local function pane_cwd(ctx)
	if ctx.block_id == nil then
		return nil
	end
	local p = rex.block.call(terminal, "process", { block_id = ctx.block_id })
	if p and p.foreground and p.foreground.cwd then
		return p.foreground.cwd
	end
	local r = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
	local path = r and r.pwd and r.pwd:match("^file://[^/]*(/.*)$")
	return path and path:gsub("%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end) or nil
end

local function git_root(dir)
	if dir == nil then
		return nil
	end
	local r = rex.exec({ "git", "-C", dir, "rev-parse", "--show-toplevel" }, { env = { PATH = tool_path } })
	if r == nil or not r.ok then
		return nil
	end
	return (r.stdout:gsub("%s+$", ""))
end

local function terminal_block(cwd, command)
	return rex.layout.block({ flavor = shell, options = { command = command, cwd = cwd } })
end

local function runs(block_id, program)
	local p = rex.block.call(terminal, "process", { block_id = block_id })
	if p == nil then
		return false
	end
	for _, proc in ipairs({ p.foreground or {}, unpack(p.ancestors or {}) }) do
		if proc.argv0 == program or proc.name == program then
			return true
		end
	end
	return false
end

local function find_tab(program)
	local view = rex.session.view({})
	for _, w in ipairs(view and view.windows or {}) do
		for _, layer in ipairs(w.layers or {}) do
			for _, b in ipairs(layer.blocks or {}) do
				if runs(b.block_id, program) then
					return w.window_id
				end
			end
		end
	end
end

local function show_window(window_id)
	local view = rex.session.view({})
	for i, w in ipairs(view and view.windows or {}) do
		if w.window_id == window_id then
			pcall(rex.client.queue, "client.tab.goto", { index = i })
			return
		end
	end
end

local function tab_action(name, title, command, opts)
	opts = opts or {}
	rex.action({
		name = name,
		title = title,
		category = "Tabs",
		run = function(ctx)
			local existing = opts.reuse and find_tab(command[1])
			if existing then
				check(rex.session.focus_window({ window_id = existing }))
				show_window(existing)
				return
			end
			local cwd = pane_cwd(ctx)
			local created = check(rex.session.new_window({
				focus = not opts.background,
				window_label = opts.label,
				layout = terminal_block(git_root(cwd) or cwd, command),
			}))
			if not opts.background then
				show_window(created.window_id)
			end
		end,
	})
end

tab_action("tab_build", "Build in Background Tab", { "build" }, { background = true, label = "Build" })
tab_action("tab_dev", "Dev Server Tab", { "dev", "--hold" }, { reuse = true, label = "Dev" })
tab_action("tab_gh_dash", "GitHub Dashboard Tab", { "ghd" })

local function split_action(name, title, command, direction, side)
	rex.action({
		name = name,
		title = title,
		category = "Panes",
		run = function(ctx)
			check(rex.session.new_split({
				anchor_id = ctx.block_id,
				direction = direction or "vertical",
				side = side or "after",
				focus = true,
				layout = terminal_block(pane_cwd(ctx), command),
			}))
		end,
	})
end

split_action("claude_split", "Claude in Split", { "claude" }, "horizontal", "before")
split_action("editor_split", "Neovim in Split", { "nvim" }, "horizontal", "after")

rex.action({
	name = "npm_script_split",
	title = "Run npm Script in Split",
	category = "Panes",
	run = function(ctx)
		check(rex.session.new_split({
			anchor_id = ctx.block_id,
			direction = "vertical",
			side = "after",
			ratio = 0.75,
			focus = true,
			layout = terminal_block(
				pane_cwd(ctx),
				{ "fish", "-c", "npm run (jq -r '.scripts | keys[]' package.json | fzf --no-border)" }
			),
		}))
	end,
})

rex.action({
	name = "lazygit_popup",
	title = "Lazygit Pop-up",
	category = "Panes",
	run = function(ctx)
		local cwd = pane_cwd(ctx)
		check(rex.session.new_layer({
			bounds = { 0.05, 0.05, 0.9, 0.9 },
			focus = true,
			layout = terminal_block(git_root(cwd) or cwd, { "lazygit" }),
		}))
	end,
})

rex.action({
	name = "hud_layer",
	title = "Open hud",
	category = "Panes",
	run = function(ctx)
		check(rex.session.new_layer({
			bounds = { 0, 0, 1, 1 },
			focus = true,
			layout = terminal_block(pane_cwd(ctx), { "hud" }),
		}))
	end,
})

rex.action({
	name = "root_session",
	title = "Switch to Git Root Session",
	category = "Sessions",
	run = function(ctx)
		local root = git_root(pane_cwd(ctx))
		if root == nil then
			error("not in a git repository", 0)
		end
		local r = check(
			rex.exec(
				{ sex_bin, "connect", "--background", "--print", "--", root },
				{ env = { PATH = tool_path }, timeout = 10 }
			)
		)
		if not r.ok then
			error(r.stderr, 0)
		end
		rex.client.queue("session.select", { session_id = (r.stdout:gsub("%s+$", "")) })
	end,
})

rex.action({
	name = "kill_session",
	title = "Kill Session…",
	category = "Sessions",
	run = function(ctx)
		local view = rex.session.view({})
		local label = view and view.label or "this session"
		local choice = rex.ui.pick({
			title = "Kill " .. label .. "?",
			items = { { id = "kill", title = "Kill " .. label }, { id = "cancel", title = "Cancel" } },
		})
		if choice ~= "kill" then
			return
		end
		check(rex.call("session.destroy", { session_id = ctx.session_id, undoable = true }))
	end,
})

local sesh_bin = home .. "/go/bin/sesh"

rex.action({
	name = "sesh_pick",
	title = "Sesh Picker",
	category = "Sessions",
	run = function(ctx)
		check(rex.session.new_layer({
			bounds = { 0.1, 0.1, 0.8, 0.8 },
			focus = true,
			layout = terminal_block(pane_cwd(ctx), { "env", "SESH_REX_CLIENT=" .. (ctx.client_id or ""), sesh_bin, "picker" }),
		}))
	end,
})

rex.action({
	name = "sesh_url",
	title = "Sesh Open URLs",
	category = "Sessions",
	run = function(ctx)
		local found = check(rex.exec(
			{ sesh_bin, "url", "--list" },
			{ env = { HOME = home, PATH = tool_path, REX_BLOCK = ctx.block_id or "rex" }, timeout = 10 }
		))
		if not found.ok then
			error(found.stderr, 0)
		end
		if found.stdout:match("^%s*$") then
			error("No URLs in this pane", 0)
		end
		check(rex.session.new_layer({
			bounds = { 0.25, 0.1, 0.5, 0.8 },
			focus = true,
			layout = terminal_block(pane_cwd(ctx), { sesh_bin, "url" }),
		}))
	end,
})

rex.action({
	name = "sesh_last",
	title = "Sesh Last Session",
	category = "Sessions",
	run = function(ctx)
		local r = check(rex.exec(
			{ sesh_bin, "last" },
			{ env = { PATH = tool_path, REX_BLOCK = ctx.block_id or "rex", SESH_REX_CLIENT = ctx.client_id or "" }, timeout = 10 }
		))
		if not r.ok then
			error(r.stderr, 0)
		end
	end,
})

rex.action({
	name = "agent_last_done",
	title = "Go to Last Finished Agent",
	category = "Sessions",
	run = function(ctx)
		local best
		for _, s in ipairs(check(rex.call("session.list", {})).sessions or {}) do
			rex.call("session.attach", { session_id = s.session_id })
			local listed = rex.call("session.list_blocks", { session_id = s.session_id })
			for _, b in ipairs(listed and listed.blocks or {}) do
				if b.block_id ~= ctx.block_id and b.creator_name == terminal and b.window_id then
					local st = rex.block.call(terminal, "program_status", { block_id = b.block_id, session_id = s.session_id })
					for _, r in ipairs(st and st.records or {}) do
						if r.state == "done" and (best == nil or r.updated_at > best.at) then
							best = { at = r.updated_at, session_id = s.session_id, window_id = b.window_id, block_id = b.block_id }
						end
					end
				end
			end
		end
		if best == nil then
			error("No finished agents", 0)
		end
		rex.client.queue("session.select", { session_id = best.session_id, window_id = best.window_id })
		rex.call("session.focus_block", { session_id = best.session_id, block_id = best.block_id })
	end,
})

rex.action({
	name = "paste_browser_url",
	title = "Paste Active Browser Tab URL",
	category = "Panes",
	run = function(ctx)
		local r = check(rex.exec(
			{ "osascript", "-e", 'tell application "Helium" to return URL of active tab of front window' },
			{ timeout = 5 }
		))
		if not r.ok then
			error(r.stderr, 0)
		end
		rex.block.call(terminal, "write", { block_id = ctx.block_id, data = (r.stdout:gsub("%s+$", "")) })
	end,
})

local function vim_keys(text)
	return function()
		rex.block.call(terminal, "write", { data = text })
		return true
	end
end

-- rex.unbind("cmd+[KeyS]")
-- rex.unbind("cmd+[KeyL]")

rex.bind("cmd+k", "sesh_pick")
rex.bind("cmd+l", "sesh_last")
rex.bind("cmd+o", "sesh_url")
rex.bind("cmd+9", "root_session")
rex.bind("cmd+q", "kill_session")
rex.bind("cmd+u", "paste_browser_url")

rex.bind("cmd+t", "client.tab.new")
rex.bind("cmd+`", "client.tab.next")
rex.bind("shift+cmd+`", "client.tab.previous")
rex.bind("ctrl+cmd+t", "pane.move_to_tab")

rex.bind("cmd+n", "pane.split.right")
rex.bind("shift+cmd+n", "pane.split.down")
rex.bind("shift+cmd+w", "pane.close")
rex.bind("cmd+z", "pane.zoom")
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")

rex.bind("cmd+b", "tab_build")
rex.bind("cmd+d", "tab_dev")
rex.bind("cmd+e", "editor_split")
rex.bind("cmd+g", "lazygit_popup")
rex.bind("cmd+a", "claude_split")
rex.bind("shift+cmd+y", "npm_script_split")
rex.bind("cmd+j", "agent_last_done")
rex.bind("cmd+h", "hud_layer")

rex.bind("cmd+w", "pane.send_key", { key = "ctrl+q" })
rex.bind("cmd+[", "pane.send_key", { key = "ctrl+o" })
rex.bind("cmd+]", "pane.send_key", { key = "ctrl+i" })
rex.bind("cmd+s", vim_keys("\27:w\r"))
rex.bind("shift+cmd+r", vim_keys("\27:source %\r"))
rex.bind("cmd+.", vim_keys(":Zen\r"))
rex.bind("cmd+f", vim_keys(":Grep\r"))
rex.bind("shift+cmd+f", vim_keys(":FindAndReplace\r"))
rex.bind("shift+cmd+o", vim_keys(":GoToSymbol\r"))

for key, action in pairs({
	h = "pane.focus.left",
	j = "pane.focus.down",
	k = "pane.focus.up",
	l = "pane.focus.right",
	["shift+5"] = "pane.split.right",
	["shift+'"] = "pane.split.down",
	c = "client.tab.new",
	x = "pane.close",
	z = "pane.zoom",
}) do
	rex.bind("ctrl+b>" .. key, action)
end
