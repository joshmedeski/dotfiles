local u = require("util")

rex.action({
	name = "kill_session",
	title = "Kill Session…",
	category = "Sessions",
	run = function(ctx)
		local view = rex.session.view({ session_id = ctx.session_id })
		local label = view and view.label or "this session"
		local choice = rex.ui.pick({
			title = "Kill " .. label .. "?",
			items = { { id = "kill", title = "Kill " .. label }, { id = "cancel", title = "Cancel" } },
		})
		if choice ~= "kill" then
			return
		end
		u.check(rex.call("session.destroy", { session_id = ctx.session_id, undoable = true }))
	end,
})

rex.action({
	name = "agent_last_done",
	title = "Go to Agent Needing Attention",
	category = "Sessions",
	run = function(ctx)
		local rank = { blocked = 2, done = 1 }
		local best
		for _, s in ipairs(u.check(rex.call("session.list", {})).sessions or {}) do
			rex.call("session.attach", { session_id = s.session_id })
			local listed = rex.call("session.list_blocks", { session_id = s.session_id })
			for _, b in ipairs(listed and listed.blocks or {}) do
				if b.block_id ~= ctx.block_id and b.creator_name == u.terminal and b.window_id then
					local st = rex.block.call(
						u.terminal,
						"program_status",
						{ block_id = b.block_id, session_id = s.session_id }
					)
					for _, r in ipairs(st and st.records or {}) do
						local rk = rank[r.state]
						if rk and (best == nil or rk > best.rank or (rk == best.rank and r.updated_at > best.at)) then
							best = {
								rank = rk,
								at = r.updated_at,
								session_id = s.session_id,
								window_id = b.window_id,
								block_id = b.block_id,
							}
						end
					end
				end
			end
		end
		if best == nil then
			u.fail(ctx, "No agents need attention")
		end
		rex.client.queue("session.select", { session_id = best.session_id, window_id = best.window_id })
		rex.call("session.focus_block", { session_id = best.session_id, block_id = best.block_id })
	end,
})
