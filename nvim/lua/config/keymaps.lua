vim.keymap.set("n", "<C-t>", function()
  local buf_id = vim.api.nvim_get_current_buf()
  print("buff", buf_id , "win", vim.api.nvim_get_current_win(),"buff_name", vim.api.nvim_buf_get_name(buf_id))
  -- vim.api.nvim_set_current_buf(14)
end)

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

vim.keymap.set({"n"}, "cp", function()
  local buf = vim.api.nvim_get_current_buf()
  local full = vim.api.nvim_buf_get_name(buf)

  if full == "" then
    print("No file name for this buffer")
    return
  end

  -- ":." makes the path relative to Neovim's current working directory (:pwd)
  local rel = vim.fn.fnamemodify(full, ":.")
  vim.fn.setreg("+", rel)
  print("Copied to clipboard: " .. rel)
end, { desc = "Copy current file path to clipboard" })


vim.keymap.set("v", "cP", function()
  local buf = vim.api.nvim_get_current_buf()
  local full = vim.api.nvim_buf_get_name(buf)

  if full == "" then
    print("No file name for this buffer")
    return
  end

  -- Path relative to Neovim's current working directory (:pwd)
  local rel = vim.fn.fnamemodify(full, ":.")

  -- Visual selection line range (works for v/V)
  local start_line = vim.fn.line("'<")
  local end_line   = vim.fn.line("'>")
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end

  local out = string.format("%s#L%d-%d", rel, start_line, end_line)
  vim.fn.setreg("+", out)
  print("Copied to clipboard: " .. out)
end, { desc = "Copy path#Lstart-end for visual selection" })

vim.keymap.set("n", "cpt", function()
  local buf = vim.api.nvim_get_current_buf()
  local full = vim.api.nvim_buf_get_name(buf)
  if full == "" then
    print("No file name for this buffer")
    return
  end
  if vim.bo[buf].filetype ~= "python" then
    print("Not a Python buffer")
    return
  end

  local rel = vim.fn.fnamemodify(full, ":.")
  local module = rel:gsub("%.py$", ""):gsub("/", ".")

  local node = vim.treesitter.get_node()
  local cls, fn
  while node do
    local t = node:type()
    if t == "function_definition" and not fn then
      local name_node = node:field("name")[1]
      if name_node then fn = vim.treesitter.get_node_text(name_node, buf) end
    elseif t == "class_definition" and not cls then
      local name_node = node:field("name")[1]
      if name_node then cls = vim.treesitter.get_node_text(name_node, buf) end
    end
    node = node:parent()
  end

  local parts = { module }
  if cls then table.insert(parts, cls) end
  if fn then table.insert(parts, fn) end
  local out = table.concat(parts, ".")
  vim.fn.setreg("+", out)
  print("Copied: " .. out)
end, { desc = "Copy dotted Python test path (module.Class.method)" })

-- go out  of terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<c-\\><c-n>")

-- auto source files when they are saved
vim.keymap.set("n", "<leader><leader>x", ":source %<CR>", { desc = "Source current file" })
vim.keymap.set("n", "<leader>x", ":.lua<CR>")
vim.keymap.set("v", "<leader>x", ":lua<CR>")

--  See `:help wincmd` for a list of all window commands
for key, dir in pairs({ h = "left", j = "lower", k = "upper", l = "right" }) do
	local desc = "Move focus to the " .. dir .. " window"
	vim.keymap.set("n", "<C-" .. key .. ">", "<C-w>" .. key, { desc = desc })
	-- leave insert/terminal mode first, otherwise the wincmd is swallowed by the buffer
	vim.keymap.set("i", "<C-" .. key .. ">", "<Esc><C-w>" .. key, { desc = desc })
	vim.keymap.set("t", "<C-" .. key .. ">", "<C-\\><C-n><C-w>" .. key, { desc = desc })
end

vim.opt.signcolumn = "yes"
vim.keymap.set("n", "<S-l>", ":BufferLineCycleNext<CR>")
vim.keymap.set("n", "<S-h>", ":BufferLineCyclePrev<CR>")
vim.keymap.set("n", "<C-i>", ":vs<CR>")
vim.keymap.set("n", "<C-o>", ":sp<CR>")
vim.keymap.set("i", "jk", "<ESC>")
vim.keymap.set("i", "jj", "<ESC>")
vim.keymap.set("i", "kk", "<ESC>")
vim.keymap.set("n", "gp", ":pop<CR>")
vim.keymap.set("n", "go", ":bdelete<CR>")
vim.keymap.set("n", "-", ":Oil<CR>", { desc = "Open oil" })

--- configure shifting

vim.api.nvim_set_keymap("v", ">", ">gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("v", "<", "<gv", { noremap = true, silent = true })

-- open configuration
vim.keymap.set("n", "<leader>Lc", ":e $MYVIMRC<CR>", { noremap = true, silent = true, desc = "Open init.lua" })

--- resize pane

-- Grow/shrink the current window. nvim_win_resize() is 0.13+; older Nvim
-- (e.g. CachyOS until its package updates) uses the deprecated setters.
local function resize_win(dw, dh)
	local win = vim.api.nvim_get_current_win()
	local width = dw ~= 0 and vim.api.nvim_win_get_width(win) + dw or -1
	local height = dh ~= 0 and vim.api.nvim_win_get_height(win) + dh or -1
	if vim.api.nvim_win_resize then
		pcall(vim.api.nvim_win_resize, win, width, height, {})
	else
		if width ~= -1 then pcall(vim.api.nvim_win_set_width, win, width) end
		if height ~= -1 then pcall(vim.api.nvim_win_set_height, win, height) end
	end
end

local resize = {
	h = { -5, 0, "Decrease pane width" },
	l = { 5, 0, "Increase pane width" },
	j = { 0, 5, "Increase pane height" },
	k = { 0, -5, "Decrease pane height" },
}

-- Rex/WezTerm send Alt+hjkl to nvim as these chars (see rex/init.lua).
local super_vim_keys_map_alt = {
	h = 0x2591,
	j = 0x2592,
	k = 0x2593,
	l = 0x2588,
}

for key, r in pairs(resize) do
	local fn = function() resize_win(r[1], r[2]) end
	vim.keymap.set({ "n", "t" }, "<A-" .. key .. ">", fn, { noremap = true, silent = true, desc = r[3] })
	vim.keymap.set("n", vim.fn.nr2char(super_vim_keys_map_alt[key]), fn, { noremap = true, silent = true, desc = r[3] })
end

-- Neovide-specific settings and keymaps live in config/neovide.lua.
