# Neovim Colorscheme Port Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Neovim colorscheme `rubyblue` to this repository so that `hiz8/vscode-theme-rubyblue` can be installed with lazy.nvim and shows the same colors as the VS Code theme.

**Architecture:** One hand-written file, `colors/rubyblue.lua`, holds a palette table and a highlight-group table and applies them with `nvim_set_hl`. `themes/RubyBlue-color-theme.json` stays the source of truth: a committed spec (`tests/colorscheme_spec.lua`) loads the colorscheme in a clean headless Neovim and compares each group with the value read from the JSON, so the two files cannot drift apart silently. Nothing is generated and nothing is published to the Marketplace.

**Tech Stack:** Neovim 0.13 Lua API (`nvim_set_hl`, `nvim_get_hl`, `vim.json`), treesitter capture names of nvim-treesitter `main`, LSP semantic token groups (`@lsp.*`).

**Spec:** `/home/hiz/work/dotfiles/docs/nvim_フロントエンド設定_設計.md` (section 「テーマ（目標 3）」) and `/home/hiz/work/dotfiles/docs/nvim_設定_手順表.md` (step 7). Both live in the dotfiles repository and are not tracked there, so the requirements this plan depends on are restated below. The hand-off prompt the spec mentions (`claude/テーマ移植_引き継ぎプロンプト.md`) was not found on this machine.

## Global Constraints

- Colorscheme name is `rubyblue` (`:colorscheme rubyblue`), dark only.
- Colors come from `themes/RubyBlue-color-theme.json`. Do not change that file. Do not change `package.json`, do not bump the version, do not tag, do not publish.
- New Neovim files must not ship in the VSIX: `.vscodeignore` lists `colors/`, `tests/` and `queries/`.
- No icons and no dependency on other plugins. The colorscheme must load with `nvim --clean`.
- Line endings: LF, 2-space indentation, final newline. (`CLAUDE.md` and `.editorconfig` say CRLF, but every tracked file is LF; follow the files. Ruling of this plan; Task 1 adds an `.editorconfig` override for the new file types.)
- Neovim has no alpha channel. Every `#RRGGBBAA` value is pre-blended over the background `#112435`; the blended values are fixed in the palette table below.
- Work on branch `feat/nvim-colorscheme`. Commit messages and the PR are in English. Do not push and do not open the PR without the user's go-ahead (the user pushes; SSH push is not available to the agent).
- Leave the untracked `docs/dotfiles_nvim_引き継ぎプロンプト.md` and its `:Zone.Identifier` file alone; never stage them.
- Run Neovim only as `"$NVIM" --clean ...` with `NVIM="$HOME/.local/share/herdr-nvim/nvim/v0.13.0-nvim-linux-x86_64/bin/nvim"`. In Tasks 1–4, never start it with the user's real config (it could rewrite the dotfiles `lazy-lock.json`). Task 5 is the only place the real config is used, and the user runs it.
- Plugin sources for looking up highlight group names are in `~/.local/share/nvim/lazy/` (read-only reference).

## Palette (fixed values)

| Name | Hex | Source |
|---|---|---|
| `bg` | `#112435` | `editor.background` |
| `bg_dark` | `#0d1b28` | `editorWidget.background`, `sideBar.background` |
| `bg_line` | `#16314a` | `editor.lineHighlightBackground` |
| `bg_status` | `#1c2a38` | `statusBar.background` |
| `fg` | `#f8f8f2` | `editor.foreground` |
| `white` | `#ffffff` | `meta.tag`, semantic `interface` |
| `gray` | `#999999` | `comment` |
| `gray_dark` | `#555555` | `editorWhitespace.foreground` |
| `border` | `#3e7087` | `focusBorder`, `editorWidget.border` |
| `blue` | `#82c6e0` | `keyword` |
| `cyan` | `#66d9ef` | `entity.other.attribute-name`, `editorInfo.foreground` |
| `green` | `#7bd827` | `variable` |
| `lime` | `#a6e22e` | `entity.name.function` |
| `orange` | `#f08047` | `string` |
| `param` | `#fd971f` | `variable.parameter` |
| `support` | `#ff9d00` | `support.function` |
| `yellow` | `#f4c20b` | `constant.language` |
| `magenta` | `#ff00ff` | `storage`, `storage.type` |
| `red` | `#f44747` | `editorError.foreground` |
| `diff_red` | `#f92672` | `markup.deleted` |
| `diff_yellow` | `#e6db74` | `markup.changed` |
| `sel` | `#284a5e` | `editor.selectionBackground` `#3e708780` blended |
| `sel_dim` | `#1f3c4f` | `#3e708750` blended (word highlight, bracket match) |
| `sel_strong` | `#254559` | `#3e708770` blended (`wordHighlightStrongBackground`) |
| `find` | `#4a4c2a` | `editor.findMatchHighlightBackground` `#F4C20B40` blended |
| `diff_add_bg` | `#2f4a34` | ruling: `#A6E22E` at 20 % |
| `diff_del_bg` | `#3e2b39` | ruling: `#f44747` at 20 % |
| `diff_chg_bg` | `#333c2f` | ruling: `#F4C20B` at 15 % |
| `diff_text_bg` | `#605b26` | ruling: `#F4C20B` at 35 % |
| `linenr` | `#858585` | ruling: VS Code dark default (`editorLineNumber.foreground` is `null`) |
| `linenr_cur` | `#c6c6c6` | ruling: VS Code dark default (active line number) |

Rulings above exist because the JSON has `null` for line numbers and for every `diffEditor.*` key. They are the items the user checks by eye in Task 5.

## Review Focus

- **JSON and Lua drift apart.** A later color change in the JSON must fail the spec until the Lua is updated. The spec reads expected values from the JSON, not from literals (Task 1, Step 1).
- **Loading twice or after another colorscheme leaves stale groups.** `:colorscheme default | colorscheme rubyblue | colorscheme rubyblue` must end with `vim.g.colors_name == "rubyblue"`, `vim.o.background == "dark"` and the same `Normal` (Task 1, Step 1).
- **A misspelled plugin highlight group is silently ignored.** Every plugin group the file defines must occur in that plugin's installed source (Task 3, Step 1).
- **Neovim files leak into the VSIX.** `npx @vscode/vsce ls` must list nothing under `colors/`, `tests/` or `queries/` (Task 4, Step 3).
- **Semantic tokens paint over treesitter in ways the spec cannot see** (a property that is both `declaration` and `readonly`, undercurl support in the Herdr terminal, diff readability). Headless checks cannot cover these; the user compares against VS Code in Task 5.

---

### Task 1: Colorscheme skeleton, editor UI and base syntax groups

**Files:**
- Create: `colors/rubyblue.lua`
- Create: `tests/colorscheme_spec.lua`
- Modify: `.vscodeignore` (add `colors/`, `tests/` and `queries/` under "Development files")
- Modify: `.editorconfig` (add a `[*.{lua,scm}]` section with `end_of_line = lf`; without it, editors that honor `.editorconfig`, including Neovim itself, rewrite the new files as CRLF on save)

**Interfaces:**
- Produces: `colors/rubyblue.lua` with two local tables, `local c = { ... }` (the palette above, keys exactly as named) and `local groups = { ... }` (`[group] = nvim_set_hl opts`), applied in one loop. Later tasks only add entries to `groups`.
- Produces: `tests/colorscheme_spec.lua` with helpers `ui(key)`, `tok(scope)`, `sem(key)` (each returns a lowercase `#rrggbb` from the JSON; `tok` matches an entry whose `scope` equals the string or whose scope list contains it; 3- and 8-digit hex are normalized to 6 digits) and `check(group, attr, expected)` where `attr` is `"fg"`, `"bg"`, `"sp"` or a boolean style key such as `"undercurl"`. `check` resolves links with `nvim_get_hl(0, { name = group, link = false })`. The script prints one line per failure, then `ok <n> checks` and exits 0, or exits 1 if any check failed. Later tasks only add `check` lines.

- [ ] **Step 0: Create the branch**

  Run: `git switch -c feat/nvim-colorscheme master`
  Expected: `Switched to a new branch 'feat/nvim-colorscheme'`. Untracked files in `docs/` stay untracked.

- [ ] **Step 1: Write the failing spec**

  The spec prepends the current directory to `runtimepath`, runs `vim.cmd.colorscheme("rubyblue")` and asserts:

  - Reload safety: after `colorscheme default`, then `rubyblue` twice, `vim.g.colors_name == "rubyblue"`, `vim.o.background == "dark"`, `vim.o.termguicolors == true`.
  - UI, expected from `ui(...)` unless a palette ruling is named:

    | Group | Attr | Expected |
    |---|---|---|
    | `Normal` | fg / bg | `editor.foreground` / `editor.background` |
    | `NormalFloat`, `Pmenu` | bg | `editorWidget.background` |
    | `FloatBorder` | fg | `editorWidget.border` |
    | `PmenuSel` | bg | `editorSuggestWidget.selectedBackground` |
    | `PmenuMatch` | fg | `editorSuggestWidget.highlightForeground` |
    | `CursorLine` | bg | `editor.lineHighlightBackground` |
    | `LineNr` / `CursorLineNr` | fg | `linenr` / `linenr_cur` |
    | `SignColumn` | bg | `editorGutter.background` |
    | `Visual` | bg | `sel` |
    | `Search` | bg | `find` |
    | `CurSearch`, `IncSearch` | bg | `editor.findMatchBackground` |
    | `MatchParen` | bg | `sel_dim` |
    | `StatusLine` / `StatusLineNC` | bg | `statusBar.background` / `statusBar.inactiveBackground` |
    | `WinSeparator` | fg | `editorGroup.border` |
    | `Whitespace`, `NonText` | fg | `editorWhitespace.foreground` |
    | `Directory` | fg | `symbolIcon.folderForeground` |
    | `ErrorMsg` / `WarningMsg` | fg | `editorError.foreground` / `editorWarning.foreground` |

  - Base syntax, expected from `tok(...)`:

    | Group | Expected scope |
    |---|---|
    | `Comment` | `comment` |
    | `String` | `string` |
    | `Number`, `Float` | `constant.numeric` |
    | `Constant`, `Boolean`, `Character` | `constant.language` |
    | `Identifier` | `variable` |
    | `Function` | `entity.name.function` |
    | `Statement`, `Keyword`, `Conditional`, `Repeat`, `Operator`, `Include`, `PreProc`, `Exception` | `keyword` |
    | `Type` | `support.type` |
    | `StorageClass`, `Structure`, `Typedef` | `storage.type` |
    | `Tag` | `entity.name.tag` |
    | `Special` | `support.constant` |
    | `Delimiter` | `ui("editor.foreground")` |
    | `Error` | `invalid` |
    | `Title` | `markup.heading` |

- [ ] **Step 2: Run the spec and confirm it fails**

  Run (repo root): `"$NVIM" --clean -l tests/colorscheme_spec.lua; echo "rc=$?"`
  Expected: an error that colorscheme `rubyblue` is not found, `rc` not 0.

- [ ] **Step 3: Implement `colors/rubyblue.lua`**

  Header order: `vim.cmd("highlight clear")`, reset syntax if `vim.g.syntax_on`, `vim.o.background = "dark"`, `vim.o.termguicolors = true`, `vim.g.colors_name = "rubyblue"`. Then the palette, the `groups` table with every group from Step 1, and the loop. Besides the asserted groups, also set these from the same palette so no default-theme color remains in the editor area: `FloatTitle`, `PmenuSbar`, `PmenuThumb`, `CursorLineSign`, `FoldColumn`, `Folded`, `ColorColumn`, `TabLine`, `TabLineSel`, `TabLineFill`, `WinBar`, `WinBarNC`, `VisualNOS`, `Substitute`, `QuickFixLine`, `Question`, `MoreMsg`, `ModeMsg`, `Conceal`, `SpecialKey`, `EndOfBuffer`, `Cursor`, `Underlined`, `Todo`. Terminal ANSI colors are `null` in the JSON: do not set `vim.g.terminal_color_*`.

- [ ] **Step 4: Run the spec and confirm it passes**

  Run: `"$NVIM" --clean -l tests/colorscheme_spec.lua; echo "rc=$?"`
  Expected: `ok <n> checks`, `rc=0`.

- [ ] **Step 5: Update `.vscodeignore` and `.editorconfig` as listed under Files, then commit**

  Commit title: `feat: add Neovim colorscheme skeleton with editor and base syntax colors`

---

### Task 2: Treesitter captures and LSP semantic tokens

**Files:**
- Modify: `colors/rubyblue.lua` (`groups`)
- Modify: `tests/colorscheme_spec.lua`
- Create: `queries/ecma/highlights.scm`, `queries/typescript/highlights.scm`

**Interfaces:**
- Consumes: `c`, `groups`, `check`, `tok`, `sem`, `ui` from Task 1.

- [ ] **Step 1: Add failing checks**

  Treesitter (fg, expected from `tok(...)` unless noted):

  | Capture | Expected |
  |---|---|
  | `@variable`, `@variable.builtin`, `@variable.member`, `@property` | `variable` |
  | `@variable.parameter` | `variable.parameter` |
  | `@constant`, `@constant.builtin`, `@boolean`, `@string.escape` | `constant.language` |
  | `@number`, `@number.float` | `constant.numeric` |
  | `@string`, `@string.regexp` | `string` |
  | `@function`, `@function.call`, `@function.method`, `@function.method.call`, `@constructor` | `entity.name.function` |
  | `@function.builtin` | `support.function` |
  | `@keyword`, `@keyword.import`, `@keyword.return`, `@keyword.conditional`, `@keyword.repeat`, `@keyword.operator`, `@keyword.exception`, `@keyword.coroutine`, `@operator` | `keyword` |
  | `@keyword.type`, `@keyword.modifier`, `@keyword.function` | `storage.type` |
  | `@type`, `@type.builtin`, `@module` | `support.type` |
  | `@attribute` | `sem("decorator")` |
  | `@tag`, `@tag.builtin` | `entity.name.tag` |
  | `@tag.attribute` | `entity.other.attribute-name` |
  | `@tag.delimiter` | `meta.tag` |
  | `@punctuation.delimiter`, `@punctuation.bracket` | `ui("editor.foreground")` |
  | `@comment`, `@comment.documentation` | `comment` |
  | `@property.css`, `@property.scss`, `@property.json` | `support.type` |
  | `@type.css` | `meta.selector.css entity.other.attribute-name.class` |
  | `@constant.css` | `meta.selector.css entity.other.attribute-name.id` |
  | `@markup.heading` | `markup.heading` |
  | `@markup.raw` | `markup.inline.raw` |
  | `@markup.link.label` | `string.other.link.description.markdown` |
  | `@markup.link.url`, `@string.special.url` | `markup.underline.link` (also `underline == true`) |
  | `@markup.list` | `markup.list` |
  | `@diff.plus` / `@diff.minus` / `@diff.delta` | `markup.inserted` / `markup.deleted` / `markup.changed` |

  Also `@markup.strong` bold, `@markup.italic` italic, `@markup.strikethrough` strikethrough.

  Semantic tokens: for each key of `semanticTokenColors` except `*.deprecated`, `check` the mapped group against `sem(key)`. A key without a dot maps to `@lsp.type.<key>`; `a.b` maps to `@lsp.typemod.a.b`. Generate these checks by looping over the JSON keys so a new JSON key fails the spec. `*.deprecated` maps to `@lsp.mod.deprecated` with `strikethrough == true`.

- [ ] **Step 2: Run the spec and confirm the new checks fail**

  Run: `"$NVIM" --clean -l tests/colorscheme_spec.lua; echo "rc=$?"`
  Expected: one failure line per new check, `rc=1`.

- [ ] **Step 3: Add the groups to `colors/rubyblue.lua`**

  Rulings the implementer cannot derive from the JSON:
  - TextMate `storage` (magenta) has no single treesitter equivalent. Magenta goes to `@keyword.type` (`class`, `interface`, `enum`, `namespace`), `@keyword.modifier` (`readonly`, `private`, `protected`, `public`, `abstract`) and `@keyword.function`.
  - **Decided on 2026-12-22: Option B.** in the installed queries `const`, `let`, `var`, `static`, `extends` (ecma) and `implements`, `type`, `declare`, `override` (typescript) are plain `@keyword`, so they would be blue, while VS Code shows them in magenta (`images/preview.png`, lines 6, 25, 26).
    - Option A: accept the difference. No extra files.
    - Option B (chosen by the user): ship `queries/ecma/highlights.scm` and `queries/typescript/highlights.scm`, each starting with `;; extends` and capturing exactly the keywords above as `@keyword.storage`, and set `@keyword.storage` to `tok("storage.type")`. Other colorschemes fall back to `@keyword`, so they see no change. The spec then parses a TypeScript sample with `vim.treesitter.get_string_parser` (skip with a message when the `typescript` parser is not installed) and asserts that `const`, `static` and `implements` carry the `keyword.storage` capture.
  - Known difference, not ported: the `underline` of `entity.name.class` and the `italic underline` of `entity.other.inherited-class` (`User` after `implements` in the preview). Treesitter does not mark the inherited class.
  - Every capture not listed keeps Neovim's default link to the base groups from Task 1.

- [ ] **Step 4: Run the spec and confirm it passes**

  Expected: `ok <n> checks`, `rc=0`.

- [ ] **Step 5: Commit**

  Commit title: `feat: map treesitter captures and LSP semantic tokens in the Neovim colorscheme`

---

### Task 3: Diagnostics, git, diff and plugin groups

**Files:**
- Modify: `colors/rubyblue.lua` (`groups`)
- Modify: `tests/colorscheme_spec.lua`

**Interfaces:**
- Consumes: `c`, `groups`, `check`, `ui` from Task 1.

- [ ] **Step 1: Add failing checks**

  | Group | Attr | Expected |
  |---|---|---|
  | `DiagnosticError` / `Warn` / `Info` / `Hint` | fg | `editorError.foreground` / `editorWarning.foreground` / `editorInfo.foreground` / `editorHint.foreground` |
  | `DiagnosticUnderlineError` / `Warn` / `Info` / `Hint` | sp, `undercurl` | same four colors, `true` |
  | `DiagnosticUnnecessary` | fg | `gray` |
  | `LspReferenceText`, `LspReferenceRead` | bg | `sel_dim` |
  | `LspReferenceWrite` | bg | `sel_strong` |
  | `Added`, `GitSignsAdd` | fg | `editorGutter.addedBackground` |
  | `Changed`, `GitSignsChange` | fg | `editorGutter.modifiedBackground` |
  | `Removed`, `GitSignsDelete` | fg | `editorGutter.deletedBackground` |
  | `GitSignsCurrentLineBlame` | fg | `editorCodeLens.foreground` |
  | `DiffAdd` / `DiffDelete` / `DiffChange` / `DiffText` | bg | `diff_add_bg` / `diff_del_bg` / `diff_chg_bg` / `diff_text_bg` |
  | `DiffviewStatusAdded`, `DiffviewStatusUntracked` | fg | `gitDecoration.untrackedResourceForeground` |
  | `DiffviewStatusModified` | fg | `gitDecoration.modifiedResourceForeground` |
  | `DiffviewStatusDeleted` | fg | `gitDecoration.deletedResourceForeground` |
  | `DiffviewStatusUnmerged` | fg | `gitDecoration.conflictingResourceForeground` |
  | `DiffviewStatusIgnored` | fg | `gitDecoration.ignoredResourceForeground` |
  | `DiffviewFilePanelTitle` | fg | `blue` |
  | `WhichKey` | fg | `list.highlightForeground` |
  | `WhichKeyGroup` | fg | `blue` |
  | `WhichKeyDesc` | fg | `editor.foreground` |
  | `WhichKeySeparator` | fg | `gray` |
  | `BlinkCmpMenu` | bg | `editorSuggestWidget.background` |
  | `BlinkCmpMenuBorder`, `BlinkCmpDocBorder`, `BlinkCmpSignatureHelpBorder` | fg | `editorSuggestWidget.border` |
  | `BlinkCmpMenuSelection` | bg | `editorSuggestWidget.selectedBackground` |
  | `BlinkCmpLabelMatch` | fg | `editorSuggestWidget.highlightForeground` |
  | `BlinkCmpLabelDeprecated` | `strikethrough` | `true` |
  | `BlinkCmpKind` | fg | `blue` |
  | `FzfLuaNormal`, `FzfLuaPreviewNormal` | bg | `quickInput.background` |
  | `FzfLuaBorder`, `FzfLuaPreviewBorder` | fg | `pickerGroup.border` |
  | `FzfLuaTitle`, `FzfLuaPreviewTitle` | fg | `pickerGroup.foreground` |
  | `FzfLuaCursorLine` | bg | `quickInputList.focusBackground` |
  | `FzfLuaSearch` | bg | `find` |
  | `FzfLuaFzfNormal` | fg / bg | `quickInput.foreground` / `quickInput.background` |
  | `FzfLuaFzfCursorLine` | bg | `quickInputList.focusBackground` |
  | `FzfLuaFzfMatch` | fg | `list.highlightForeground` |
  | `FzfLuaFzfPrompt`, `FzfLuaFzfPointer`, `FzfLuaFzfMarker` | fg | `pickerGroup.foreground` |
  | `FzfLuaFzfBorder`, `FzfLuaFzfSeparator` | fg | `pickerGroup.border` |
  | `FzfLuaFzfInfo`, `FzfLuaFzfHeader` | fg | `gray` |

  The `FzfLuaFzf*` groups color the list inside the picker, and fzf-lua reads them only when its `fzf_colors = true` option is set. That option lives in the dotfiles config (Task 5, Step 1).

  Group-name check: add one spec section that, when `~/.local/share/nvim/lazy/<plugin>` exists, asserts each `GitSigns*`, `Diffview*`, `WhichKey*`, `BlinkCmp*` and `FzfLua*` name defined in `groups` occurs in that plugin's Lua sources (names that a plugin builds by concatenation or `string.format`, as gitsigns, which-key and diffview do, are matched by the suffix). When the directory is missing the section prints `skip` and does not fail, so the spec still runs on other machines.

- [ ] **Step 2: Run the spec and confirm the new checks fail**

  Expected: one failure line per new check, `rc=1`.

- [ ] **Step 3: Add the groups to `colors/rubyblue.lua`**

  - Underlines use `undercurl = true` with `sp`; terminals without undercurl draw a plain underline. Whether Herdr draws curls is checked in Task 5.
  - `DiagnosticVirtualText*` take the diagnostic color as fg and no bg. `DiagnosticSign*` and `DiagnosticFloating*` link to the base four.
  - Plugin groups not in the table keep the plugins' own default links (they resolve to the base groups already themed).

- [ ] **Step 4: Run the spec and confirm it passes**

  Expected: `ok <n> checks`, `rc=0`.

- [ ] **Step 5: Commit**

  Commit title: `feat: add diagnostic, git, diff and plugin colors to the Neovim colorscheme`

---

### Task 4: Documentation and packaging check

**Files:**
- Modify: `README.md` (new `## Neovim` section between `## Install` and `## Customization`)
- Modify: `CLAUDE.md` (Testing, Theme File Structure, Code Style)

- [ ] **Step 1: README**

  Section content, in English: one sentence that the repository also ships a Neovim colorscheme (termguicolors, tested with Neovim 0.13; covers treesitter, LSP semantic tokens, gitsigns.nvim, diffview, fzf-lua, which-key.nvim and blink.cmp), then this lazy.nvim spec and the note that `:colorscheme rubyblue` selects it:

  ```lua
  {
    "hiz8/vscode-theme-rubyblue",
    lazy = false,
    priority = 1000,
    config = function() vim.cmd.colorscheme("rubyblue") end,
  }
  ```

- [ ] **Step 2: CLAUDE.md**

  Add: `colors/rubyblue.lua` is the Neovim port and must follow the JSON; the spec command (`nvim --clean -l tests/colorscheme_spec.lua`, exit code 0); a change to a JSON color that the Lua file uses needs the same change in the Lua palette; Neovim-only changes need no Marketplace release. Correct the "CRLF line endings" line to match the files (LF) only if the user agrees in review; otherwise leave it.

- [ ] **Step 3: Verify packaging and the existing JSON**

  Run: `npx --yes @vscode/vsce ls | grep -E '^(colors|tests|queries|docs)/' ; echo "grep rc=$?"`
  Expected: no lines, `grep rc=1`.
  Run: `python3 -c "import json; json.load(open('themes/RubyBlue-color-theme.json'))" && git diff --stat master -- themes package.json`
  Expected: no output (JSON valid, no diff in `themes/` or `package.json`).

- [ ] **Step 4: Commit**

  Commit title: `docs: describe the Neovim colorscheme in README and CLAUDE.md`

---

### Task 5: Visual check in Herdr, PR, and switching the dotfiles config (user steps)

This task is done by the user, with the agent assisting. It changes the dotfiles repository, which is outside this repository, so the agent does not do it unasked.

- [ ] **Step 1: Point the dotfiles config at the local clone (手順表 7-1)**

  In `~/work/dotfiles/nvim/.config/nvim/lua/plugins/ui.lua`, before the final `}`, add the block from 手順表 7-1 with `dir = "~/work/vscode-theme-rubyblue"` (the 手順表 example says `~/src/...`; the clone is under `~/work`). The clone must have `feat/nvim-colorscheme` checked out. In `search.lua` of the same directory, add `fzf_colors = true,` to the fzf-lua `opts` so the picker list follows the colorscheme. Reopen nvim (`:qa`, then `alt-e`). Do not commit this state.

- [ ] **Step 2: Compare with VS Code on the same files**

  Open one `.ts`/`.tsx`, one `.css`, one `.json` and one `.md` file and check:
  - keywords, strings, variables, parameters, types and properties match VS Code; note any place where magenta (`class`, `readonly`, …) or white (declared properties, `interface` types) differs;
  - an intentional type error shows a red curl or underline, the `E` sign and the virtual text;
  - gitsigns signs, `<leader>gp`, `<leader>gd` (diff backgrounds readable), `<leader>sg`, the which-key popup and the completion menu use the navy palette;
  - line numbers are readable.

  Differences go back to Tasks 1–3 as palette or mapping changes (spec first).

- [ ] **Step 3: Push and open the PR**

  The user pushes `feat/nvim-colorscheme`; the agent opens the PR with `gh` after the user says so. PR text in English; it states that no Marketplace release is needed.

- [ ] **Step 4: After the merge, switch to the GitHub source (手順表 7-2)**

  Replace `dir` and `name` with `"hiz8/vscode-theme-rubyblue"`, then run `GIT_CONFIG_GLOBAL=/dev/null "$NVIM" --headless "+Lazy! install" +qa` from a terminal (the `insteadOf` rewrite makes it fail inside nvim), and reopen nvim. Use `install`, not the `sync` that 手順表 7-2 names: `sync` also runs `update`, which would move the ten pinned plugins. `git diff nvim/.config/nvim/lazy-lock.json` must show only the added `vscode-theme-rubyblue` line. Commit `ui.lua`, `search.lua` (keeps `fzf_colors = true`) and `lazy-lock.json` in dotfiles through a PR there.
