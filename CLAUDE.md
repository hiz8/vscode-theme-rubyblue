# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

VS Code color theme extension called "Ruby Blue" - a dark, high contrast theme based on the Ruby Blue Brackets Theme.

## Testing

Press F5 in VS Code to launch Extension Development Host, then activate the theme with `Ctrl+K Ctrl+T`.

Validate JSON syntax:
```bash
python3 -c "import json; json.load(open('themes/RubyBlue-color-theme.json'))"
```

Check the Neovim colorscheme against the theme JSON (exit code 0 and `ok <n> checks` mean success):
```bash
nvim --clean -l tests/colorscheme_spec.lua
```

## Theme File Structure

Main theme file: `themes/RubyBlue-color-theme.json`

- `colors`: UI color definitions (300+ tokens)
- `tokenColors`: Syntax highlighting scopes (52 entries)
- `semanticTokenColors`: Semantic token colors (26 entries)

## Neovim Colorscheme

The repository also ships a Neovim colorscheme, installed from GitHub by a plugin manager (not part of the VSIX).

- `colors/rubyblue.lua`: palette and highlight groups (editor, syntax, treesitter, LSP semantic tokens, plugins)
- `queries/`: treesitter queries that add `@keyword.storage` to the keywords VS Code scopes as `storage`
- `tests/colorscheme_spec.lua`: compares the highlight groups with the theme JSON

The theme JSON is the source of truth. When a color changes in the JSON, change the palette in `colors/rubyblue.lua` too; for the colors the spec checks, it fails until both match. Translucent colors (`#RRGGBBAA`) are blended over the background by hand, because Neovim has no alpha channel.

A change that touches only the Neovim files needs no Marketplace release.

## Core Color Palette

| Purpose | Color |
|---------|-------|
| Background | #112435 |
| Foreground | #f8f8f2 |
| Selection | #3e7087 |
| Keywords/Types | #82C6E0 |
| Variables/Tags | #7BD827 |
| Strings | #F08047 |
| Constants | #F4C20B |
| Functions/Classes | #A6E22E |
| Parameters | #FD971F |
| Comments | #999999 |

## Code Style

- 2 spaces indentation (no tabs)
- CRLF line endings (Lua and treesitter query files: LF)
- UTF-8 encoding
- Trailing newline required
- Hex colors: 6 or 8 characters preferred (#RRGGBB or #RRGGBBAA)

## Versioning

The VS Code Marketplace accepts only `major.minor.patch` (no `-beta.1` style suffixes), and a published version can never be reused.

The minor version's parity selects the channel:

| Minor | Channel | Examples |
|-------|---------|----------|
| Even | Release | 3.0.0, 3.2.0 |
| Odd | Pre-release | 3.1.0, 3.3.0, 3.3.1 |

- Iterate inside a pre-release line by bumping the patch (3.3.0 → 3.3.1).
- Promote a pre-release line with the next even minor (3.3.x → 3.4.0), then start the next pre-release line at the next odd minor (3.5.0).
- Users receive the highest version across both channels, so a release must be higher than the pre-release it supersedes.
- Tags have no `v` prefix (`.npmrc` sets `tag-version-prefix=""`).
- Git tags do not record the channel. Check the published history before picking a number:

```bash
curl -s -X POST 'https://marketplace.visualstudio.com/_apis/public/gallery/extensionquery' \
  -H 'Content-Type: application/json' -H 'Accept: application/json;api-version=7.2-preview.1' \
  -d '{"filters":[{"criteria":[{"filterType":7,"value":"hirofumii.rubyblue-theme"}]}],"flags":17}' \
  | python3 -c "import json,sys
for v in json.load(sys.stdin)['results'][0]['extensions'][0]['versions']:
  pre=any(p['key']=='Microsoft.VisualStudio.Code.PreRelease' and p['value']=='true' for p in v.get('properties',[]))
  print(v['version'], 'pre-release' if pre else 'release')"
```

## Release Workflow

Publishing runs in GitHub Actions (`.github/workflows/publish.yml`) with Marketplace Trusted Publishing (OIDC). Do not publish locally with `vsce publish` and a PAT: Azure DevOps retired global PATs on 2026-12-01.

1. Merge the changes into `master` and update the local `master`.
2. Optionally check the package contents with `npx @vscode/vsce ls`. Add new development-only files to `.vscodeignore`.
3. Bump the version: `npm version <x.y.z>`. This creates the commit `x.y.z` and the tag `x.y.z`.
4. Push the branch first, then the tag:
   ```bash
   git push origin master
   git push origin <x.y.z>
   ```
5. The tag push starts the **Publish** workflow. It fails if the tag does not match the `package.json` version, adds `--pre-release` for an odd minor, and runs `vsce publish --oidc`.
6. Confirm the workflow run in the Actions tab and the version (and its Pre-Release label) on the Marketplace page.

The workflow uses the version of `publish.yml` in the tagged commit, so create the tag on a commit that already contains the workflow.

The Trusted Publishing policy lives on the publisher management page (https://marketplace.visualstudio.com/manage, publisher `hirofumii`). It is tied to the repository `hiz8/vscode-theme-rubyblue` and the workflow filename `publish.yml`, so renaming the workflow or adding a GitHub environment requires updating the policy.

### Open VSX

Open VSX is published manually after the Marketplace release, from the same tagged commit. The Open VSX namespace is `hiz8`, while the Marketplace publisher is `hirofumii`, so the package is built with a temporary `publisher` change:

1. Temporarily change `"publisher"` in `package.json` from `hirofumii` to `hiz8`. Do not commit this change.
2. Build the package: `npx @vscode/vsce package`. This creates `rubyblue-theme-<x.y.z>.vsix`.
3. Publish it with an Open VSX access token:
   ```bash
   npx ovsx publish <file>.vsix -p <token>                 # release (even minor)
   npx ovsx publish --pre-release <file>.vsix -p <token>   # pre-release (odd minor)
   ```
4. Revert `package.json` and delete the `.vsix` file.

## Key References

- [VS Code Theme Color Reference](https://code.visualstudio.com/api/references/theme-color)
- [TextMate Scope Naming](https://www.sublimetext.com/docs/scope_naming.html)
- Use "Developer: Inspect Editor Tokens and Scopes" command to find scope names
