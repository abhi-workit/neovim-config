# Installation

This guide sets the config up on a new machine. It was built and tested on Fedora 45 with Neovim 0.12.6;
the commands for other systems use each system's standard packages.

- [What you need](#what-you-need)
- [Fedora](#fedora) · [Ubuntu / Debian](#ubuntu--debian) · [Arch](#arch-linux) · [macOS](#macos) · [Windows (WSL)](#windows-wsl2)
- [Install a Nerd Font](#install-a-nerd-font)
- [Install the config](#install-the-config)
- [First launch](#first-launch)
- [Optional language toolchains](#optional-language-toolchains)
- [Uninstall or roll back](#uninstall-or-roll-back)

## What you need

| Tool | Minimum | Why |
|---|---|---|
| Neovim | **0.12** | The config uses 0.12 features; older versions show an error and stop |
| git | any | Downloads plugins |
| C compiler + make (`gcc`/`clang`) | any | Compiles treesitter parsers |
| tree-sitter CLI | **0.26.1** | Builds the syntax parsers. Install it from your package manager or GitHub releases, **not npm** |
| curl, unzip, tar, gzip | any | Mason downloads language servers |
| ripgrep (`rg`) | any | Project-wide text search |
| fd | 8.4 | File explorer and file finder |
| Node.js + npm | 20+ recommended | Most web/DevOps language servers, prettierd, the JS debugger |
| Python 3 with `venv` | 3.9+ | Python tools: basedpyright, ruff, debugpy |
| Nerd Font | any | Icons. Without one you'll see boxes instead of icons |
| lazygit | any | Optional, for `Space gg` |
| Clipboard tool | – | Linux Wayland: `wl-clipboard`; Linux X11: `xclip`; macOS and WSL: built in |
| Java 21+ | optional | Only for the Java server (`jdtls`) |

You can check versions with `nvim --version`, `tree-sitter --version` and `node --version`.

## Fedora

```sh
sudo dnf install neovim git gcc make curl unzip tar gzip tree-sitter-cli ripgrep fd-find \
  nodejs npm python3 wl-clipboard lazygit
```

## Ubuntu / Debian

The `neovim` package in apt is usually too old. Install the official release instead
(on ARM machines, use `nvim-linux-arm64` in place of `nvim-linux-x86_64`):

```sh
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="/opt/nvim-linux-x86_64/bin:$PATH"' >> ~/.bashrc   # or ~/.zshrc
```

Everything else:

```sh
sudo apt update
sudo apt install git build-essential curl unzip tar gzip ripgrep fd-find python3 python3-venv \
  wl-clipboard xclip
```

Notes:
- On Ubuntu/Debian, `fd` is installed as `fdfind`. The config finds it under either name.
- **Node.js:** if `node --version` from apt is older than 20, install a current version from
  [nodejs.org](https://nodejs.org/) or with a version manager such as `nvm` or `fnm`.
- **tree-sitter CLI:** apt's version is often too old. Download the prebuilt binary instead:

  ```sh
  mkdir -p ~/.local/bin
  curl -LO https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz
  gunzip tree-sitter-linux-x64.gz
  install -m 755 tree-sitter-linux-x64 ~/.local/bin/tree-sitter
  # make sure ~/.local/bin is on your PATH
  ```

- **lazygit:** newer Ubuntu releases have it in apt (`sudo apt install lazygit`). Otherwise see
  [lazygit's install guide](https://github.com/jesseduffield/lazygit#installation).

## Arch Linux

```sh
sudo pacman -S --needed neovim git base-devel curl unzip tar gzip tree-sitter-cli ripgrep fd \
  nodejs npm python lazygit wl-clipboard ttf-jetbrains-mono-nerd
```

The last package is the Nerd Font, so you only need to select it in your terminal (see below).

## macOS

```sh
xcode-select --install          # C compiler, make, git
brew install neovim ripgrep fd node python tree-sitter-cli lazygit
brew install --cask font-jetbrains-mono-nerd-font
```

Use a terminal with true-color support, such as Ghostty, kitty, WezTerm or iTerm2, and set its font to
**JetBrainsMono Nerd Font Mono**. The clipboard works without anything extra.

## Windows (WSL2)

The config is meant for Linux and macOS. On Windows, run it inside WSL2:

1. In PowerShell as Administrator, run `wsl --install -d Ubuntu`, then restart.
2. Open Ubuntu and follow the [Ubuntu / Debian](#ubuntu--debian) steps.
3. Install the Nerd Font **on Windows** (download `JetBrainsMono.zip` from the
   [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases/latest), unzip it, select the
   `.ttf` files, then right-click → **Install**). In Windows Terminal, go to Settings → your Ubuntu profile →
   Appearance → Font face → **JetBrainsMono Nerd Font Mono**.
4. Clipboard: nothing to do. Inside WSL the config uses the Windows clipboard automatically
   (`clip.exe` / PowerShell), or `win32yank.exe` if you have it.

Running Neovim natively on Windows, outside WSL, is untested with this config.

## Install a Nerd Font

Skip this on Arch and macOS if you used the commands above. On other Linux systems, install it for your
user (no sudo needed):

```sh
mkdir -p ~/.local/share/fonts/JetBrainsMonoNerdFont
curl -fLo /tmp/JetBrainsMono.tar.xz \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
tar -xJf /tmp/JetBrainsMono.tar.xz -C ~/.local/share/fonts/JetBrainsMonoNerdFont
fc-cache -f
```

Then set your terminal's font to **JetBrainsMono Nerd Font Mono**:

| Terminal | How |
|---|---|
| Ptyxis (Fedora default) | `gsettings set org.gnome.Ptyxis use-system-font false` then `gsettings set org.gnome.Ptyxis font-name 'JetBrainsMono Nerd Font Mono 11'` |
| GNOME Terminal | Preferences → your profile → Custom font |
| Konsole | Settings → Edit Current Profile → Appearance → Font |
| kitty | `font_family JetBrainsMono Nerd Font Mono` in `~/.config/kitty/kitty.conf` |
| Alacritty | `[font.normal] family = "JetBrainsMono Nerd Font Mono"` in `alacritty.toml` |
| WezTerm | `config.font = wezterm.font("JetBrainsMono Nerd Font Mono")` |
| Ghostty | `font-family = JetBrainsMono Nerd Font Mono` |

## Install the config

Back up anything already there. These are the four directories Neovim uses:

```sh
for d in ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim; do
  [ -e "$d" ] && mv "$d" "$d.bak.$(date +%Y%m%d)"
done
```

Clone:

```sh
git clone https://github.com/abhi-workit/neovim-config.git ~/.config/nvim
```

**Alternative: keep your current setup.** Install this one under a different name and start it with
`NVIM_APPNAME`:

```sh
git clone https://github.com/abhi-workit/neovim-config.git ~/.config/nvim-new
NVIM_APPNAME=nvim-new nvim
# optional: alias v='NVIM_APPNAME=nvim-new nvim'
```

## First launch

```sh
nvim
```

What happens:

1. **Plugins** download at the exact versions in `lazy-lock.json` (a progress window appears).
2. **Syntax parsers** (about 60) compile in the background. Messages like
   `[nvim-treesitter/install/…]: Language installed` are normal.
3. **Language servers and tools** install the first time you open any file. Watch them with `:Mason`.
   Expect a few minutes and about 1–2 GB of disk space.
4. When `:Mason` shows nothing still installing, **restart Neovim**.

Then check it:

```vim
:checkhealth           " everything
:checkhealth vim.lsp   " language servers attached to the current file
:Lazy                  " plugin status
:Mason                 " installed servers/tools
```

Some health warnings are expected and harmless: image-preview tools (kitty graphics, LaTeX, mermaid), the
`SQLite3` warning from the file finder, and missing optional toolchains.

### Setting up without a UI (servers, CI, provisioning)

```sh
nvim --headless "+Lazy! restore" +qa              # plugins at the locked versions
nvim --headless "+TSInstallConfigured" +qa        # all syntax parsers (waits until done)
```

Language servers then install the first time you open a file.

## Optional language toolchains

Some servers are only installed when their toolchain is present. Install the toolchain, then restart
Neovim and open a matching file:

| Install | Gets you |
|---|---|
| Go (`go`) | `gopls`, `sqls`, `goimports`, `gofumpt`, `delve` debugger |
| Rust (`cargo`, via [rustup](https://rustup.rs)) | `rust-analyzer` with clippy (rustfmt comes with rustup) |
| Java 21+ (`java`) | `jdtls` |
| PHP (`php`) | `intelephense` |
| Terraform (`terraform`) | `terraform fmt` formatting (the server itself is always installed) |

## Uninstall or roll back

```sh
rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
# restore a backup, e.g.
mv ~/.config/nvim.bak.20261130 ~/.config/nvim
```

To go back to earlier plugin versions after an update you don't like, run `git checkout <commit> -- lazy-lock.json`
in `~/.config/nvim`, then `:Lazy restore`.
