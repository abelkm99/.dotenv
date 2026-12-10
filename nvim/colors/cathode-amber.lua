-- Cathode Amber for Neovim
-- Local colorscheme generated from Rex's built-in `cathode-amber` palette.

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.o.background = "dark"
vim.g.colors_name = "cathode-amber"

local c = {
  bg = "#140f08",
  bg1 = "#241a0e",
  bg2 = "#312618",
  bg3 = "#4a3212",
  fg = "#f0c88a",
  fg_dim = "#cfa972",
  fg_bright = "#ffe8c2",
  comment = "#7a6238",
  cursor = "#ffb642",
  selection = "#4a3212",

  black = "#241a0e",
  red = "#e8763f",
  green = "#b8a83f",
  yellow = "#ffb642",
  blue = "#c98d4f",
  magenta = "#cf8a62",
  cyan = "#d4a852",
  white = "#cfa972",
  bright_black = "#7a6238",
  bright_red = "#f2925f",
  bright_green = "#d0c05e",
  bright_yellow = "#ffcc70",
  bright_blue = "#dca86e",
  bright_magenta = "#e2a67f",
  bright_cyan = "#e7c077",
  bright_white = "#ffe8c2",
}

local function hl(group, spec)
  vim.api.nvim_set_hl(0, group, spec)
end

-- Terminal ANSI palette
vim.g.terminal_color_0 = c.black
vim.g.terminal_color_1 = c.red
vim.g.terminal_color_2 = c.green
vim.g.terminal_color_3 = c.yellow
vim.g.terminal_color_4 = c.blue
vim.g.terminal_color_5 = c.magenta
vim.g.terminal_color_6 = c.cyan
vim.g.terminal_color_7 = c.white
vim.g.terminal_color_8 = c.bright_black
vim.g.terminal_color_9 = c.bright_red
vim.g.terminal_color_10 = c.bright_green
vim.g.terminal_color_11 = c.bright_yellow
vim.g.terminal_color_12 = c.bright_blue
vim.g.terminal_color_13 = c.bright_magenta
vim.g.terminal_color_14 = c.bright_cyan
vim.g.terminal_color_15 = c.bright_white

-- Editor
hl("Normal", { fg = c.fg, bg = c.bg })
hl("NormalNC", { fg = c.fg_dim, bg = c.bg })
hl("NormalFloat", { fg = c.fg, bg = c.bg1 })
hl("FloatBorder", { fg = c.comment, bg = c.bg1 })
hl("FloatTitle", { fg = c.yellow, bg = c.bg1, bold = true })
hl("EndOfBuffer", { fg = c.bg })
hl("SignColumn", { fg = c.fg_dim, bg = c.bg })
hl("FoldColumn", { fg = c.comment, bg = c.bg })
hl("Folded", { fg = c.fg_dim, bg = c.bg1 })
hl("ColorColumn", { bg = c.bg1 })
hl("Cursor", { fg = c.bg, bg = c.cursor })
hl("lCursor", { fg = c.bg, bg = c.cursor })
hl("CursorLine", { bg = c.bg1 })
hl("CursorColumn", { bg = c.bg1 })
hl("CursorLineNr", { fg = c.yellow, bg = c.bg1, bold = true })
hl("LineNr", { fg = c.comment })
hl("Visual", { fg = c.bright_white, bg = c.selection })
hl("VisualNOS", { bg = c.selection })
hl("Search", { fg = c.bg, bg = c.yellow })
hl("IncSearch", { fg = c.bg, bg = c.bright_yellow, bold = true })
hl("CurSearch", { fg = c.bg, bg = c.bright_yellow, bold = true })
hl("Substitute", { fg = c.bg, bg = c.red })
hl("MatchParen", { fg = c.bright_yellow, bg = c.bg3, bold = true })
hl("NonText", { fg = c.comment })
hl("SpecialKey", { fg = c.comment })
hl("Whitespace", { fg = c.bg3 })
hl("Directory", { fg = c.yellow })
hl("Title", { fg = c.yellow, bold = true })
hl("Question", { fg = c.green })
hl("MoreMsg", { fg = c.green })
hl("ModeMsg", { fg = c.fg })
hl("WarningMsg", { fg = c.yellow })
hl("ErrorMsg", { fg = c.red, bold = true })
hl("WinSeparator", { fg = c.bg3 })
hl("VertSplit", { fg = c.bg3 })
hl("StatusLine", { fg = c.fg, bg = c.bg2 })
hl("StatusLineNC", { fg = c.comment, bg = c.bg1 })
hl("TabLine", { fg = c.fg_dim, bg = c.bg1 })
hl("TabLineFill", { bg = c.bg })
hl("TabLineSel", { fg = c.bg, bg = c.yellow, bold = true })
hl("Pmenu", { fg = c.fg, bg = c.bg1 })
hl("PmenuSel", { fg = c.bg, bg = c.yellow })
hl("PmenuSbar", { bg = c.bg2 })
hl("PmenuThumb", { bg = c.comment })
hl("WildMenu", { fg = c.bg, bg = c.yellow })

-- Syntax
hl("Comment", { fg = c.comment, italic = true })
hl("Constant", { fg = c.bright_yellow })
hl("String", { fg = c.green })
hl("Character", { fg = c.green })
hl("Number", { fg = c.bright_magenta })
hl("Boolean", { fg = c.bright_yellow })
hl("Float", { fg = c.bright_magenta })
hl("Identifier", { fg = c.fg })
hl("Function", { fg = c.yellow })
hl("Statement", { fg = c.red })
hl("Conditional", { fg = c.red })
hl("Repeat", { fg = c.red })
hl("Label", { fg = c.yellow })
hl("Operator", { fg = c.bright_cyan })
hl("Keyword", { fg = c.red })
hl("Exception", { fg = c.red })
hl("PreProc", { fg = c.magenta })
hl("Include", { fg = c.red })
hl("Define", { fg = c.magenta })
hl("Macro", { fg = c.magenta })
hl("PreCondit", { fg = c.magenta })
hl("Type", { fg = c.cyan })
hl("StorageClass", { fg = c.red })
hl("Structure", { fg = c.cyan })
hl("Typedef", { fg = c.cyan })
hl("Special", { fg = c.bright_blue })
hl("SpecialChar", { fg = c.bright_blue })
hl("Tag", { fg = c.yellow })
hl("Delimiter", { fg = c.fg_dim })
hl("SpecialComment", { fg = c.comment, italic = true })
hl("Debug", { fg = c.red })
hl("Underlined", { fg = c.bright_yellow, underline = true })
hl("Ignore", { fg = c.comment })
hl("Error", { fg = c.red })
hl("Todo", { fg = c.bg, bg = c.yellow, bold = true })

-- Diff / diagnostics / git
hl("DiffAdd", { fg = c.green, bg = "#23210f" })
hl("DiffChange", { fg = c.blue, bg = "#2a2115" })
hl("DiffDelete", { fg = c.red, bg = "#2a150e" })
hl("DiffText", { fg = c.bright_yellow, bg = c.bg3, bold = true })
hl("Added", { fg = c.green })
hl("Changed", { fg = c.blue })
hl("Removed", { fg = c.red })
hl("DiagnosticError", { fg = c.red })
hl("DiagnosticWarn", { fg = c.yellow })
hl("DiagnosticInfo", { fg = c.blue })
hl("DiagnosticHint", { fg = c.cyan })
hl("DiagnosticOk", { fg = c.green })
hl("DiagnosticVirtualTextError", { fg = c.red, bg = "#2a150e" })
hl("DiagnosticVirtualTextWarn", { fg = c.yellow, bg = "#2a2115" })
hl("DiagnosticVirtualTextInfo", { fg = c.blue, bg = "#2a2115" })
hl("DiagnosticVirtualTextHint", { fg = c.cyan, bg = "#23210f" })
hl("DiagnosticUnderlineError", { sp = c.red, undercurl = true })
hl("DiagnosticUnderlineWarn", { sp = c.yellow, undercurl = true })
hl("DiagnosticUnderlineInfo", { sp = c.blue, undercurl = true })
hl("DiagnosticUnderlineHint", { sp = c.cyan, undercurl = true })
hl("GitSignsAdd", { fg = c.green })
hl("GitSignsChange", { fg = c.blue })
hl("GitSignsDelete", { fg = c.red })

-- Treesitter
hl("@variable", { fg = c.fg })
hl("@variable.builtin", { fg = c.bright_magenta })
hl("@variable.parameter", { fg = c.bright_blue })
hl("@constant", { fg = c.bright_yellow })
hl("@constant.builtin", { fg = c.bright_yellow })
hl("@module", { fg = c.cyan })
hl("@label", { fg = c.yellow })
hl("@string", { fg = c.green })
hl("@string.escape", { fg = c.bright_blue })
hl("@character", { fg = c.green })
hl("@number", { fg = c.bright_magenta })
hl("@boolean", { fg = c.bright_yellow })
hl("@type", { fg = c.cyan })
hl("@type.builtin", { fg = c.cyan })
hl("@attribute", { fg = c.magenta })
hl("@property", { fg = c.bright_blue })
hl("@function", { fg = c.yellow })
hl("@function.builtin", { fg = c.bright_yellow })
hl("@function.method", { fg = c.yellow })
hl("@constructor", { fg = c.cyan })
hl("@keyword", { fg = c.red })
hl("@keyword.function", { fg = c.red })
hl("@keyword.operator", { fg = c.red })
hl("@operator", { fg = c.bright_cyan })
hl("@punctuation", { fg = c.fg_dim })
hl("@punctuation.bracket", { fg = c.fg_dim })
hl("@comment", { fg = c.comment, italic = true })
hl("@tag", { fg = c.red })
hl("@tag.attribute", { fg = c.yellow })
hl("@tag.delimiter", { fg = c.fg_dim })

-- Common plugins
hl("TelescopeNormal", { fg = c.fg, bg = c.bg1 })
hl("TelescopeBorder", { fg = c.comment, bg = c.bg1 })
hl("TelescopePromptNormal", { fg = c.fg, bg = c.bg2 })
hl("TelescopePromptBorder", { fg = c.comment, bg = c.bg2 })
hl("TelescopePromptTitle", { fg = c.bg, bg = c.yellow, bold = true })
hl("TelescopeSelection", { fg = c.bright_white, bg = c.bg3 })
hl("TelescopeMatching", { fg = c.bright_yellow, bold = true })
hl("FzfLuaNormal", { fg = c.fg, bg = c.bg1 })
hl("FzfLuaBorder", { fg = c.comment, bg = c.bg1 })
hl("FzfLuaCursorLine", { fg = c.bright_white, bg = c.bg3 })
hl("CmpItemAbbrMatch", { fg = c.yellow, bold = true })
hl("CmpItemAbbrMatchFuzzy", { fg = c.yellow, bold = true })
hl("CmpItemKind", { fg = c.cyan })
hl("NeoTreeNormal", { fg = c.fg, bg = c.bg })
hl("NeoTreeNormalNC", { fg = c.fg_dim, bg = c.bg })
hl("NeoTreeDirectoryName", { fg = c.yellow })
hl("NeoTreeGitAdded", { fg = c.green })
hl("NeoTreeGitModified", { fg = c.blue })
hl("NeoTreeGitDeleted", { fg = c.red })
hl("IblIndent", { fg = c.bg3 })
hl("IblScope", { fg = c.comment })
