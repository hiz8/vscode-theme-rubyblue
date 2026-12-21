# Ruby Blue Theme

[![VS Marketplace](https://img.shields.io/visual-studio-marketplace/v/hirofumii.rubyblue-theme?style=for-the-badge&colorA=112435&colorB=82C6E0)](https://marketplace.visualstudio.com/items?itemName=hirofumii.rubyblue-theme)
[![Open VSX](https://img.shields.io/open-vsx/v/hiz8/rubyblue-theme?style=for-the-badge&colorA=112435&colorB=F4C20B)](https://open-vsx.org/extension/hiz8/rubyblue-theme)
[![Preview in vscode.dev](https://img.shields.io/badge/preview%20in-vscode.dev-blue?style=for-the-badge&colorA=16314a&colorB=A6E22E)](https://vscode.dev/theme/hirofumii.rubyblue-theme)

Dark, high contrast theme designed for readability.

![Screenshot](https://raw.githubusercontent.com/hiz8/vscode-theme-rubyblue/master/images/preview.png)

## About Ruby Blue

Ruby Blue is a classic dark theme originally created by John W. Long in 2006 for TextMate. The name pays homage to the Ruby programming language — it was designed to mimic the colors used in code samples on ruby-lang.org at the time.

What sets Ruby Blue apart from typical dark themes is its distinctive deep navy blue background rather than pure black, paired with warm accent colors (orange, yellow, green) that create a unique aesthetic that's both easy on the eyes and highly readable.

Over nearly two decades, Ruby Blue has earned its place as a trusted theme across the developer ecosystem:

- Notepad++ — Included as a standard bundled theme
- CodeMirror — Added in version 2.21 (2011), powering many web-based editors
- Sublime Text, Vim, Brackets, and more

This VS Code adaptation continues that tradition, bringing the classic Ruby Blue experience to modern development workflows.

## Install

Install from the [Visual Studio Code Marketplace](https://marketplace.visualstudio.com/items/hirofumii.rubyblue-theme).

After installation, press `Ctrl+K Ctrl+T` (or `Cmd+K Cmd+T` on macOS) and select "Ruby Blue".

## Neovim

This repository also contains a Neovim colorscheme with the same colors. It needs `termguicolors` and is tested with Neovim 0.13. It covers treesitter, LSP semantic tokens, and the plugins gitsigns.nvim, diffview, fzf-lua, which-key.nvim and blink.cmp.

Install it with [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "hiz8/vscode-theme-rubyblue",
  lazy = false,
  priority = 1000,
  config = function() vim.cmd.colorscheme("rubyblue") end,
}
```

With another plugin manager, add the repository and run `:colorscheme rubyblue`.

The `queries/` directory extends the treesitter highlights for JavaScript and TypeScript, so that keywords such as `const`, `static` and `implements` get the same color as in VS Code. Other colorschemes are not affected.

## Customization

You can customize the colors to your liking, overriding the ones provided by this theme. More info [here](https://code.visualstudio.com/api/references/theme-color).

## Credits

This theme is based on:

- [Ruby Blue](https://github.com/jlong/rubyblue) by John Long - The original RubyBlue theme
- [Ruby Blue Brackets Theme](https://github.com/Brackets-Themes/RubyBlue) - The Brackets editor adaptation

## License

[MIT License](./LICENSE)
