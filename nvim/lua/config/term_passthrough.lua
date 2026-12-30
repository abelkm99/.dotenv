-- Let programs in :terminal buffers reach the host terminal's (Rex, Ghostty,
-- ...) notification and progress features.
--
-- Nvim's built-in terminal consumes every OSC sequence a child emits and only
-- exposes it through TermRequest, and it doesn't answer queries it doesn't
-- know. So without this, tools like Claude Code lose their tab spinner and
-- notifications when run inside :term.
--
-- Handled:
--   OSC 9 / 9;4 / 777;notify  notifications and progress: forwarded as is
--   OSC 7501                  agent-state protocol (Rex). The child queries
--                             support with `7501;?` and only reports state
--                             (`7501;state=working:...`, also per background
--                             task) if the terminal answers. We ask the host
--                             once at startup, answer children with the
--                             host's own reply, and forward every report. No
--                             host reply means no answer, so other terminals
--                             behave as before.

local group = vim.api.nvim_create_augroup("config.term_passthrough", { clear = true })

local AGENT_QUERY = "\027]7501;?"

-- The host's reply to AGENT_QUERY, e.g. "\27]7501;?:states=idle,...".
local agent_caps

-- Terminal buffers that left progress / agent state on the host.
local progress_bufs, agent_bufs = {}, {}

local function forward(seq, terminator)
  pcall(vim.api.nvim_ui_send, seq .. (terminator or "\a"))
end

-- Ask the host terminal whether it speaks OSC 7501.
vim.api.nvim_create_autocmd("TermResponse", {
  group = group,
  desc = "Cache the host terminal's OSC 7501 capabilities",
  callback = function(ev)
    local seq = ev.data.sequence
    if seq:sub(1, #AGENT_QUERY + 1) == AGENT_QUERY .. ":" then
      agent_caps = seq
    end
  end,
})
local function query_host()
  forward(AGENT_QUERY)
end
if vim.v.vim_did_enter == 1 then
  query_host()
else
  vim.api.nvim_create_autocmd("UIEnter", { group = group, once = true, callback = query_host })
end

vim.api.nvim_create_autocmd("TermRequest", {
  group = group,
  desc = "Forward notifications, progress and agent state from :terminal to the host",
  callback = function(ev)
    local seq, term = ev.data.sequence, ev.data.terminator
    if seq == AGENT_QUERY then
      local chan = vim.bo[ev.buf].channel
      if agent_caps and chan > 0 then
        pcall(vim.api.nvim_chan_send, chan, agent_caps .. "\a")
      end
    elseif seq:match("^\027%]7501;") then
      -- Every report, including child records (background tasks) and their
      -- removal, whatever form it takes. Only a bare `state=clear` ends all.
      agent_bufs[ev.buf] = seq ~= "\027]7501;state=clear" or nil
      forward(seq, term)
    elseif seq:match("^\027%]9;4;") then
      -- Progress: 9;4;0 clears, any other state is active.
      progress_bufs[ev.buf] = not seq:match("^\027%]9;4;0") or nil
      forward(seq, term)
    elseif seq:match("^\027%]9;") or seq:match("^\027%]777;notify;") then
      forward(seq, term)
    end
  end,
})

-- Don't leave the host's spinner running if the job dies mid-progress.
vim.api.nvim_create_autocmd({ "TermClose", "BufWipeout" }, {
  group = group,
  callback = function(ev)
    if progress_bufs[ev.buf] then
      progress_bufs[ev.buf] = nil
      forward("\027]9;4;0")
    end
    if agent_bufs[ev.buf] then
      agent_bufs[ev.buf] = nil
      forward("\027]7501;state=clear")
    end
  end,
})
