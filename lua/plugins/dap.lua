-- Debugging (DAP). Loads on first debug keypress; adapters are installed by mason
-- (see `tools` in lsp.lua). Projects with .vscode/launch.json work automatically.

local function mason_pkg(name)
  return vim.fn.expand("$MASON/packages/" .. name)
end

local js_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" }

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
      "mfussenegger/nvim-dap-python",
      "mason-org/mason.nvim", -- puts adapters on PATH and sets $MASON
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: start/continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
        desc = "Conditional breakpoint",
      },
      {
        "<leader>dL",
        function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: ")) end,
        desc = "Logpoint",
      },
      { "<leader>dc", function() require("dap").continue() end, desc = "Start/continue" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dj", function() require("dap").down() end, desc = "Stack frame down" },
      { "<leader>dk", function() require("dap").up() end, desc = "Stack frame up" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dp", function() require("dap").pause() end, desc = "Pause" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>dx", function() require("dap").clear_breakpoints() end, desc = "Clear breakpoints" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
      { "<leader>de", function() require("dapui").eval() end, desc = "Evaluate expression", mode = { "n", "x" } },
      { "<leader>dP", function() require("dap-python").test_method() end, desc = "Debug Python test method", ft = "python" },
    },
    config = function()
      local dap = require("dap")

      -- Signs
      vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })
      local signs = {
        DapBreakpoint = { "\u{f111}", "DiagnosticError" },
        DapBreakpointCondition = { "\u{f059}", "DiagnosticWarn" },
        DapBreakpointRejected = { "\u{f05e}", "DiagnosticError" },
        DapLogPoint = { "\u{f075}", "DiagnosticInfo" },
        DapStopped = { "\u{f061}", "DiagnosticWarn", "DapStoppedLine" },
      }
      for name, s in pairs(signs) do
        vim.fn.sign_define(name, { text = s[1], texthl = s[2], linehl = s[3], numhl = s[3] })
      end

      -- UI: open when a session starts, close when it ends
      local dapui = require("dapui")
      dapui.setup()
      dap.listeners.after.event_initialized.dapui = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui = function() dapui.close() end
      dap.listeners.before.event_exited.dapui = function() dapui.close() end

      require("nvim-dap-virtual-text").setup({ virt_text_pos = "eol" })

      -- JavaScript / TypeScript (Node + Chrome) via vscode-js-debug
      for _, type in ipairs({ "pwa-node", "pwa-chrome" }) do
        dap.adapters[type] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = { command = "js-debug-adapter", args = { "${port}" } },
        }
      end
      -- Accept the plain "node"/"chrome" types used in many launch.json files
      for plain, pwa in pairs({ node = "pwa-node", chrome = "pwa-chrome" }) do
        dap.adapters[plain] = function(cb, config)
          config.type = pwa
          local adapter = dap.adapters[pwa]
          cb(type(adapter) == "function" and adapter or vim.deepcopy(adapter))
        end
      end
      for _, ft in ipairs(js_filetypes) do
        dap.configurations[ft] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Node: launch current file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            sourceMaps = true,
            skipFiles = { "<node_internals>/**", "**/node_modules/**" },
          },
          {
            type = "pwa-node",
            request = "launch",
            name = "Node: launch with tsx",
            runtimeExecutable = "npx",
            runtimeArgs = { "tsx" },
            program = "${file}",
            cwd = "${workspaceFolder}",
            sourceMaps = true,
            skipFiles = { "<node_internals>/**", "**/node_modules/**" },
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Node: attach to process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
            sourceMaps = true,
          },
          {
            type = "pwa-chrome",
            request = "launch",
            name = "Chrome: launch URL",
            url = function()
              local co = coroutine.running()
              vim.ui.input({ prompt = "URL: ", default = "http://localhost:3000" }, function(url)
                coroutine.resume(co, url)
              end)
              return coroutine.yield()
            end,
            webRoot = "${workspaceFolder}",
            sourceMaps = true,
          },
        }
      end

      -- Python via debugpy (runs your project's .venv / $VIRTUAL_ENV python automatically)
      require("dap-python").setup(mason_pkg("debugpy") .. "/venv/bin/python")

      -- C / C++ / Rust via codelldb
      dap.adapters.codelldb = { type = "executable", command = "codelldb" }
      local lldb = {
        {
          type = "codelldb",
          request = "launch",
          name = "Launch executable",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          args = function()
            local a = vim.fn.input("Arguments: ")
            return a == "" and {} or vim.split(a, " +", { trimempty = true })
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          type = "codelldb",
          request = "attach",
          name = "Attach to process",
          pid = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
      }
      dap.configurations.c, dap.configurations.cpp, dap.configurations.rust = lldb, lldb, lldb

      -- Bash via bashdb
      local bashdb = mason_pkg("bash-debug-adapter") .. "/extension/bashdb_dir"
      dap.adapters.bashdb = { type = "executable", command = "bash-debug-adapter", name = "bashdb" }
      dap.configurations.sh = {
        {
          type = "bashdb",
          request = "launch",
          name = "Bash: launch current file",
          showDebugOutput = true,
          pathBashdb = bashdb .. "/bashdb",
          pathBashdbLib = bashdb,
          trace = true,
          file = "${file}",
          program = "${file}",
          cwd = "${workspaceFolder}",
          pathCat = "cat",
          pathBash = "/bin/bash",
          pathMkfifo = "mkfifo",
          pathPkill = "pkill",
          args = {},
          argsString = "",
          env = {},
          terminalKind = "integrated",
        },
      }

      -- Go via delve (only when Go is installed)
      if vim.fn.executable("go") == 1 then
        dap.adapters.delve = {
          type = "server",
          port = "${port}",
          executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
        }
        dap.configurations.go = {
          { type = "delve", name = "Debug file", request = "launch", program = "${file}" },
          { type = "delve", name = "Debug package", request = "launch", program = "${fileDirname}" },
          { type = "delve", name = "Debug test (package)", request = "launch", mode = "test", program = "${fileDirname}" },
        }
      end
    end,
  },
}
