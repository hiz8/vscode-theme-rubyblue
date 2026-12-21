-- Checks colors/rubyblue.lua against themes/RubyBlue-color-theme.json.
-- Run from the repository root:
--   nvim --clean -l tests/colorscheme_spec.lua
-- Prints one line per failure, then "ok <n> checks" (exit 0) or "FAILED" (exit 1).

local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)

local theme = vim.json.decode(
  table.concat(vim.fn.readfile(root .. "/themes/RubyBlue-color-theme.json"), "\n")
)

local total, failures = 0, 0

local function fail(message)
  failures = failures + 1
  print("FAIL " .. message)
end

-- Normalizes "#abc", "#aabbcc" and "#aabbccff" to lowercase "#aabbcc".
local function norm(hex, where)
  local h = hex:lower():gsub("^#", "")
  if #h == 3 then
    h = h:gsub(".", "%0%0")
  elseif #h == 8 and h:sub(7) == "ff" then
    h = h:sub(1, 6)
  end
  assert(#h == 6, where .. ": cannot use " .. hex .. " directly (blend alpha first)")
  return "#" .. h
end

-- A key of "colors".
local function ui(key)
  local value = theme.colors[key]
  assert(type(value) == "string", "colors." .. key .. " is not set in the theme JSON")
  return norm(value, "colors." .. key)
end

-- The foreground of the "tokenColors" entry with exactly this scope.
local function tok(scope)
  for _, entry in ipairs(theme.tokenColors) do
    local scopes = type(entry.scope) == "table" and entry.scope or { entry.scope }
    if vim.tbl_contains(scopes, scope) and entry.settings.foreground then
      return norm(entry.settings.foreground, "tokenColors " .. scope)
    end
  end
  error("tokenColors has no foreground for scope " .. scope)
end

-- A key of "semanticTokenColors".
local function sem(key)
  local value = theme.semanticTokenColors[key]
  assert(type(value) == "string", "semanticTokenColors." .. key .. " is not a color")
  return norm(value, "semanticTokenColors." .. key)
end

-- attr is "fg", "bg", "sp" or a style key such as "undercurl".
local function check(group, attr, expected)
  total = total + 1
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  local actual = hl[attr]
  if type(actual) == "number" then
    actual = ("#%06x"):format(actual)
  end
  if actual ~= expected then
    fail(("%s %s: expected %s, got %s"):format(group, attr, tostring(expected), tostring(actual)))
  end
end

local function check_all(names, attr, expected)
  for _, name in ipairs(names) do
    check(name, attr, expected)
  end
end

local function expect(label, actual, expected)
  total = total + 1
  if actual ~= expected then
    fail(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
  end
end

-- Values the JSON cannot give: alpha colors blended over editor.background,
-- and choices for keys that are null in the JSON.
local ruling = {
  sel = "#284a5e", -- editor.selectionBackground #3e708780
  sel_dim = "#1f3c4f", -- #3e708750
  sel_strong = "#254559", -- editor.wordHighlightStrongBackground #3e708770
  find = "#4a4c2a", -- editor.findMatchHighlightBackground #F4C20B40
  diff_add_bg = "#2f4a34",
  diff_del_bg = "#3e2b39",
  diff_chg_bg = "#333c2f",
  diff_text_bg = "#605b26",
  linenr = "#858585",
  linenr_cur = "#c6c6c6",
  gray = "#999999",
  blue = "#82c6e0",
}

-- Loading, also twice and after another colorscheme.
vim.cmd.colorscheme("default")
vim.cmd.colorscheme("rubyblue")
vim.cmd.colorscheme("rubyblue")
expect("vim.g.colors_name", vim.g.colors_name, "rubyblue")
expect("vim.o.background", vim.o.background, "dark")
expect("vim.o.termguicolors", vim.o.termguicolors, true)

-- Editor UI
check("Normal", "fg", ui("editor.foreground"))
check("Normal", "bg", ui("editor.background"))
check_all({ "NormalFloat", "Pmenu" }, "bg", ui("editorWidget.background"))
check("FloatBorder", "fg", ui("editorWidget.border"))
check("PmenuSel", "bg", ui("editorSuggestWidget.selectedBackground"))
check("PmenuMatch", "fg", ui("editorSuggestWidget.highlightForeground"))
check("CursorLine", "bg", ui("editor.lineHighlightBackground"))
check("LineNr", "fg", ruling.linenr)
check("CursorLineNr", "fg", ruling.linenr_cur)
check("SignColumn", "bg", ui("editorGutter.background"))
check("Visual", "bg", ruling.sel)
check("Search", "bg", ruling.find)
check_all({ "CurSearch", "IncSearch" }, "bg", ui("editor.findMatchBackground"))
check("MatchParen", "bg", ruling.sel_dim)
check("StatusLine", "bg", ui("statusBar.background"))
check("StatusLineNC", "bg", ui("statusBar.inactiveBackground"))
check("WinSeparator", "fg", ui("editorGroup.border"))
check_all({ "Whitespace", "NonText" }, "fg", ui("editorWhitespace.foreground"))
check("Directory", "fg", ui("symbolIcon.folderForeground"))
check("ErrorMsg", "fg", ui("editorError.foreground"))
check("WarningMsg", "fg", ui("editorWarning.foreground"))

-- Base syntax
check("Comment", "fg", tok("comment"))
check("String", "fg", tok("string"))
check_all({ "Number", "Float" }, "fg", tok("constant.numeric"))
check_all({ "Constant", "Boolean", "Character" }, "fg", tok("constant.language"))
check("Identifier", "fg", tok("variable"))
check("Function", "fg", tok("entity.name.function"))
check_all(
  { "Statement", "Keyword", "Conditional", "Repeat", "Operator", "Include", "PreProc", "Exception" },
  "fg",
  tok("keyword")
)
check("Type", "fg", tok("support.type"))
check_all({ "StorageClass", "Structure", "Typedef" }, "fg", tok("storage.type"))
check("Tag", "fg", tok("entity.name.tag"))
check("Special", "fg", tok("support.constant"))
check("Delimiter", "fg", ui("editor.foreground"))
check("Error", "fg", tok("invalid"))
check("Title", "fg", tok("markup.heading"))

-- Treesitter captures
check_all({ "@variable", "@variable.builtin", "@variable.member", "@property" }, "fg", tok("variable"))
check("@variable.parameter", "fg", tok("variable.parameter"))
check_all(
  { "@constant", "@constant.builtin", "@boolean", "@string.escape" },
  "fg",
  tok("constant.language")
)
check_all({ "@number", "@number.float" }, "fg", tok("constant.numeric"))
check_all({ "@string", "@string.regexp" }, "fg", tok("string"))
check_all(
  { "@function", "@function.call", "@function.method", "@function.method.call", "@constructor" },
  "fg",
  tok("entity.name.function")
)
check("@function.builtin", "fg", tok("support.function"))
check_all({
  "@keyword",
  "@keyword.import",
  "@keyword.return",
  "@keyword.conditional",
  "@keyword.repeat",
  "@keyword.operator",
  "@keyword.exception",
  "@keyword.coroutine",
  "@operator",
}, "fg", tok("keyword"))
check_all(
  { "@keyword.type", "@keyword.modifier", "@keyword.function", "@keyword.storage" },
  "fg",
  tok("storage.type")
)
check_all({ "@type", "@type.builtin", "@module" }, "fg", tok("support.type"))
check("@attribute", "fg", sem("decorator"))
check_all({ "@tag", "@tag.builtin" }, "fg", tok("entity.name.tag"))
check("@tag.attribute", "fg", tok("entity.other.attribute-name"))
check("@tag.delimiter", "fg", tok("meta.tag"))
check_all({ "@punctuation.delimiter", "@punctuation.bracket" }, "fg", ui("editor.foreground"))
check_all({ "@comment", "@comment.documentation" }, "fg", tok("comment"))
check_all({ "@property.css", "@property.scss", "@property.json" }, "fg", tok("support.type"))
check("@type.css", "fg", tok("meta.selector.css entity.other.attribute-name.class"))
check("@constant.css", "fg", tok("meta.selector.css entity.other.attribute-name.id"))
check("@markup.heading", "fg", tok("markup.heading"))
check("@markup.raw", "fg", tok("markup.inline.raw"))
check("@markup.link.label", "fg", tok("string.other.link.description.markdown"))
check_all({ "@markup.link.url", "@string.special.url" }, "fg", tok("markup.underline.link"))
check_all({ "@markup.link.url", "@string.special.url" }, "underline", true)
check("@markup.list", "fg", tok("markup.list"))
check("@diff.plus", "fg", tok("markup.inserted"))
check("@diff.minus", "fg", tok("markup.deleted"))
check("@diff.delta", "fg", tok("markup.changed"))
check("@markup.strong", "bold", true)
check("@markup.italic", "italic", true)
check("@markup.strikethrough", "strikethrough", true)

-- LSP semantic tokens: every key of semanticTokenColors must be mapped.
-- "type" -> @lsp.type.type, "type.modifier" -> @lsp.typemod.type.modifier
for key, value in pairs(theme.semanticTokenColors) do
  if key == "*.deprecated" then
    check("@lsp.mod.deprecated", "strikethrough", value.strikethrough)
  elseif key:find(".", 1, true) then
    check("@lsp.typemod." .. key, "fg", sem(key))
  else
    check("@lsp.type." .. key, "fg", sem(key))
  end
end

-- queries/: the keywords that VS Code scopes as "storage" get @keyword.storage.
-- Needs the typescript parser and the nvim-treesitter base queries.
do
  local data = vim.fn.stdpath("data")
  local parser = data .. "/site/parser/typescript.so"
  local base_queries = data .. "/lazy/nvim-treesitter/runtime"
  if vim.uv.fs_stat(parser) and vim.uv.fs_stat(base_queries) then
    vim.opt.runtimepath:append(base_queries)
    vim.treesitter.language.add("typescript", { path = parser })
    local source = table.concat({
      "import type { A } from 'a';",
      "type T = string;",
      "class C extends B implements A {",
      "  static create() { const x = 1; let y = 2; var z = 3; return new C(); }",
      "}",
    }, "\n")
    local tree = vim.treesitter.get_string_parser(source, "typescript"):parse()[1]
    local query = vim.treesitter.query.get("typescript", "highlights")
    -- The highlighter shows the last capture of a node, so keep the last one.
    local last = {}
    for id, node in query:iter_captures(tree:root(), source) do
      local row, col = node:range()
      local text = vim.treesitter.get_node_text(node, source)
      last[("%d:%d:%s"):format(row, col, text)] = query.captures[id]
    end
    for position, capture in pairs({
      ["1:0:type"] = "keyword.storage",
      ["2:8:extends"] = "keyword.storage",
      ["2:18:implements"] = "keyword.storage",
      ["3:2:static"] = "keyword.storage",
      ["3:20:const"] = "keyword.storage",
      ["3:33:let"] = "keyword.storage",
      ["3:44:var"] = "keyword.storage",
      ["0:7:type"] = "keyword", -- "import type" stays a plain keyword, as in VS Code
      ["2:0:class"] = "keyword.type",
    }) do
      expect("capture at " .. position, last[position], capture)
    end
  else
    print("skip: query checks need the typescript parser and nvim-treesitter")
  end
end

-- Diagnostics
for name, key in pairs({
  Error = "editorError.foreground",
  Warn = "editorWarning.foreground",
  Info = "editorInfo.foreground",
  Hint = "editorHint.foreground",
}) do
  check("Diagnostic" .. name, "fg", ui(key))
  check("DiagnosticVirtualText" .. name, "fg", ui(key))
  check("DiagnosticSign" .. name, "fg", ui(key))
  check("DiagnosticUnderline" .. name, "sp", ui(key))
  check("DiagnosticUnderline" .. name, "undercurl", true)
end
check("DiagnosticUnnecessary", "fg", ruling.gray)
check_all({ "LspReferenceText", "LspReferenceRead" }, "bg", ruling.sel_dim)
check("LspReferenceWrite", "bg", ruling.sel_strong)

-- Git and diff
check_all({ "Added", "GitSignsAdd" }, "fg", ui("editorGutter.addedBackground"))
check_all({ "Changed", "GitSignsChange" }, "fg", ui("editorGutter.modifiedBackground"))
check_all({ "Removed", "GitSignsDelete" }, "fg", ui("editorGutter.deletedBackground"))
check("GitSignsCurrentLineBlame", "fg", ui("editorCodeLens.foreground"))
check("DiffAdd", "bg", ruling.diff_add_bg)
check("DiffDelete", "bg", ruling.diff_del_bg)
check("DiffChange", "bg", ruling.diff_chg_bg)
check("DiffText", "bg", ruling.diff_text_bg)
check_all(
  { "DiffviewStatusAdded", "DiffviewStatusUntracked" },
  "fg",
  ui("gitDecoration.untrackedResourceForeground")
)
check("DiffviewStatusModified", "fg", ui("gitDecoration.modifiedResourceForeground"))
check("DiffviewStatusDeleted", "fg", ui("gitDecoration.deletedResourceForeground"))
check("DiffviewStatusUnmerged", "fg", ui("gitDecoration.conflictingResourceForeground"))
check("DiffviewStatusIgnored", "fg", ui("gitDecoration.ignoredResourceForeground"))
check("DiffviewFilePanelTitle", "fg", ruling.blue)

-- which-key.nvim
check("WhichKey", "fg", ui("list.highlightForeground"))
check("WhichKeyGroup", "fg", ruling.blue)
check("WhichKeyDesc", "fg", ui("editor.foreground"))
check("WhichKeySeparator", "fg", ruling.gray)

-- blink.cmp
check("BlinkCmpMenu", "bg", ui("editorSuggestWidget.background"))
check_all(
  { "BlinkCmpMenuBorder", "BlinkCmpDocBorder", "BlinkCmpSignatureHelpBorder" },
  "fg",
  ui("editorSuggestWidget.border")
)
check("BlinkCmpMenuSelection", "bg", ui("editorSuggestWidget.selectedBackground"))
check("BlinkCmpLabelMatch", "fg", ui("editorSuggestWidget.highlightForeground"))
check("BlinkCmpLabelDeprecated", "strikethrough", true)
check("BlinkCmpKind", "fg", ruling.blue)

-- fzf-lua (the FzfLuaFzf* groups are used when fzf_colors = true)
check_all({ "FzfLuaNormal", "FzfLuaPreviewNormal" }, "bg", ui("quickInput.background"))
check_all({ "FzfLuaBorder", "FzfLuaPreviewBorder" }, "fg", ui("pickerGroup.border"))
check_all({ "FzfLuaTitle", "FzfLuaPreviewTitle" }, "fg", ui("pickerGroup.foreground"))
check("FzfLuaCursorLine", "bg", ui("quickInputList.focusBackground"))
check("FzfLuaSearch", "bg", ruling.find)
check("FzfLuaFzfNormal", "fg", ui("quickInput.foreground"))
check("FzfLuaFzfNormal", "bg", ui("quickInput.background"))
check("FzfLuaFzfCursorLine", "bg", ui("quickInputList.focusBackground"))
check("FzfLuaFzfMatch", "fg", ui("list.highlightForeground"))
check_all(
  { "FzfLuaFzfPrompt", "FzfLuaFzfPointer", "FzfLuaFzfMarker" },
  "fg",
  ui("pickerGroup.foreground")
)
check_all({ "FzfLuaFzfBorder", "FzfLuaFzfSeparator" }, "fg", ui("pickerGroup.border"))
check_all({ "FzfLuaFzfInfo", "FzfLuaFzfHeader" }, "fg", ruling.gray)

-- A misspelled plugin group is silently ignored, so every plugin group that
-- colors/rubyblue.lua defines must occur in the installed plugin's sources.
-- Plugins that build names from a prefix are matched by the rest of the name.
do
  local colorscheme = table.concat(vim.fn.readfile(root .. "/colors/rubyblue.lua"), "\n")
  for prefix, plugin in pairs({
    GitSigns = "gitsigns.nvim",
    Diffview = "diffview-plus.nvim",
    WhichKey = "which-key.nvim",
    BlinkCmp = "blink.cmp",
    FzfLua = "fzf-lua",
  }) do
    local dir = vim.fn.stdpath("data") .. "/lazy/" .. plugin .. "/lua"
    if vim.uv.fs_stat(dir) then
      local parts = {}
      for _, file in ipairs(vim.fn.globpath(dir, "**/*.lua", false, true)) do
        parts[#parts + 1] = table.concat(vim.fn.readfile(file), "\n")
      end
      local source = table.concat(parts, "\n")
      local defined = 0
      for name in colorscheme:gmatch("%f[%w](" .. prefix .. "%w*) = ") do
        defined = defined + 1
        local rest = name:sub(#prefix + 1)
        local known = source:find(name, 1, true)
          or (rest ~= "" and source:find("%f[%w]" .. rest .. "%f[%W]"))
        expect(name .. " exists in " .. plugin, known ~= nil, true)
      end
      expect(prefix .. "* groups defined", defined > 0, true)
    else
      print("skip: " .. plugin .. " is not installed, group names not checked")
    end
  end
end

if failures > 0 then
  print(("FAILED %d of %d checks"):format(failures, total))
  os.exit(1)
end
print(("ok %d checks"):format(total))
os.exit(0)
