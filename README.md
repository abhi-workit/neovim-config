# Neovim config

A fast, complete Neovim setup for web, backend and DevOps work. It covers code intelligence (LSP), completion,
formatting, linting, debugging, git, and fuzzy finding, and starts in about 20–25 ms.

- **Fast:** everything except the theme, Snacks and treesitter loads only when needed. One plugin
  ([snacks.nvim](https://github.com/folke/snacks.nvim)) handles finding files, the file explorer, the start
  screen, notifications and the terminal.
- **Accurate:** uses Neovim's built-in LSP client with servers installed by [Mason](https://github.com/mason-org/mason.nvim),
  treesitter highlighting, and real formatters and linters (prettier, ruff, shellcheck, hadolint…).
- **Many languages:** TypeScript/JavaScript, Vue, HTML/CSS/Tailwind, JSON, Python, C/C++, Java, Lua, Bash,
  Docker, docker-compose, Kubernetes YAML, Helm, Terraform, Ansible, GitHub Actions, TOML, Markdown, plus Go,
  Rust, SQL and PHP when their toolchains are installed.
- **Reproducible:** `lazy-lock.json` pins every plugin version, so a new machine gets exactly the same setup.

## Documentation

| Guide | What's in it |
|---|---|
| [Installation](docs/installation.md) | Setting it up on Fedora, Ubuntu/Debian, Arch, macOS and Windows (WSL) |
| [Keymaps](docs/keymaps.md) | Every shortcut, grouped by task |
| [Languages](docs/languages.md) | What each language gets: server, formatter, linter, debugger |
| [Debugging](docs/debugging.md) | Breakpoints, stepping, per-language setup, `launch.json` |
| [Customization](docs/customization.md) | Adding languages and plugins, changing the theme, updating |
| [Troubleshooting](docs/troubleshooting.md) | Fixes for common problems |

## Quick start

**1. Install the requirements.** You need Neovim **0.12+**, `git`, a C compiler, `make`, `curl`, `unzip`,
`tar`, `tree-sitter` CLI **0.26.1+**, `ripgrep`, `fd`, `node`/`npm`, `python3` (with `venv`) and a
[Nerd Font](https://www.nerdfonts.com/). `lazygit` is optional. Each OS's install commands are in
[docs/installation.md](docs/installation.md). On Fedora:

```sh
sudo dnf install neovim git gcc make curl unzip tar tree-sitter-cli ripgrep fd-find nodejs npm python3 wl-clipboard lazygit
```

**2. Back up any existing config, then clone this one.** Replace `REPO_URL` with this repository's URL.

```sh
for d in ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim; do
  [ -e "$d" ] && mv "$d" "$d.bak.$(date +%Y%m%d)"
done
git clone REPO_URL ~/.config/nvim
```

**3. Start Neovim and let it finish installing.**

```sh
nvim
```

On the first run it downloads the plugins (at the versions in `lazy-lock.json`) and compiles about 60 syntax
parsers. The first time you open a file, it also installs the language servers and tools. That takes a few
minutes; watch progress with `:Lazy` and `:Mason`, then restart Neovim once. Finally, run `:checkhealth` to
confirm everything is found.

> **Try it without replacing your current config:** clone it to `~/.config/nvim-new` and run
> `NVIM_APPNAME=nvim-new nvim`. It then keeps its plugins and data separate from your main setup.

## Most-used keys

The leader key is **Space**. Press it and wait to see every available shortcut.

| Key | Action |
|---|---|
| `Space Space` | Find files |
| `Space /` | Search text in the project |
| `Space e` | File explorer |
| `Space ,` | Open buffers |
| `gd` / `gR` / `K` | Go to definition / references / show docs |
| `Space ca` / `Space cr` / `Space cf` | Code action / rename / format |
| `]d` / `[d` / `Space xx` | Next / previous diagnostic, diagnostics list |
| `s` | Jump anywhere on screen (type the characters you see) |
| `Space db` / `F5` | Toggle breakpoint / start debugging |
| `Space gg` | lazygit |
| `Ctrl-/` | Toggle terminal |

The full list is in [docs/keymaps.md](docs/keymaps.md).

## Layout

```
init.lua                    entry point (checks the Neovim version, loads everything)
lua/config/options.lua      editor options + extra filetype detection (helm, compose, ansible…)
lua/config/keymaps.lua      general keymaps
lua/config/autocmds.lua     autocommands (yank highlight, restore cursor, indent rules…)
lua/config/lazy.lua         plugin manager bootstrap
lua/plugins/lsp.lua         language servers + Mason tool list
lua/plugins/formatting.lua  format on save (conform) + linting (nvim-lint)
lua/plugins/treesitter.lua  syntax parsers + function/class motions
lua/plugins/coding.lua      completion, auto-pairs, surround, text objects
lua/plugins/dap.lua         debugger
lua/plugins/snacks.lua      finder, explorer, start screen, terminal, UI toggles
lua/plugins/editor.lua      flash, gitsigns, search & replace, trouble, sessions
lua/plugins/ui.lua          theme, statusline, which-key, todo comments
lazy-lock.json              pinned plugin versions (commit it after updating)
```

## Keeping it updated

```vim
:Lazy update     " update plugins, then commit lazy-lock.json
:TSUpdate        " update syntax parsers (do this after updating plugins)
:Mason           " press U to update language servers and tools
```

To pull the same setup onto another machine, run `git pull` in `~/.config/nvim`, then `:Lazy restore` to
match the pinned plugin versions.
