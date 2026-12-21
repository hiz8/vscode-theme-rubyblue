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

if failures > 0 then
  print(("FAILED %d of %d checks"):format(failures, total))
  os.exit(1)
end
print(("ok %d checks"):format(total))
os.exit(0)
