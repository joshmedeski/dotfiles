local u = require("util")

local function runs(block_id, program)
	local p = rex.block.call(u.terminal, "process", { block_id = block_id })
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

local function find_tab(session_id, program)
	local view = rex.session.view({ session_id = session_id })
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

local function show_window(session_id, window_id)
	pcall(rex.client.queue, "session.select", { session_id = session_id, window_id = window_id })
end

local function tab_action(name, title, command, opts)
	opts = opts or {}
	rex.action({
		name = name,
		title = title,
		category = "Tabs",
		run = function(ctx)
			local existing = opts.reuse and find_tab(ctx.session_id, command[1])
			if existing then
				u.check(rex.session.focus_window({ session_id = ctx.session_id, window_id = existing }))
				show_window(ctx.session_id, existing)
				return
			end
			local cwd = u.pane_cwd(ctx)
			local dir = u.git_root(cwd) or cwd
			if opts.precheck then
				local r = rex.exec(opts.precheck, { cwd = dir, env = { PATH = u.tool_path } })
				if r and not r.ok then
					u.fail(ctx, r.stderr)
				end
			end
			local created = u.check(rex.session.new_window({
				session_id = ctx.session_id,
				focus = not opts.background,
				window_label = opts.label,
				layout = u.terminal_block(dir, command),
			}))
			if not opts.background then
				show_window(ctx.session_id, created.window_id)
			end
		end,
	})
end

tab_action("tab_build", "Build in Background Tab", { "build" }, { background = true, label = "Build" })
tab_action("tab_sesh_build", "Sesh Build in Background Tab", { "sesh", "build" }, { background = true, label = "Build" })
tab_action("tab_dev", "Dev", { "dev", "--hold" }, {
	reuse = true,
	label = "Dev",
	precheck = { u.home .. "/.config/bin/dev", "--check" },
})
tab_action("tab_gh_dash", "GitHub Dashboard Tab", { "ghd" })
