# Troubleshooting

Start with `:checkhealth`. It checks every part of the setup and says what's missing. Use
`:checkhealth vim.lsp` for language servers, `:checkhealth snacks` for the finder and explorer, and
`:checkhealth nvim-treesitter` for parsers.

**Useful places:**

| What | Where |
|---|---|
| Plugin status / errors | `:Lazy` (press `L` for the update log) |
| Language servers & tools | `:Mason` (`g?` for help) |
| Messages and errors | `:messages`, or `Space n` for notification history |
| LSP log | `:lua vim.cmd.edit(vim.lsp.log.get_filename())` |
| Plugins | `~/.local/share/nvim/lazy/` |
| Servers & tools | `~/.local/share/nvim/mason/` |
| Parsers | `~/.local/share/nvim/site/parser/` |

## Common problems

### "This config needs Neovim 0.12 or newer"
Your Neovim is too old. Install the current release ([installation.md](installation.md)) and check
`nvim --version`. If an old `nvim` is still found first, run `which -a nvim` and fix your `PATH`.

### Icons show as boxes or question marks
The terminal isn't using a Nerd Font. Install one and select **JetBrainsMono Nerd Font Mono** in the terminal's
settings ([installation.md](installation.md#install-a-nerd-font)). Over SSH, the font has to be set on the
machine you're typing on, not the server.

### No syntax highlighting / parser errors
- Run `:checkhealth nvim-treesitter`. It needs `tree-sitter` **0.26.1+** (not the npm version) and a C compiler.
- Reinstall all parsers: `:TSInstallConfigured`. Reinstall one: `:TSInstall! python`.
- After updating plugins, always run `:TSUpdate`. Old parsers can cause "invalid node type" errors.

### Language server doesn't start
1. `:checkhealth vim.lsp` shows which servers are enabled and why one didn't attach.
2. `:Mason`: is it installed, or did the install fail? Press `Enter` on the package to see the log.
3. Many servers need a **project root** (a `package.json`, `pyproject.toml`, `.git` folder…). A lone file in
   your home directory may not start one.
4. Missing runtime: npm-based servers need `node`, Python ones need `python3` with `venv`
   (`sudo apt install python3-venv` on Ubuntu), and `jdtls` needs Java 21+.
5. Restart the servers with `Space cL`.

### Mason installs fail
- Check `curl`, `unzip`, `tar`, `gzip`, `node`/`npm` and `python3 -m venv` are available.
- Behind a proxy, set `HTTPS_PROXY` before starting Neovim.
- Retry from `:Mason` (`i` on the package), or check `:MasonLog`.

### Format on save does nothing / uses the wrong formatter
- `:ConformInfo` shows the formatters for this buffer and whether they're found.
- Check it isn't turned off: `Space uf` toggles it, and `:echo get(b:, 'disable_autoformat', 0)` checks the buffer.
- Prettier respects the project's `.prettierrc` and `.prettierignore`. An ignored file isn't formatted.

### Too many / duplicate diagnostics
Run `:lua for _, d in ipairs(vim.diagnostic.get(0)) do print(d.source, d.message) end` to see which tool
reports what, then remove the duplicate linter from `formatting.lua` or the server from `lsp.lua`.

### Clipboard doesn't work
`:checkhealth vim.provider` shows the clipboard tool in use.
- Linux Wayland: install `wl-clipboard`. X11: install `xclip`.
- WSL: handled automatically (uses `clip.exe`/PowerShell).
- Over SSH: the config doesn't use the system clipboard automatically. Yank with `"+y` to copy to your
  local machine through the terminal (OSC 52; works in most modern terminals).

### File explorer or finder says `fd` is missing
Install `fd` (`fd-find` on Fedora/Ubuntu). On Ubuntu the binary is called `fdfind`, which also works.

### `Space gg` does nothing
Install `lazygit`.

### Startup is slow
Run `:Lazy profile` to find the slow plugin, and `nvim --startuptime /tmp/st.log` for the details. The first
TypeScript/TSX file in a session takes about 0.2–0.3 s to highlight. That's Neovim compiling the TypeScript
highlight rules, and it happens once per session.

## Reset everything

This keeps the config and deletes all downloaded plugins, servers and caches, then reinstalls them:

```sh
rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
nvim
```
