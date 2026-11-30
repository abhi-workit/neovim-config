# Customization

Everything is plain Lua under `~/.config/nvim`. Edit a file, then restart Neovim. Plugin specs are in
`lua/plugins/*.lua`; each file returns a list of [lazy.nvim specs](https://lazy.folke.io/spec).

- [Add a language server](#add-a-language-server)
- [Add a formatter or linter](#add-a-formatter-or-linter)
- [Add filetype detection](#add-filetype-detection)
- [Add a syntax parser](#add-a-syntax-parser)
- [Add a plugin](#add-a-plugin)
- [Change the theme](#change-the-theme)
- [Change keymaps and options](#change-keymaps-and-options)
- [Per-project settings](#per-project-settings)
- [Updating and syncing between machines](#updating-and-syncing-between-machines)
- [Keeping it fast](#keeping-it-fast)

## Add a language server

1. Find the server's name in `:help lspconfig-all` (for example `svelte`, `astro`, `prismals`, `graphql`).
2. Add it to the `servers` table in `lua/plugins/lsp.lua`:

   ```lua
   local servers = {
     -- ...
     svelte = {},
     prismals = {},
     -- with settings:
     graphql = { filetypes = { "graphql", "typescriptreact", "javascriptreact" } },
   }
   ```

3. Restart Neovim. Mason installs the server, and it starts on matching files.

An empty table `{}` uses nvim-lspconfig's defaults. Anything you set (`settings`, `filetypes`, `cmd`,
`root_dir`, `on_attach`…) overrides them; see `:help vim.lsp.Config`.

If a server needs a toolchain that might be missing on some machines, add it conditionally, the same way Go
is handled:

```lua
if has("dotnet") then servers.omnisharp = {} end
```

To **remove** a server, delete it from the table, then uninstall it in `:Mason` (`X` on the package).

## Add a formatter or linter

**Formatter** (`lua/plugins/formatting.lua`, `formatters_by_ft`):

```lua
formatters_by_ft = {
  -- ...
  sql = { "sql_formatter" },
  python = { "ruff_organize_imports", "ruff_format" }, -- run in order
  javascript = { "prettierd", "prettier", stop_after_first = true }, -- first available one
}
```

The list of supported formatters is in `:help conform-formatters`. Check which formatter a buffer uses with `:ConformInfo`.

**Linter** (same file, `lint.linters_by_ft`):

```lua
lint.linters_by_ft = {
  dockerfile = { "hadolint" },
  terraform = { "tflint" },
  markdown = { "markdownlint-cli2" },
}
```

Linters that aren't installed are skipped silently.

**Install it with Mason everywhere:** add its Mason package name to the `tools` list near the top of
`lua/plugins/lsp.lua`:

```lua
local tools = { "stylua", "prettierd", ..., "sql-formatter", "markdownlint-cli2" }
```

## Add filetype detection

In `lua/config/options.lua`, extend the `vim.filetype.add` call:

```lua
vim.filetype.add({
  extension = { mdx = "markdown" },
  filename = { ["Tiltfile"] = "starlark" },
  pattern = { [".*/k8s/.*%.ya?ml"] = "yaml" }, -- Lua patterns, matched against the full path
})
```

## Add a syntax parser

Add its name to `ensure` in `lua/plugins/treesitter.lua`, or just open a file of that type: missing parsers
install themselves. The available names are listed by `:lua print(vim.inspect(require("nvim-treesitter").get_available()))`.

## Add a plugin

Create a new file, e.g. `lua/plugins/extras.lua`:

```lua
return {
  {
    "stevearc/oil.nvim",        -- GitHub owner/repo
    cmd = "Oil",                -- load when the command is used
    keys = { { "-", "<cmd>Oil<cr>", desc = "Parent directory" } }, -- or on a key
    opts = {},                  -- passed to require("oil").setup(opts)
  },
}
```

Restart, and lazy.nvim installs it. **Keep it lazy:** load each plugin on `cmd`, `keys`, `ft` (filetype) or
`event` (e.g. `"VeryLazy"`, `{ "BufReadPost", "BufNewFile" }`). Avoid `lazy = false` unless the plugin has
to run at startup.

To **remove** a plugin, delete its spec and run `:Lazy clean`.

## Change the theme

The theme is [tokyonight](https://github.com/folke/tokyonight.nvim) in `lua/plugins/ui.lua`. Its variants are
`night`, `storm`, `moon` and `day`:

```lua
opts = { style = "moon" },
```

The theme is **light**: a pure white background (`on_colors` sets every background to `#ffffff`) with
**black interface text**. The start screen, statusline, explorer, finder, popups, menus, icons, borders and line
numbers are black on white. The statusline mode block, selected text and search matches are white on black.
The only grays are the faint indent guides and the current-line and menu-selection bars. Code keeps tokyonight's
light ("day") syntax colors.

This is done by `apply_ui_colors()` in `lua/plugins/ui.lua`, which runs after the theme loads and after each
plugin loads:

- add or remove plugin prefixes in `ui_prefixes`, or Neovim groups in `ui_groups`, to change what counts as interface
- adjust the grays with `GUIDE`, `CURSORLINE` and `MENU_SEL`
- to go back to tokyonight's dark theme: set `style = "night"`, remove `on_colors`, `vim.o.background = "light"`
  and the two `vim.api.nvim_create_autocmd` calls, load `"tokyonight"`, and set the lualine `theme` back to `"auto"`

To try other installed themes, press `Space uC`. To switch to a different theme plugin, replace the
tokyonight spec:

```lua
{
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  config = function() vim.cmd.colorscheme("catppuccin-mocha") end,
},
```

## Change keymaps and options

- General keymaps: `lua/config/keymaps.lua`
- Plugin keymaps: the `keys = { ... }` of each spec (finder and git in `snacks.lua`, debugging in `dap.lua`…)
- LSP keymaps: the `LspAttach` autocmd at the bottom of `lua/plugins/lsp.lua`
- Completion keys: `keymap` in `lua/plugins/coding.lua` (`:help blink-cmp-config-keymap`)
- Options (indent, line numbers, wrap…): `lua/config/options.lua`
- Per-language indent: the `indent` / `tabs` autocmds in `lua/config/autocmds.lua`

Use `Space sk` to search existing keymaps before adding one, so you don't shadow something.

## Per-project settings

Most per-project behavior comes from the project's own tool config files, and the tools pick them up
automatically:

| Want | Put in the project |
|---|---|
| Formatting style (JS/TS/CSS/YAML/MD) | `.prettierrc` |
| Python lint/format rules | `pyproject.toml` `[tool.ruff]` or `ruff.toml` |
| Python type checking | `pyproject.toml` `[tool.basedpyright]` or `pyrightconfig.json` |
| Lua formatting | `.stylua.toml` |
| C/C++ | `.clang-format`, `.clang-tidy`, `compile_commands.json` |
| Indentation for any editor | `.editorconfig` (Neovim reads it natively) |
| Debug configurations | `.vscode/launch.json` |

To turn off format-on-save for the current buffer: `:let b:disable_autoformat = 1`. For everything:
`Space uf`.

## Updating and syncing between machines

The repository is the source of truth, and `lazy-lock.json` records the exact plugin versions.

**On the machine where you update:**

```vim
:Lazy update          " update plugins (lazy-lock.json changes)
:TSUpdate             " rebuild parsers to match the new treesitter version
:Mason                " U = update all servers/tools
```

Test for a bit, then commit and push:

```sh
cd ~/.config/nvim && git add -A && git commit -m "Update plugins" && git push
```

**On your other machines:**

```sh
cd ~/.config/nvim && git pull
nvim "+Lazy restore"   # install exactly the versions in lazy-lock.json
```

If an update breaks something, go back to the previous lockfile and restore:

```sh
git checkout HEAD~1 -- lazy-lock.json
nvim "+Lazy restore"
```

## Keeping it fast

- `:Lazy profile` shows how long each plugin takes to load.
- `nvim --startuptime /tmp/st.log +qa && tail -1 /tmp/st.log` gives total startup time. It's around 20–25 ms
  on the test machine.
- Very large files (over about 1.5 MB, or with very long lines) automatically switch off heavy features
  (treesitter, LSP, folding) so they stay responsive.
