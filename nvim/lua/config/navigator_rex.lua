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

local function in_rex()
	return not vim.env.TMUX and not vim.g.neovide and vim.env.REX_BLOCK ~= nil and vim.fn.executable("rex") == 1
end

function M.mux()
	if not in_rex() then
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

-- Resizing goes through the server API with explicit block IDs. The app's
-- `pane.resize` action ignores `-b` and resizes whichever pane is focused, and
-- `rex resize` takes no direction.
local RESIZE_STEP = 0.05

local function call(args, cb)
	vim.system(vim.list_extend({ "rex" }, args), { text = true }, vim.schedule_wrap(cb))
end

local function first_block(node)
	while node.split do
		node = node.split.before
	end
	return node.block_id
end

-- Innermost split along `axis` that has `block` on its `side` ("before" is left
-- or above the divider, "after" is right or below it).
-- Returns whether `node` holds the block, then the resize_pane arguments.
local function find_split(node, block, axis, side)
	local split = node.split
	if not split then
		return node.block_id == block
	end
	for _, s in ipairs({ "before", "after" }) do
		local found, target = find_split(split[s], block, axis, side)
		if found then
			if not target and s == side and split.direction == axis then
				target = {
					direction = axis,
					before_block_id = s == "before" and block or first_block(split.before),
					after_block_id = s == "after" and block or first_block(split.after),
					ratio = split.ratio,
				}
			end
			return true, target
		end
	end
	return false
end

local resizing = false

--- Move the Rex divider on one of the given sides of this pane.
---@param key "h"|"j"|"k"|"l" direction the divider moves
---@param sides ("before"|"after")[] sides of a divider this pane may be on, tried in order: "before" is left of or above it
---@param fallback fun() runs when there is no such Rex divider
function M.resize(key, sides, fallback)
	if #sides == 0 or not in_rex() then
		return fallback()
	end
	local axis = (key == "h" or key == "l") and "horizontal" or "vertical"
	-- Each step reads the current ratio first, so drop key repeats that arrive
	-- while a step is still running.
	if resizing then
		return
	end
	resizing = true

	local function finish(res)
		resizing = false
		if res.code ~= 0 then
			vim.notify("rex resize: " .. vim.trim(res.stderr or ""), vim.log.levels.WARN)
		end
	end

	local block = vim.env.REX_BLOCK
	local step = (key == "l" or key == "j") and RESIZE_STEP or -RESIZE_STEP

	call({ "session", "inspect", block, "--json" }, function(res)
		local ok, view = pcall(vim.json.decode, res.stdout or "")
		if res.code == 0 and ok then
			for _, side in ipairs(sides) do
				for _, window in ipairs(view.windows or {}) do
					for _, layer in ipairs(window.layers or {}) do
						local target
						if layer.layout then
							_, target = find_split(layer.layout, block, axis, side)
						end
						if target then
							target.session_id = view.session_id
							target.ratio = math.min(0.95, math.max(0.05, target.ratio + step))
							return call({ "api", "call", "session.resize_pane", vim.json.encode(target) }, finish)
						end
					end
				end
			end
		end
		finish(res)
		fallback()
	end)
end

return M
