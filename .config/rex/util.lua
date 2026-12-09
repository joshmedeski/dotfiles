local M = {}

M.home = assert(os.getenv("HOME"))
M.tool_path = table.concat({
	"/opt/homebrew/bin",
	"/usr/local/bin",
	M.home .. "/go/bin",
	M.home .. "/.local/bin",
	"/usr/bin",
	"/bin",
	M.home
		.. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS",
}, ":")
M.terminal = "com.superlogical.terminal"
local shell = "com.superlogical.terminal.shell"

function M.check(result, err)
	if result == nil then
		error(err, 0)
	end
	return result
end

function M.fail(ctx, msg)
	if ctx.client_id then
		rex.exec.start(
			{ "sh", "-c", 'sleep 3; rex -C "$1" do client.notice.dismiss', "sh", ctx.client_id },
			{ detach = true, env = { PATH = M.tool_path } }
		)
	end
	local lines = {}
	for line in (msg or ""):gmatch("[^\n]+") do
		line = line:match("^%s*(.-)%s*$")
		if line ~= "" and line ~= "ERROR" then
			lines[#lines + 1] = line
		end
	end
	error(#lines > 0 and table.concat(lines, " ") or "Failed", 0)
end

function M.pane_cwd(ctx)
	if ctx.block_id == nil then
		return nil
	end
	local p = rex.block.call(M.terminal, "process", { block_id = ctx.block_id })
	if p and p.foreground and p.foreground.cwd then
		return p.foreground.cwd
	end
	local r = rex.block.call(M.terminal, "pwd", { block_id = ctx.block_id })
	local path = r and r.pwd and r.pwd:match("^file://[^/]*(/.*)$")
	return path and path:gsub("%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end) or nil
end

function M.git_root(dir)
	if dir == nil then
		return nil
	end
	local r = rex.exec({ "git", "-C", dir, "rev-parse", "--show-toplevel" }, { env = { PATH = M.tool_path } })
	if r == nil or not r.ok then
		return nil
	end
	return (r.stdout:gsub("%s+$", ""))
end

function M.terminal_block(cwd, command)
	return rex.layout.block({ flavor = shell, options = { command = command, cwd = cwd } })
end

function M.vim_keys(text)
	return function()
		rex.block.call(M.terminal, "write", { data = text })
		return true
	end
end

function M.bind_all(bindings)
	for key, action in pairs(bindings) do
		if type(action) == "table" then
			rex.bind(key, action[1], action[2])
		else
			rex.bind(key, action)
		end
	end
end

return M
