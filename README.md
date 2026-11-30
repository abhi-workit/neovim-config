# Neovim config

Fast, lazy-loaded config for Neovim 0.11+ (built on 0.12). Startup is about 18 ms.

## Requirements
- `git`, `gcc`, `make`, `tree-sitter` CLI, `node`/`npm`, `python3`, `ripgrep`
- `fd` (needed by the file explorer), `lazygit` (optional): `sudo dnf install fd-find lazygit`
- A [Nerd Font](https://www.nerdfonts.com/) set as your terminal font, so icons show up
- Optional toolchains: `go` (gopls, sqls, goimports), `cargo` (rust-analyzer). Their servers are only installed when the toolchain is present.

## Layout
```
init.lua                 entry point
lua/config/options.lua   options + filetype detection (helm, compose, ansible…)
lua/config/keymaps.lua   general keymaps
lua/config/autocmds.lua  autocommands
lua/config/lazy.lua      lazy.nvim bootstrap
lua/plugins/lsp.lua      language servers (edit the `servers` table to add/remove)
lua/plugins/formatting.lua  conform (format on save) + nvim-lint
lua/plugins/treesitter.lua  parsers (missing ones auto-install when you open a file)
lua/plugins/coding.lua   blink.cmp completion, pairs, surround, text objects
lua/plugins/snacks.lua   picker, explorer, dashboard, terminal, toggles
lua/plugins/editor.lua   flash, gitsigns, grug-far, trouble, sessions
lua/plugins/ui.lua       theme, statusline, which-key
```

## Key keys (leader = Space; press Space and wait to see everything)
| Key | Action |
|---|---|
| `<leader><space>` / `<leader>/` | find files / grep |
| `<leader>e` | file explorer |
| `<leader>,` | buffers |
| `gd` `gR` `gI` `gy` `K` | definition, references, implementation, type, hover |
| `<leader>ca` `<leader>cr` `<leader>cf` | code action, rename, format |
| `]d` `[d` / `<leader>xx` | next/prev diagnostic / diagnostics list |
| `s` / `S` | flash jump / treesitter select |
| `gsa` `gsd` `gsr` | add / delete / replace surround |
| `]h` `[h` `<leader>ghs` | git hunks: next, prev, stage |
| `<leader>gg` | lazygit |
| `<C-/>` | terminal |
| `<leader>sR` | project search & replace |
| `<leader>uf` `<leader>uh` | toggle format-on-save, inlay hints |
