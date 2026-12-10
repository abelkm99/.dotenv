-- Rex config, migrated from Ghostty, WezTerm and iTerm2.

-- Ghostty: ~/.config/ghostty/config
rex.bind("cmd+i", "pane.split", { direction = "right" })   -- :28 (also WezTerm :85)
rex.bind("cmd+o", "pane.split", { direction = "down" })    -- :29 (also WezTerm :86)
rex.bind("ctrl+i", "pane.split", { direction = "right" })  -- :30
rex.bind("ctrl+o", "pane.split", { direction = "down" })   -- :31
rex.bind("ctrl+n", "client.tab.new")                       -- :34 (also WezTerm :104)
rex.bind("ctrl+t", "client.tab.new")                       -- :35
rex.bind("ctrl+w", "pane.close")                           -- :38
rex.bind("ctrl+1", "client.tab.goto", { index = 1 })       -- :41
rex.bind("ctrl+2", "client.tab.goto", { index = 2 })       -- :42
rex.bind("ctrl+3", "client.tab.goto", { index = 3 })       -- :43
rex.bind("ctrl+4", "client.tab.goto", { index = 4 })       -- :44
rex.bind("ctrl+5", "client.tab.goto", { index = 5 })       -- :45
rex.bind("ctrl+6", "client.tab.goto", { index = 6 })       -- :46
rex.bind("ctrl+7", "client.tab.goto", { index = 7 })       -- :47
rex.bind("ctrl+8", "client.tab.goto", { index = 8 })       -- :48
rex.bind("ctrl+9", "client.tab.goto", { index = 9 })       -- :49

-- WezTerm: ~/.config/wezterm/wezterm.lua
rex.bind("cmd+enter", "client.window.fullscreen.toggle")   -- :102 ToggleFullScreen

-- iTerm2: Default profile Keyboard Map, 0x2d-0x40000 (hex 0x1f)
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })

-- WezTerm: smart Cmd/Alt+hjkl (wezterm.lua bind_super_key_to_vim).
-- When nvim/vim is the pane's foreground program, type the private char that
-- nvim maps (Navigator.nvim for Cmd, split resize for Alt); nvim moves to the
-- Rex pane itself at its edge (nvim/lua/config/navigator_rex.lua).
-- Otherwise focus or resize the Rex pane, like WezTerm did.
local terminal = "com.superlogical.terminal"
local pane_dir = { h = "left", j = "down", k = "up", l = "right" }
local vim_chars = {
  cmd = { h = "\194\181", j = "\194\177", k = "\194\178", l = "\194\179" }, -- U+00B5 B1 B2 B3
  alt = { h = "\226\150\145", j = "\226\150\146", k = "\226\150\147", l = "\226\150\136" }, -- U+2591 2592 2593 2588
}

local function is_vim(block_id)
  local p = rex.block.call(terminal, "process", { block_id = block_id })
  local name = p and p.foreground and p.foreground.name
  return name == "nvim" or name == "vim"
end

rex.action{
  name  = "vim_aware_pane",
  title = "Navigate or Resize Pane (Vim Aware)",
  args  = { key = "string", mods = "string" },
  run   = function(ctx, args)
    local dir = pane_dir[args.key]
    if dir == nil then error("unknown key " .. tostring(args.key), 0) end
    if ctx.block_id and is_vim(ctx.block_id) then
      local _, err = rex.block.call(terminal, "write",
        { block_id = ctx.block_id, data = vim_chars[args.mods][args.key] })
      if err == nil then return end
    end
    if args.mods == "alt" then
      rex.client.queue("pane.resize", { direction = dir, amount = 5 })
    else
      rex.client.queue("pane.focus", { direction = dir, wrap = false })
    end
  end,
}

for _, key in ipairs({ "h", "j", "k", "l" }) do
  rex.bind("cmd+" .. key, "vim_aware_pane", { key = key, mods = "cmd" })
  rex.bind("alt+" .. key, "vim_aware_pane", { key = key, mods = "alt" })
end
