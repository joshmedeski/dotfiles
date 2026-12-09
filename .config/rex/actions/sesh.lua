local u = require("util")

local sesh_bin = u.home .. "/go/bin/sesh"

local function rex_env(ctx)
	return { PATH = u.tool_path, REX_BLOCK = ctx.block_id or "rex", SESH_REX_CLIENT = ctx.client_id or "" }
end

rex.action({
	name = "root_session",
	title = "Switch to Git Root Session",
	category = "Sessions",
	run = function(ctx)
		local root = u.git_root(u.pane_cwd(ctx))
		if root == nil then
			u.fail(ctx, "Not in a git repository")
		end
		local r = u.check(rex.exec({ sesh_bin, "connect", root }, { env = rex_env(ctx), timeout = 10 }))
		if not r.ok then
			u.fail(ctx, r.stderr)
		end
	end,
})

rex.action({
	name = "sesh_pick",
	title = "Sesh Picker",
	category = "Sessions",
	run = function(ctx)
		u.check(rex.session.new_layer({
			bounds = { 0.3, 0.1, 0.4, 0.8 },
			focus = true,
			layout = u.terminal_block(
				u.pane_cwd(ctx),
				{ "env", "SESH_REX_CLIENT=" .. (ctx.client_id or ""), sesh_bin, "picker" }
			),
		}))
	end,
})

rex.action({
	name = "sesh_worktree_pick",
	title = "Sesh Worktree Picker",
	category = "Sessions",
	run = function(ctx)
		local cwd = u.pane_cwd(ctx)
		local r = rex.exec(
			{ sesh_bin, "worktree", "list" },
			{ cwd = cwd, env = { HOME = u.home, PATH = u.tool_path }, timeout = 10 }
		)
		if r == nil or not r.ok then
			u.fail(ctx, r and r.stderr or "No worktrees detected")
		end
		u.check(rex.session.new_layer({
			bounds = { 0, 0, 1, 1 },
			focus = true,
			layout = u.terminal_block(cwd, {
				"env",
				"SESH_REX_CLIENT=" .. (ctx.client_id or ""),
				sesh_bin,
				"worktree",
				"picker",
			}),
		}))
	end,
})

rex.action({
	name = "sesh_url",
	title = "Sesh Open URLs",
	category = "Sessions",
	run = function(ctx)
		local found = u.check(
			rex.exec(
				{ sesh_bin, "url", "--list" },
				{ env = { HOME = u.home, PATH = u.tool_path, REX_BLOCK = ctx.block_id or "rex" }, timeout = 10 }
			)
		)
		if not found.ok then
			u.fail(ctx, found.stderr)
		end
		if found.stdout:match("^%s*$") then
			u.fail(ctx, "No URLs in this pane")
		end
		u.check(rex.session.new_layer({
			bounds = { 0.25, 0.1, 0.5, 0.8 },
			focus = true,
			layout = u.terminal_block(u.pane_cwd(ctx), { sesh_bin, "url" }),
		}))
	end,
})

rex.action({
	name = "sesh_last",
	title = "Sesh Last Session",
	category = "Sessions",
	run = function(ctx)
		local r = u.check(rex.exec({ sesh_bin, "last" }, { env = rex_env(ctx), timeout = 10 }))
		if not r.ok then
			u.fail(ctx, r.stderr)
		end
	end,
})
