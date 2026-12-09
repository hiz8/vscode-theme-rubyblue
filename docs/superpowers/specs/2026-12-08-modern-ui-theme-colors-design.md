# Modern UI theme colors (approach A) — design

Status: approved (approach A, 2026-12-08)

## Intent

VS Code 1.112–1.149 (released after Ruby Blue 3.3.0 on 2026-03-14) added 112
theme color IDs. The theme API itself did not change: the `tokenColors` /
`semanticTokenColors` schema and the semantic token types are the same, and
Ruby Blue uses no deprecated color IDs.

The biggest change is the Modern UI. Side bars and the panel float as cards
on a "shell" background, and it is enabled by default in 1.149
(`workbench.experimental.modernUI`). Without overrides, Ruby Blue falls back
to colors that do not match its navy palette. This change fixes that with a
handful of stable keys.

## Goals

- Modern UI card frames use Ruby Blue's navy border instead of the computed
  gray `#303c46` (15% foreground over `#0d1b28`).
- The status bar dims together with the title bar in inactive windows.
- Match highlights on the focused Quick Open row become readable (now
  `#66d9ef` on `#3e7087`, 3.29:1).
- New chat, testing and confetti colors that inherit from `charts.*` use the
  Ruby Blue greens and oranges.

## Non-goals and anti-goals

- No experimental fine-grained Modern UI IDs (`modernTab.*`,
  `modernEditorTab.*`, `modernActivityBarItem.*`, `agents*`). Some were
  deprecated within months of being added, so they would add maintenance churn.
- No change to the classic (non-Modern) UI look, apart from the inactive
  status bar.
- No syntax color changes. No `engines` bump: older VS Code ignores unknown
  color IDs.

## Approaches considered

- **A. Base keys only (chosen):** about 5 keys, low churn risk, fixes the
  visible mismatches.
- **B. Full coverage like Dark 2026:** 40+ keys with full control, but tied to
  experimental IDs that change weekly.
- **C. Do nothing:** compatible, but the gray frames and the low-contrast
  highlight remain.

## Design

Add these keys to `themes/RubyBlue-color-theme.json` under `colors`:

| Key | Value | Reason |
|---|---|---|
| `surface.border` | `#2a4a5e` | Same as `sideBar.border`. `editor.border`, `modernPanel.border` and `modernActivityBar.border` inherit it. Contrast vs card `#0d1b28` is 1.86 (default 1.54); vs shell `#1c2a38` it is 1.56 (default 1.29). |
| `statusBar.inactiveBackground` | `#0d1b28` | Matches `titleBar.inactiveBackground`. Works in both the classic and Modern UI. |
| `quickInputList.focusHighlightForeground` | `#ffffff` | 5.42:1 on `#3e7087`. The highlight is also bold. Dark 2026 uses the same approach. |
| `charts.green` | `#A6E22E` | Functions/classes green. Feeds `confetti.color4`, `chat.sessionStateIndicator.unvisitedBorder` and testing colors. |
| `charts.orange` | `#F08047` | Strings orange. Feeds `confetti.color2`. |

`charts.yellow`, `charts.red` and `charts.blue` already inherit Ruby Blue
colors (`editorWarning`, `editorError` and `editorInfo` foregrounds).

## Left open / for the builder

- Place each key next to its related group in the file. Keep 2-space
  indentation, keep the file's existing LF line endings, and keep the final
  newline.
- **Deferred:** whether to align `tab.border` / `editorGroupHeader.tabsBorder`
  (`#112435`) with `surface.border`. The connected-tab outline may use them,
  but changing them also changes the classic UI. Decide after a real-machine
  check (F5) with the Modern UI on and off.
- Add `docs/` to `.vscodeignore` so these notes are not packaged.
