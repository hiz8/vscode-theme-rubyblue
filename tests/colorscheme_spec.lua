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

if failures > 0 then
  print(("FAILED %d of %d checks"):format(failures, total))
  os.exit(1)
end
print(("ok %d checks"):format(total))
os.exit(0)
