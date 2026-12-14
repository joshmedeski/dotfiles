local u = require("util")

local function split_action(name, title, command, direction, side)
	rex.action({
		name = name,
		title = title,
		category = "Panes",
		run = function(ctx)
			u.check(rex.session.new_split({
				anchor_id = ctx.block_id,
				direction = direction or "vertical",
				side = side or "after",
				focus = true,
				layout = u.terminal_block(u.pane_cwd(ctx), command),
			}))
		end,
	})
end

split_action("claude_split", "Claude in Split", { "fish", "-c", "claude" }, "horizontal", "before")
split_action("editor_split", "Neovim in Split", { "nvim" }, "horizontal", "after")

rex.action({
	name = "npm_script_split",
	title = "Run npm Script in Split",
	category = "Panes",
	run = function(ctx)
		u.check(rex.session.new_split({
			anchor_id = ctx.block_id,
			direction = "vertical",
			side = "after",
			ratio = 0.75,
			focus = true,
			layout = u.terminal_block(
				u.pane_cwd(ctx),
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
		local cwd = u.pane_cwd(ctx)
		u.check(rex.session.new_layer({
			bounds = { 0.05, 0.05, 0.9, 0.9 },
			focus = true,
			layout = u.terminal_block(u.git_root(cwd) or cwd, { "lazygit" }),
		}))
	end,
})

rex.action({
	name = "hud_layer",
	title = "Open hud",
	category = "Panes",
	run = function(ctx)
		u.check(rex.session.new_layer({
			bounds = { 0, 0, 1, 1 },
			focus = true,
			layout = u.terminal_block(u.pane_cwd(ctx), { "hud" }),
		}))
	end,
})

rex.action({
	name = "paste_browser_url",
	title = "Paste Active Browser Tab URL",
	category = "Panes",
	run = function(ctx)
		local r = u.check(
			rex.exec(
				{
					"sh",
					"-c",
					"ardia windows --json | jq -er '(map(select(.focused)) + .)[0].tabs[] | select(.active) | .url'",
				},
				{ env = { HOME = u.home, PATH = u.tool_path }, timeout = 5 }
			)
		)
		if not r.ok then
			u.fail(ctx, r.stderr)
		end
		rex.block.call(u.terminal, "write", { block_id = ctx.block_id, data = (r.stdout:gsub("%s+$", "")) })
	end,
})
