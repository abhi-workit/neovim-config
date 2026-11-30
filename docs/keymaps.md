# Keymaps

**Leader = `Space`**, local leader = `\`. Press `Space` (or `g`, `[`, `]`, `z`…) and wait: a popup lists
everything that can follow. `Space ?` shows the keys for the current buffer, and `Space sk` searches all
keymaps.

Modes: **n** normal, **i** insert, **x** visual, **o** operator-pending (after `d`, `y`, `c`…), **t** terminal.

- [Files & search](#files--search)
- [Code (LSP)](#code-lsp)
- [Diagnostics](#diagnostics)
- [Completion](#completion-insert-mode)
- [Editing](#editing)
- [Moving around](#moving-around)
- [Windows, buffers, tabs](#windows-buffers-tabs)
- [Git](#git)
- [Debugging](#debugging)
- [Terminal](#terminal)
- [UI toggles](#ui-toggles)
- [Sessions, quitting, tools](#sessions-quitting-tools)
- [Inside the finder](#inside-the-finder-picker)
- [Inside the file explorer](#inside-the-file-explorer)

## Files & search

| Key | Action |
|---|---|
| `Space Space` | Smart file finder (open buffers, recent, project files) |
| `Space ff` | Find files (includes hidden files) |
| `Space fg` | Find git-tracked files |
| `Space fr` | Recent files |
| `Space fc` | Find files in this config |
| `Space fp` | Projects |
| `Space fn` | New empty file |
| `Space e` | File explorer |
| `Space ,` | Open buffers |
| `Space /` or `Space sg` | Search text in the project (ripgrep) |
| `Space sw` | Search the word under the cursor, or the selection (n, x) |
| `Space sb` | Search lines in the current buffer |
| `Space sR` | Search & replace across the project (grug-far) |
| `Space sr` | Reopen the last finder |
| `Space ss` / `Space sS` | Symbols in this file / whole workspace |
| `Space st` | TODO / FIXME / HACK comments |
| `Space sh` | Help pages |
| `Space sk` | Keymaps |
| `Space sm` | Marks |
| `Space sq` | Quickfix list |
| `Space su` | Undo history (with preview) |
| `Space :` | Command history |
| `Space n` | Notification history |

## Code (LSP)

These work when a language server is attached (the statusline shows its name).

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gR` | List references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `K` | Hover documentation (press again to enter the window) |
| `gK` | Signature help |
| `Ctrl-s` (i) | Signature help while typing (Neovim default) |
| `Space ca` | Code actions (n, x) |
| `Space cA` | Source actions (whole file) |
| `Space co` | Organize imports |
| `Space cr` | Rename symbol |
| `Space cR` | Rename the current file (imports update where the server supports it) |
| `Space cf` | Format file or selection (n, x) |
| `Space cs` | Symbols outline (Trouble) |
| `Space cl` | LSP info (`:checkhealth vim.lsp`) |
| `Space cL` | Restart language servers |
| `]]` / `[[` | Next / previous reference of the word under the cursor |
| `Space uh` | Toggle inlay hints |

Neovim's built-in LSP keys also work: `grn` rename, `gra` code action, `grr` references, `gri`
implementation, `grt` type definition, `gO` document symbols.

**Format on save** is on. Toggle it globally with `Space uf`, or for one buffer with `:let b:disable_autoformat = 1`.

## Diagnostics

| Key | Action |
|---|---|
| `]d` / `[d` | Next / previous diagnostic (opens the message) |
| `]e` / `[e` | Next / previous error |
| `]w` / `[w` | Next / previous warning |
| `Space cd` | Show diagnostics for the current line |
| `Space xx` | Diagnostics list for the project (Trouble) |
| `Space xX` | Diagnostics list for this buffer (Trouble) |
| `Space sd` / `Space sD` | Search diagnostics, project / buffer |
| `Space xq` | Quickfix list (Trouble) |
| `]q` / `[q` | Next / previous quickfix item |
| `Space ud` | Toggle diagnostics |

## Completion (insert mode)

The completion menu opens as you type.

| Key | Action |
|---|---|
| `Tab` / `Shift-Tab` | Next / previous item; inside a snippet, jump to the next / previous field |
| `Enter` | Accept the selected item (inserts a newline if nothing is selected) |
| `Ctrl-y` | Accept |
| `Ctrl-Space` | Open the menu / toggle documentation |
| `Ctrl-e` | Close the menu |
| `Ctrl-n` / `Ctrl-p`, `↓` / `↑` | Next / previous item |
| `Ctrl-f` / `Ctrl-b` | Scroll the documentation |
| `Ctrl-k` | Toggle signature help |

Completion also works on the `:` command line.

## Editing

| Key | Action |
|---|---|
| `gcc` / `gc{motion}` / `gc` (x) | Toggle comment: line / motion / selection (Neovim built-in) |
| `gsa{motion}{char}` | Add surrounding, e.g. `gsaiw"` wraps a word in quotes |
| `gsd{char}` | Delete surrounding, e.g. `gsd(` |
| `gsr{old}{new}` | Replace surrounding, e.g. `gsr"'` |
| `gsf` / `gsF` / `gsh` | Find surrounding right / left, highlight it |
| `Alt-j` / `Alt-k` | Move line or selection down / up |
| `<` / `>` (x) | Indent and keep the selection |
| `Space p` (x) | Paste over the selection without overwriting the clipboard |
| `Ctrl-s` | Save (n, i, x) |
| `u` / `Ctrl-r` | Undo / redo (undo history survives restarts) |

Auto-pairs close `(`, `[`, `{`, quotes and backticks. In HTML, JSX, TSX, Vue and Svelte, tags close and
rename together.

### Text objects

Use them after an operator (`d`, `c`, `y`, `v`…): `a` = around, `i` = inside. For example: `daf` deletes a
function, `ci"` changes the text in quotes, `vac` selects a class, `yig` copies the whole file.

| Object | Selects |
|---|---|
| `f` | Function (treesitter) |
| `c` | Class (treesitter) |
| `o` | Block, conditional or loop (treesitter) |
| `a` | Function argument |
| `u` | Function call |
| `t` | HTML/XML tag |
| `q` | Any quote: `"` `'` `` ` `` |
| `b` | Any bracket: `()` `[]` `{}` |
| `d` | Digits |
| `g` | Whole buffer |
| `ih` | Git hunk (`vih`, `dih`) |
| `( [ { < " ' \`` | That specific pair |

Add `n` or `l` for the next or last one, e.g. `cin(` changes inside the next parentheses.

## Moving around

| Key | Action |
|---|---|
| `s` | **Flash jump:** type the characters you're looking at, then the label that appears |
| `S` | Flash treesitter: select a syntax node |
| `r` (o) | Remote flash: act on a distant spot without moving, e.g. `yr` |
| `R` (o, x) | Treesitter search |
| `]f` / `[f` | Next / previous function |
| `]c` / `[c` | Next / previous class (in diff mode: next / previous change) |
| `]a` / `[a` | Next / previous argument |
| `]h` / `[h` | Next / previous git hunk |
| `]t` / `[t` | Next / previous TODO comment |
| `j` / `k` | Move by screen line when lines wrap |
| `zc` / `zo` / `za` | Close / open / toggle fold (folds use treesitter and start open) |
| `zM` / `zR` | Close / open all folds |

## Windows, buffers, tabs

| Key | Action |
|---|---|
| `Ctrl-h/j/k/l` | Move to the left / lower / upper / right window |
| `Ctrl-↑/↓/←/→` | Resize the window |
| `Space -` / `Space \|` | Split below / right |
| `Space wd` | Close the window |
| `Shift-h` / `Shift-l` | Previous / next buffer |
| `[b` / `]b` | Previous / next buffer (Neovim built-in) |
| `Space bb` | Switch to the alternate buffer |
| `Space bd` | Close the buffer, keeping the window layout |
| `Space bo` | Close all other buffers |

## Git

| Key | Action |
|---|---|
| `Space gg` | lazygit (full git UI) |
| `Space gs` | Git status |
| `Space gl` | Git log |
| `Space gf` | Git log for the current file |
| `Space gd` | Changed hunks across the project |
| `Space gb` | Blame the current line |
| `Space gB` | Open the file or selection on GitHub/GitLab (n, x) |
| `Space ub` | Toggle inline blame |
| `]h` / `[h` | Next / previous hunk |
| `Space ghs` / `Space ghr` | Stage / reset hunk (n, x) |
| `Space ghS` / `Space ghR` | Stage / reset the whole buffer |
| `Space ghp` | Preview hunk inline |
| `Space ghd` | Diff against the index |
| `Space ghb` | Full blame for the line |

## Debugging

See [debugging.md](debugging.md) for the full guide.

| Key | Action |
|---|---|
| `F5` / `Space dc` | Start or continue |
| `F10` / `Space do` | Step over |
| `F11` / `Space di` | Step into |
| `F12` / `Space dO` | Step out |
| `Space db` | Toggle breakpoint |
| `Space dB` | Conditional breakpoint |
| `Space dL` | Logpoint (prints a message without stopping) |
| `Space dx` | Clear all breakpoints |
| `Space dC` | Run to cursor |
| `Space dl` | Run the last configuration again |
| `Space dp` | Pause |
| `Space dt` | Stop debugging |
| `Space dj` / `Space dk` | Move down / up the call stack |
| `Space de` | Evaluate the expression under the cursor or selection (n, x) |
| `Space du` | Toggle the debug UI |
| `Space dr` | Toggle the debug console (REPL) |
| `Space dP` | Debug the Python test method under the cursor |

## Terminal

| Key | Action |
|---|---|
| `Ctrl-/` | Toggle a floating terminal (n, t) |
| `Esc Esc` (t) | Switch from terminal mode to normal mode |

## UI toggles

| Key | Toggles |
|---|---|
| `Space uf` | Format on save |
| `Space uh` | Inlay hints |
| `Space ud` | Diagnostics |
| `Space us` | Spell check |
| `Space uw` | Line wrap |
| `Space ul` / `Space uL` | Line numbers / relative numbers |
| `Space ug` | Indent guides |
| `Space uT` | Treesitter highlighting |
| `Space ub` | Inline git blame |
| `Space uD` | Dim inactive code |
| `Space uz` | Zen mode |
| `Space uC` | Pick a colorscheme |

## Sessions, quitting, tools

| Key | Action |
|---|---|
| `Space qs` | Restore the session for this directory |
| `Space ql` | Restore the last session |
| `Space qd` | Don't save a session when quitting |
| `Space qq` | Quit all |
| `Space l` | Plugin manager (Lazy) |
| `Space cm` | Language server / tool manager (Mason) |
| `Esc` | Also clears search highlighting |
| `q` | Closes help, quickfix and similar windows |

## Inside the finder (picker)

| Key | Action |
|---|---|
| `Enter` | Open |
| `Ctrl-v` / `Ctrl-s` / `Ctrl-t` | Open in a vertical split / horizontal split / new tab |
| `Ctrl-j` / `Ctrl-k`, `Ctrl-n` / `Ctrl-p` | Move down / up |
| `Tab` / `Shift-Tab` | Select multiple items |
| `Ctrl-a` | Select all |
| `Ctrl-q` | Send to the quickfix list |
| `Ctrl-f` / `Ctrl-b` | Scroll the preview |
| `Ctrl-d` / `Ctrl-u` | Scroll the list |
| `Alt-h` / `Alt-i` | Show hidden / git-ignored files |
| `Alt-p` | Toggle preview |
| `Alt-m` | Maximize |
| `Ctrl-g` | Toggle live grep (grep finder) |
| `Esc` | Close (press `Esc` once to reach normal mode and use `j`/`k`, again to close) |

## Inside the file explorer

| Key | Action |
|---|---|
| `l` / `Enter` | Open a file / expand a directory |
| `h` | Collapse the directory |
| `Backspace` | Go up one directory |
| `a` | Add a file (end the name with `/` for a directory) |
| `r` | Rename |
| `d` | Delete |
| `c` / `m` | Copy / move |
| `y` / `p` | Yank / paste files |
| `o` | Open with the system's default app |
| `P` | Toggle preview |
| `Alt-h` / `Alt-i` | Show hidden / git-ignored files |
| `u` | Refresh |
| `Ctrl-c` | Change the working directory to this folder |
| `Ctrl-t` | Open a terminal here |
| `Space /` | Grep inside this folder |
| `?` | Show all explorer keys |
