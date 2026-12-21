-- Ruby Blue for Neovim.
-- The colors follow themes/RubyBlue-color-theme.json (the VS Code theme), which is
-- the source of truth. tests/colorscheme_spec.lua compares this file with it.

vim.cmd("highlight clear")
if vim.g.syntax_on then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.o.termguicolors = true
vim.g.colors_name = "rubyblue"

-- Neovim has no alpha channel, so the translucent VS Code colors are blended
-- over the background here.
local c = {
  bg = "#112435",
  bg_dark = "#0d1b28",
  bg_line = "#16314a",
  bg_status = "#1c2a38",
  fg = "#f8f8f2",
  white = "#ffffff",
  gray = "#999999",
  gray_dark = "#555555",
  border = "#3e7087",
  blue = "#82c6e0",
  cyan = "#66d9ef",
  green = "#7bd827",
  lime = "#a6e22e",
  orange = "#f08047",
  param = "#fd971f",
  support = "#ff9d00",
  yellow = "#f4c20b",
  magenta = "#ff00ff",
  red = "#f44747",
  diff_red = "#f92672",
  diff_yellow = "#e6db74",
  sel = "#284a5e", -- #3e708780
  sel_dim = "#1f3c4f", -- #3e708750
  sel_strong = "#254559", -- #3e708770
  find = "#4a4c2a", -- #F4C20B40
  diff_add_bg = "#2f4a34", -- #A6E22E at 20 %
  diff_del_bg = "#3e2b39", -- #f44747 at 20 %
  diff_chg_bg = "#333c2f", -- #F4C20B at 15 %
  diff_text_bg = "#605b26", -- #F4C20B at 35 %
  linenr = "#858585", -- VS Code default, the theme does not set it
  linenr_cur = "#c6c6c6", -- VS Code default, the theme does not set it
}

local groups = {
  -- Editor
  Normal = { fg = c.fg, bg = c.bg },
  NormalNC = { link = "Normal" },
  EndOfBuffer = { fg = c.bg },
  Cursor = { fg = c.bg, bg = c.fg },
  CursorLine = { bg = c.bg_line },
  CursorColumn = { link = "CursorLine" },
  ColorColumn = { bg = c.bg_line },
  LineNr = { fg = c.linenr },
  CursorLineNr = { fg = c.linenr_cur },
  SignColumn = { bg = c.bg },
  CursorLineSign = { link = "SignColumn" },
  FoldColumn = { fg = c.gray_dark, bg = c.bg },
  Folded = { fg = c.gray, bg = c.bg_line },
  Visual = { bg = c.sel },
  VisualNOS = { link = "Visual" },
  Search = { bg = c.find },
  CurSearch = { fg = c.fg, bg = c.border },
  IncSearch = { link = "CurSearch" },
  Substitute = { link = "CurSearch" },
  MatchParen = { bg = c.sel_dim, bold = true },
  Whitespace = { fg = c.gray_dark },
  NonText = { fg = c.gray_dark },
  SpecialKey = { fg = c.gray_dark },
  Conceal = { fg = c.gray },
  WinSeparator = { fg = c.border },
  QuickFixLine = { bg = c.sel },
  Underlined = { fg = c.cyan, underline = true },
  Todo = { fg = c.yellow, bold = true },

  -- Floating windows and menus
  NormalFloat = { fg = c.fg, bg = c.bg_dark },
  FloatBorder = { fg = c.border, bg = c.bg_dark },
  FloatTitle = { fg = c.cyan, bg = c.bg_dark, bold = true },
  Pmenu = { fg = c.fg, bg = c.bg_dark },
  PmenuSel = { fg = c.fg, bg = c.border },
  PmenuMatch = { fg = c.cyan },
  PmenuMatchSel = { fg = c.cyan, bg = c.border },
  PmenuExtra = { fg = c.gray, bg = c.bg_dark },
  PmenuSbar = { bg = c.bg_dark },
  PmenuThumb = { bg = c.border },

  -- Status line, tab line, messages
  StatusLine = { fg = c.fg, bg = c.bg_status },
  StatusLineNC = { fg = c.gray, bg = c.bg_dark },
  WinBar = { fg = c.fg, bg = c.bg },
  WinBarNC = { fg = c.gray, bg = c.bg },
  TabLine = { fg = c.gray, bg = c.bg_dark },
  TabLineSel = { fg = c.fg, bg = c.bg },
  TabLineFill = { bg = c.bg_dark },
  Directory = { fg = c.cyan },
  Title = { fg = c.blue, bold = true },
  ErrorMsg = { fg = c.red },
  WarningMsg = { fg = c.yellow },
  MoreMsg = { fg = c.cyan },
  ModeMsg = { fg = c.fg },
  Question = { fg = c.cyan },

  -- Syntax
  Comment = { fg = c.gray },
  String = { fg = c.orange },
  Character = { fg = c.yellow },
  Number = { fg = c.blue },
  Float = { link = "Number" },
  Constant = { fg = c.yellow },
  Boolean = { link = "Constant" },
  Identifier = { fg = c.green },
  Function = { fg = c.lime },
  Statement = { fg = c.blue },
  Keyword = { link = "Statement" },
  Conditional = { link = "Statement" },
  Repeat = { link = "Statement" },
  Label = { link = "Statement" },
  Operator = { link = "Statement" },
  Exception = { link = "Statement" },
  PreProc = { fg = c.blue },
  Include = { link = "PreProc" },
  Define = { link = "PreProc" },
  Macro = { link = "PreProc" },
  Type = { fg = c.blue },
  StorageClass = { fg = c.magenta },
  Structure = { link = "StorageClass" },
  Typedef = { link = "StorageClass" },
  Tag = { fg = c.green },
  Special = { fg = c.cyan },
  SpecialChar = { fg = c.yellow },
  Delimiter = { fg = c.fg },
  Error = { fg = c.red },

  -- Treesitter
  ["@variable"] = { fg = c.green },
  ["@variable.builtin"] = { fg = c.green },
  ["@variable.member"] = { fg = c.green },
  ["@variable.parameter"] = { fg = c.param },
  ["@property"] = { fg = c.green },
  ["@constant"] = { fg = c.yellow },
  ["@constant.builtin"] = { fg = c.yellow },
  ["@boolean"] = { fg = c.yellow },
  ["@number"] = { fg = c.blue },
  ["@number.float"] = { fg = c.blue },
  ["@string"] = { fg = c.orange },
  ["@string.regexp"] = { fg = c.orange },
  ["@string.escape"] = { fg = c.yellow },
  ["@string.special.url"] = { fg = c.orange, underline = true },
  ["@function"] = { fg = c.lime },
  ["@function.call"] = { fg = c.lime },
  ["@function.method"] = { fg = c.lime },
  ["@function.method.call"] = { fg = c.lime },
  ["@function.builtin"] = { fg = c.support },
  ["@constructor"] = { fg = c.lime },
  ["@keyword"] = { fg = c.blue },
  ["@keyword.import"] = { fg = c.blue },
  ["@keyword.return"] = { fg = c.blue },
  ["@keyword.conditional"] = { fg = c.blue },
  ["@keyword.repeat"] = { fg = c.blue },
  ["@keyword.operator"] = { fg = c.blue },
  ["@keyword.exception"] = { fg = c.blue },
  ["@keyword.coroutine"] = { fg = c.blue },
  ["@operator"] = { fg = c.blue },
  -- VS Code "storage" scopes. @keyword.storage comes from queries/ in this repository.
  ["@keyword.type"] = { fg = c.magenta },
  ["@keyword.modifier"] = { fg = c.magenta },
  ["@keyword.function"] = { fg = c.magenta },
  ["@keyword.storage"] = { fg = c.magenta },
  ["@keyword.jsdoc"] = { fg = c.magenta }, -- @param
  ["@type"] = { fg = c.blue },
  ["@type.builtin"] = { fg = c.blue },
  ["@module"] = { fg = c.blue },
  ["@attribute"] = { fg = c.yellow },
  ["@tag"] = { fg = c.green },
  ["@tag.builtin"] = { fg = c.green },
  ["@tag.attribute"] = { fg = c.cyan },
  ["@tag.delimiter"] = { fg = c.white },
  ["@punctuation.delimiter"] = { fg = c.fg },
  ["@punctuation.bracket"] = { fg = c.fg },
  ["@comment"] = { fg = c.gray },
  ["@comment.documentation"] = { fg = c.gray },

  -- Treesitter, per language
  ["@property.css"] = { fg = c.blue },
  ["@property.scss"] = { fg = c.blue },
  ["@property.json"] = { fg = c.blue },
  ["@type.css"] = { fg = c.lime }, -- .class selector
  ["@constant.css"] = { fg = c.orange }, -- #id selector
  ["@type.scss"] = { fg = c.cyan }, -- .class selector, VS Code scopes it differently in SCSS
  ["@attribute.css"] = { fg = c.cyan }, -- :hover
  ["@attribute.scss"] = { fg = c.cyan },
  ["@function.css"] = { fg = c.support }, -- rgba()
  ["@function.scss"] = { fg = c.support },
  ["@keyword.modifier.css"] = { fg = c.blue }, -- !important
  ["@keyword.modifier.scss"] = { fg = c.blue },
  ["@keyword.function.scss"] = { fg = c.blue }, -- @function

  -- Markup and diff
  ["@markup.heading"] = { fg = c.blue, bold = true },
  ["@markup.raw"] = { fg = c.gray },
  ["@markup.link.label"] = { fg = c.yellow },
  ["@markup.link.url"] = { fg = c.orange, underline = true },
  ["@markup.list"] = { fg = c.green },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@diff.plus"] = { fg = c.lime },
  ["@diff.minus"] = { fg = c.diff_red },
  ["@diff.delta"] = { fg = c.diff_yellow },

  -- LSP semantic tokens (semanticTokenColors in the VS Code theme)
  ["@lsp.type.variable"] = { fg = c.green },
  ["@lsp.typemod.variable.readonly"] = { fg = c.cyan },
  ["@lsp.type.parameter"] = { fg = c.param },
  ["@lsp.type.function"] = { fg = c.lime },
  ["@lsp.typemod.function.defaultLibrary"] = { fg = c.yellow },
  ["@lsp.type.method"] = { fg = c.lime },
  ["@lsp.type.class"] = { fg = c.lime },
  ["@lsp.typemod.class.defaultLibrary"] = { fg = c.blue },
  ["@lsp.type.interface"] = { fg = c.white },
  ["@lsp.type.struct"] = { fg = c.lime },
  ["@lsp.type.type"] = { fg = c.blue },
  ["@lsp.type.typeParameter"] = { fg = c.param },
  ["@lsp.type.enum"] = { fg = c.yellow },
  ["@lsp.type.enumMember"] = { fg = c.cyan },
  ["@lsp.type.decorator"] = { fg = c.yellow },
  ["@lsp.type.property"] = { fg = c.green },
  ["@lsp.typemod.property.declaration"] = { fg = c.white },
  ["@lsp.typemod.property.readonly"] = { fg = c.green },
  ["@lsp.typemod.property.defaultLibrary"] = { fg = c.white },
  ["@lsp.type.namespace"] = { fg = c.blue },
  ["@lsp.type.keyword"] = { fg = c.blue },
  ["@lsp.type.string"] = { fg = c.orange },
  ["@lsp.type.number"] = { fg = c.blue },
  ["@lsp.type.regexp"] = { fg = c.orange },
  ["@lsp.type.operator"] = { fg = c.blue },
  ["@lsp.mod.deprecated"] = { strikethrough = true },

  -- Diagnostics
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.yellow },
  DiagnosticInfo = { fg = c.cyan },
  DiagnosticHint = { fg = c.gray },
  DiagnosticOk = { fg = c.lime },
  DiagnosticVirtualTextError = { link = "DiagnosticError" },
  DiagnosticVirtualTextWarn = { link = "DiagnosticWarn" },
  DiagnosticVirtualTextInfo = { link = "DiagnosticInfo" },
  DiagnosticVirtualTextHint = { link = "DiagnosticHint" },
  DiagnosticSignError = { link = "DiagnosticError" },
  DiagnosticSignWarn = { link = "DiagnosticWarn" },
  DiagnosticSignInfo = { link = "DiagnosticInfo" },
  DiagnosticSignHint = { link = "DiagnosticHint" },
  DiagnosticFloatingError = { link = "DiagnosticError" },
  DiagnosticFloatingWarn = { link = "DiagnosticWarn" },
  DiagnosticFloatingInfo = { link = "DiagnosticInfo" },
  DiagnosticFloatingHint = { link = "DiagnosticHint" },
  -- Terminals without undercurl draw a plain underline.
  DiagnosticUnderlineError = { sp = c.red, undercurl = true },
  DiagnosticUnderlineWarn = { sp = c.yellow, undercurl = true },
  DiagnosticUnderlineInfo = { sp = c.cyan, undercurl = true },
  DiagnosticUnderlineHint = { sp = c.gray, undercurl = true },
  DiagnosticUnnecessary = { fg = c.gray },
  DiagnosticDeprecated = { strikethrough = true },
  LspReferenceText = { bg = c.sel_dim },
  LspReferenceRead = { bg = c.sel_dim },
  LspReferenceWrite = { bg = c.sel_strong },
  LspSignatureActiveParameter = { fg = c.param, bold = true },
  LspInlayHint = { fg = c.gray },
  LspCodeLens = { fg = c.gray },

  -- Git and diff
  Added = { fg = c.lime },
  Changed = { fg = c.yellow },
  Removed = { fg = c.red },
  DiffAdd = { bg = c.diff_add_bg },
  DiffDelete = { bg = c.diff_del_bg },
  DiffChange = { bg = c.diff_chg_bg },
  DiffText = { bg = c.diff_text_bg },

  -- gitsigns.nvim
  GitSignsAdd = { link = "Added" },
  GitSignsChange = { link = "Changed" },
  GitSignsDelete = { link = "Removed" },
  GitSignsCurrentLineBlame = { fg = c.gray },

  -- diffview
  DiffviewFilePanelTitle = { fg = c.blue, bold = true },
  DiffviewStatusAdded = { fg = c.lime },
  DiffviewStatusUntracked = { fg = c.lime },
  DiffviewStatusModified = { fg = c.yellow },
  DiffviewStatusDeleted = { fg = c.red },
  DiffviewStatusUnmerged = { fg = c.orange },
  DiffviewStatusIgnored = { fg = c.gray_dark },

  -- which-key.nvim
  WhichKey = { fg = c.cyan },
  WhichKeyGroup = { fg = c.blue },
  WhichKeyDesc = { fg = c.fg },
  WhichKeySeparator = { fg = c.gray },

  -- blink.cmp
  BlinkCmpMenu = { link = "Pmenu" },
  BlinkCmpMenuBorder = { link = "FloatBorder" },
  BlinkCmpMenuSelection = { link = "PmenuSel" },
  BlinkCmpLabelMatch = { fg = c.cyan },
  BlinkCmpLabelDeprecated = { fg = c.gray, strikethrough = true },
  BlinkCmpKind = { fg = c.blue },
  BlinkCmpDocBorder = { link = "FloatBorder" },
  BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },

  -- fzf-lua. The FzfLuaFzf* groups color the list inside the picker and are
  -- used when fzf-lua runs with fzf_colors = true.
  FzfLuaNormal = { link = "NormalFloat" },
  FzfLuaBorder = { link = "FloatBorder" },
  FzfLuaTitle = { fg = c.cyan, bold = true },
  FzfLuaPreviewNormal = { link = "NormalFloat" },
  FzfLuaPreviewBorder = { link = "FloatBorder" },
  FzfLuaPreviewTitle = { fg = c.cyan, bold = true },
  FzfLuaCursorLine = { bg = c.border },
  FzfLuaSearch = { link = "Search" },
  FzfLuaFzfNormal = { fg = c.fg, bg = c.bg_dark },
  FzfLuaFzfCursorLine = { bg = c.border },
  FzfLuaFzfMatch = { fg = c.cyan },
  FzfLuaFzfPrompt = { fg = c.cyan },
  FzfLuaFzfPointer = { fg = c.cyan },
  FzfLuaFzfMarker = { fg = c.cyan },
  FzfLuaFzfBorder = { fg = c.border },
  FzfLuaFzfSeparator = { fg = c.border },
  FzfLuaFzfInfo = { fg = c.gray },
  FzfLuaFzfHeader = { fg = c.gray },
}

for name, opts in pairs(groups) do
  vim.api.nvim_set_hl(0, name, opts)
end

-- Neovim gives every @lsp.typemod.* group of a token the same priority, so
-- which one shows is arbitrary. In VS Code the later rule of semanticTokenColors
-- wins: for properties, defaultLibrary over readonly over declaration. Repeat
-- the winner at a higher priority.
local augroup = vim.api.nvim_create_augroup("rubyblue", { clear = true })
vim.api.nvim_create_autocmd("LspTokenUpdate", {
  group = augroup,
  callback = function(args)
    local token = args.data.token
    if token.type ~= "property" then
      return
    end
    local modifier = (token.modifiers.defaultLibrary and "defaultLibrary")
      or (token.modifiers.readonly and "readonly")
    if modifier then
      vim.lsp.semantic_tokens.highlight_token(
        token,
        args.buf,
        args.data.client_id,
        "@lsp.typemod.property." .. modifier
      )
    end
  end,
})
-- Stop when another colorscheme is loaded.
vim.api.nvim_create_autocmd("ColorSchemePre", {
  group = augroup,
  callback = function()
    vim.api.nvim_del_augroup_by_id(augroup)
  end,
})
