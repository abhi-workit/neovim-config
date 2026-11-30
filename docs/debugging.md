# Debugging

Debugging uses [nvim-dap](https://github.com/mfussenegger/nvim-dap) (Debug Adapter Protocol, the same
debuggers VS Code uses), [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) for the panels, and
[nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text) to show variable values next to
your code. It loads on your first debug keypress, so it costs nothing at startup.

| Language | Debugger (installed by Mason) | Tested |
|---|---|---|
| JavaScript / TypeScript (Node) | js-debug-adapter | ✅ |
| Browser (Chrome) | js-debug-adapter | – |
| Python | debugpy | ✅ |
| C / C++ | codelldb | ✅ |
| Rust | codelldb | – (needs `cargo`) |
| Bash | bash-debug-adapter (bashdb) | ✅ |
| Go | delve (only when `go` is installed) | – (needs `go`) |

## Basic workflow

1. Open the file and put the cursor on a line, then press **`Space db`** to set a breakpoint (a red dot appears).
2. Press **`F5`** and pick a configuration (for example "Node: launch current file").
3. When execution stops, the debug UI opens:
   - **left:** variables (scopes), watches, call stack, breakpoints
   - **bottom:** debug console (REPL) and program output
   - variable values also appear at the end of each line
4. Step with **`F10`** (over), **`F11`** (into), **`F12`** (out). **`F5`** continues to the next breakpoint.
5. Press **`Space de`** on a variable or selection to evaluate it, or type expressions in the console (`Space dr`).
6. **`Space dt`** stops debugging, and the UI closes.

Other useful keys:

| Key | Action |
|---|---|
| `Space dB` | Conditional breakpoint, e.g. `i == 10` |
| `Space dL` | Logpoint: prints a message (`value is {x}`) without stopping |
| `Space dC` | Run to the cursor |
| `Space dl` | Repeat the last debug configuration |
| `Space dj` / `Space dk` | Move down / up the call stack |
| `Space dx` | Clear all breakpoints |
| `Space du` | Show / hide the debug UI |

In the variables panel: `Enter` expands or collapses, `e` edits a value, `r` opens it in the REPL.

## Per-language notes

### JavaScript / TypeScript

Configurations offered when you press `F5`:

| Name | Use it for |
|---|---|
| Node: launch current file | Plain `.js`, and `.ts` on Node 22.18+ (which runs TypeScript natively) |
| Node: launch with tsx | TypeScript on older Node, or TS features Node can't strip (enums, decorators). Runs `npx tsx` |
| Node: attach to process | A running app started with `node --inspect` (pick it from a list) |
| Chrome: launch URL | Front-end code in Chrome (asks for the URL; default `http://localhost:3000`). Needs Chrome/Chromium installed |

Source maps are on, and `node_modules` is skipped when stepping.

To debug a dev server (Next.js, Vite, Express…), start it with `--inspect`, for example
`NODE_OPTIONS=--inspect npm run dev`, then use **Node: attach to process**.

### Python

Uses debugpy. Your program runs with the project's interpreter: an active `$VIRTUAL_ENV` or
`$CONDA_PREFIX`, otherwise a `venv`, `.venv` or `env` folder in the project, otherwise the system `python3`.
You don't need debugpy inside your project's venv.

- `F5` offers **file** (run the current file), **file:args** (asks for arguments), **attach** (connect to a
  debugpy server you started, e.g. `python -m debugpy --listen 5678 app.py`) and **file:doctest**.
- **`Space dP`** debugs the test method under the cursor (pytest or unittest).

### C / C++ / Rust

1. Build with debug info: `gcc -g -O0 main.c -o app`, `clang++ -g …`, `cmake -DCMAKE_BUILD_TYPE=Debug`, or
   `cargo build` (debug is the default).
2. `F5` → **Launch executable**, then enter the path to the binary (it suggests the current directory) and
   optional arguments.
3. **Attach to process** debugs a program that's already running.

### Bash

`F5` → **Bash: launch current file**. bashdb always pauses on the first line of the script; press `F5` once
more to run to your breakpoint. Output appears in a terminal split.

### Go

Once `go` is installed, the delve debugger installs automatically and three configurations appear: debug
the current file, the current package, or the package's tests.

## Projects with `.vscode/launch.json`

If the project has a `.vscode/launch.json`, its configurations appear in the `F5` list automatically.
Types `node`, `pwa-node`, `chrome`, `pwa-chrome`, `debugpy`/`python`, `codelldb` and `delve` work. Example:

```jsonc
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "node",
      "request": "launch",
      "name": "API server",
      "program": "${workspaceFolder}/src/server.ts",
      "runtimeExecutable": "npx",
      "runtimeArgs": ["tsx"],
      "env": { "PORT": "4000" }
    }
  ]
}
```

## Adding your own configurations

Add entries in `lua/plugins/dap.lua`, inside `config = function() … end`. For example, a Jest test run:

```lua
table.insert(dap.configurations.typescript, {
  type = "pwa-node",
  request = "launch",
  name = "Jest: current file",
  runtimeExecutable = "npx",
  runtimeArgs = { "jest", "--runInBand", "${file}" },
  cwd = "${workspaceFolder}",
  console = "integratedTerminal",
})
```

For other languages, check Mason (`:Mason`, press `3` to list debuggers) for an adapter and the
[nvim-dap wiki](https://codeberg.org/mfussenegger/nvim-dap/wiki/Debug-Adapter-installation) for its
setup. Add the adapter's Mason name to the `tools` list in `lua/plugins/lsp.lua` so it installs everywhere.

## When it doesn't work

- **"No configuration found for …"**: there's no debugger set up for that filetype (see the table at the top).
- **"Adapter not found" / nothing happens**: the adapter may still be installing. Check `:Mason`.
- **Breakpoint shows a rejected icon (⊘)**: the debugger couldn't map it to code. Check the build has debug
  info (C/C++/Rust), or that source maps are generated (TypeScript bundlers).
- **Logs:** `:lua require("dap").set_log_level("TRACE")`, reproduce the problem, then open the log shown by
  `:lua print(vim.fn.stdpath("cache") .. "/dap.log")`.
