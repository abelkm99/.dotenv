-- :colorscheme solarized-light → solarized.nvim with background=light, with
-- its text colors corrected to the official Solarized Light roles. The plugin
-- uses base0 for body text (too faint on base3) and base00 for comments,
-- which makes comments darker than code.
vim.o.background = "light"
-- The plugin caches its palette at require-time, so start from fresh modules.
for k in pairs(package.loaded) do
  if k == "solarized" or k:match("^solarized%.") then package.loaded[k] = nil end
end
local base01, base00, base1, base2 = "#586e75", "#657b83", "#93a1a1", "#eee8d5"
local c = require("solarized.colors")
c.fg = base00 -- body text
c.text = base01 -- emphasized text
c.comments = base1
c.line_numbers = base1
c.gray = base00 -- variables
c.contrast = base2 -- statusline and float backgrounds
require("solarized").set()
-- The plugin predates @-style treesitter groups; Neovim's default is near-black.
vim.api.nvim_set_hl(0, "@variable", { fg = base00 })
vim.g.colors_name = "solarized-light"
