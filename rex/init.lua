-- Rex config, migrated from Ghostty and WezTerm.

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

-- rex.call follows the focused session. Query the Mac CLI outside that context.
local cli = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/"
  .. "RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local function mac_query(method)
  local result, err = rex.exec({ cli, "api", "call", method },
    { env = { REX_SERVER = false, REX_BLOCK = false } })
  if not result then error(err, 0) end
  if not result.ok then error(result.stderr, 0) end
  return rex.json.decode(result.stdout)
end

-- Always pick from the Mac. Resolve the selection on the session owner only afterwards.
local function split_destination(server, target, current)
  if not server then return target.id end
  local endpoint = target.endpoints[1]
  if current and current.endpoints[1] == endpoint then return nil end
  local owner = rex.server(server)
  local hosts, err = owner.call("hosts.list")
  if not hosts then error(tostring(err), 0) end
  for _, host in ipairs(hosts.hosts or {}) do
    if host.endpoints[1] == endpoint then return host.id end
  end
  local answer = rex.ui.pick{
    title = "Save " .. target.label .. " on " .. server .. "?",
    items = { { id = "save", title = "Add host and split", subtitle = endpoint }, "Cancel" },
  }
  if answer ~= "save" then return false end
  local stored, failure = owner.call("hosts.put", {
    host = { label = target.label, endpoints = { endpoint } },
  })
  if not stored then error(tostring(failure), 0) end
  return stored.host.id
end

-- Choose the terminal host before splitting the original pane.
local function bind_host_split(key, direction)
  local name = "pick_host_split_" .. direction
  local title = "Split " .. direction .. " on host…"
  rex.action{
    name = name,
    title = title,
    run = function(ctx)
      local server = ctx.server
      local hosts = mac_query("hosts.list")
      local items = { { id = "mac", title = "Mac (local)" } }
      local targets, current = {}, nil
      for _, host in ipairs(hosts.hosts or {}) do
        targets[host.id] = host
        if host.label == server then current = host end
        table.insert(items, { id = host.id, title = host.label })
      end
      local choice, why = rex.ui.pick{ title = title, items = items }
      if why == "unsupported" then error("This Rex client cannot show the host picker", 0) end
      if not choice then return end
      local target = targets[choice]
      if choice == "mac" then
        target = { label = "Mac" }
        if server then
          local status = mac_query("server.status")
          local https = status and status.tailscale and status.tailscale.https
          if not https or not https.url then error("Mac Rex Tailscale endpoint unavailable", 0) end
          target.endpoints = { https.url }
        end
      end
      local destination = split_destination(server, target, current)
      if destination == false then return end
      local command = { cli }
      if server then
        table.insert(command, "-S")
        table.insert(command, server)
      end
      table.insert(command, "split")
      table.insert(command, "-b")
      table.insert(command, ctx.block_id)
      table.insert(command, "--split=" .. direction)
      if destination then
        table.insert(command, "--host")
        table.insert(command, destination)
      end
      local result, failure = rex.exec(command)
      if not result then error(failure, 0) end
      if not result.ok then error(result.stderr, 0) end
    end,
  }
  rex.bind(key, name)
end

bind_host_split("cmd+shift+i", "right")
bind_host_split("cmd+shift+o", "below")

-- WezTerm: ~/.config/wezterm/wezterm.lua
rex.bind("cmd+enter", "client.window.fullscreen.toggle")   -- :102 ToggleFullScreen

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

local proc = io.open("/proc/version", "r")
local is_linux = proc ~= nil
if proc then proc:close() end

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
      -- Rex Rune (the Linux client) rejects pane.focus with any extra argument.
      local focus = { direction = dir }
      if not is_linux then focus.wrap = false end
      rex.client.queue("pane.focus", focus)
    end
  end,
}

for _, key in ipairs({ "h", "j", "k", "l" }) do
  rex.bind("cmd+" .. key, "vim_aware_pane", { key = key, mods = "cmd" })
  rex.bind("alt+" .. key, "vim_aware_pane", { key = key, mods = "alt" })
  -- On Linux, keyd and Deskflow both turn the Command position into Ctrl.
  if is_linux then
    rex.bind("ctrl+" .. key, "vim_aware_pane", { key = key, mods = "cmd" })
  end
end
