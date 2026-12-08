# Modern UI Theme Colors (Approach A) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add five color keys so Ruby Blue matches its navy palette in the VS Code Modern UI and in the newer chat and testing colors.

**Architecture:** Data-only change to `themes/RubyBlue-color-theme.json` (`colors` object), plus excluding `docs/` from the VSIX. There is no test framework in the repo, so a Python check command acts as the test.

**Tech Stack:** VS Code color theme JSON, Python 3 (validation only).

**Spec:** `docs/superpowers/specs/2026-12-08-modern-ui-theme-colors-design.md`

## Global Constraints

- 2-space indentation; keep the file's existing LF line endings; keep the final newline.
- Hex colors are 6 or 8 characters (`#RRGGBB` / `#RRGGBBAA`).
- Do not change existing keys (`tab.border` and `editorGroupHeader.tabsBorder` stay `#112435`). Do not bump the version or `engines`.

## Review Focus

- A misspelled color ID is silently ignored by VS Code. Every new key must exist in the VS Code 1.149 color registry (Task 1, Step 4).
- `json.load` accepts duplicate keys silently. The check must reject duplicates (Task 1, Step 1).
- Mixed CRLF/LF after editing. The check asserts there is no `\r` (Task 1, Step 1).
- `docs/` would otherwise ship in the VSIX. The check asserts `.vscodeignore` lists `docs/` (Task 1, Step 1).
- Unrelated existing values changed by accident. The diff must touch only additions (Task 1, Step 5).

---

### Task 1: Add Modern UI / chart colors and exclude docs from the package

**Files:**
- Modify: `themes/RubyBlue-color-theme.json` (`colors` object)
- Modify: `.vscodeignore`
- Add: `docs/superpowers/specs/2026-12-08-modern-ui-theme-colors-design.md`, this plan

**Interfaces:** none (data only).

- [ ] **Step 1: Write the failing check** (`/tmp/.../check_theme.py`, not committed)

```python
import json, re
raw = open('themes/RubyBlue-color-theme.json', 'rb').read()
assert b'\r' not in raw and raw.endswith(b'\n')
def no_dupes(pairs):
    keys = [k for k, _ in pairs]; assert len(keys) == len(set(keys)), keys; return dict(pairs)
colors = json.loads(raw, object_pairs_hook=no_dupes)['colors']
expected = {
    'surface.border': '#2a4a5e',
    'statusBar.inactiveBackground': '#0d1b28',
    'quickInputList.focusHighlightForeground': '#ffffff',
    'charts.green': '#A6E22E',
    'charts.orange': '#F08047',
}
for k, v in expected.items():
    assert colors.get(k) == v, (k, colors.get(k))
    assert re.fullmatch(r'#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?', v)
assert colors['tab.border'] == '#112435' and colors['editorGroupHeader.tabsBorder'] == '#112435'
assert 'docs/' in open('.vscodeignore').read().split()
print('OK')
```

- [ ] **Step 2: Run it and confirm it fails**

Run: `python3 check_theme.py`. Expected: `AssertionError: ('surface.border', None)`.

- [ ] **Step 3: Add the keys and the ignore entry**

Insert each key next to its group:
- `surface.border` after `panel.border`
- `statusBar.inactiveBackground` after `statusBar.background`
- `quickInputList.focusHighlightForeground` after `quickInputList.focusBackground`
- `charts.green` and `charts.orange` as a new pair just before `symbolIcon.arrayForeground`

Add `docs/` to `.vscodeignore` under `# Development files`.

- [ ] **Step 4: Run the check, CLAUDE.md's JSON validation, and the registry check**

Run: `python3 check_theme.py`. Expected: `OK`.

Run: `python3 -c "import json; json.load(open('themes/RubyBlue-color-theme.json'))"`. Expected: no output.

Registry check: each of the 5 keys is present in the color IDs extracted from VS Code 1.149.0 (`c149.json` from the investigation). Expected: all present.

- [ ] **Step 5: Review the diff**

Run: `git diff --stat` and `git diff themes/`. Expected: theme file `+5` lines only; `.vscodeignore` `+1`.

- [ ] **Step 6: Commit and push**

```bash
git add themes/RubyBlue-color-theme.json .vscodeignore docs/
git commit -m "Add Modern UI frame, inactive status bar, quick input highlight and chart colors"
git push -u origin claude/tender-planck-zaq4l3
```

### Follow-up (not in this plan)

Run a real-machine F5 check with `workbench.experimental.modernUI` on and off. Then decide whether to align `tab.border` / `editorGroupHeader.tabsBorder` with `surface.border`.
