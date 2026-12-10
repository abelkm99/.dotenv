-- Rex backend for Navigator.nvim.
--
-- Navigator ships tmux and WezTerm backends only. Inside a Rex pane (REX_BLOCK
-- is set in the shell), moving past the edge of nvim's splits runs
-- `rex focus <direction>`, which focuses the neighbouring Rex block in the
-- session that contains this pane.
--
-- tmux wins when nvim runs inside tmux inside Rex, and Neovide (a GUI that may
-- inherit REX_BLOCK from the shell that launched it) keeps the default.

local M = {}

local directions = { h = "left", j = "down", k = "up", l = "right" }

function M.mux()
	if vim.env.TMUX or vim.g.neovide or not vim.env.REX_BLOCK or vim.fn.executable("rex") == 0 then
		return "auto"
	end

	local Rex = require("Navigator.mux.vi"):new()

	function Rex:navigate(direction)
		-- 'p' (previous pane) has no Rex equivalent: `rex focus prev` follows
		-- layout order, not focus history.
		local dir = directions[direction]
		if dir then
			vim.system({ "rex", "focus", dir }, { text = true }, function(res)
				if res.code ~= 0 then
					vim.schedule(function()
						vim.notify("rex focus " .. dir .. ": " .. vim.trim(res.stderr or ""), vim.log.levels.WARN)
					end)
				end
			end)
		end
		return self
	end

	return Rex
end

return M
