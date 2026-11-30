return {
  -- Formatting (format on save, falls back to the LSP formatter)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true }) end, mode = { "n", "x" }, desc = "Format" },
    },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
    opts = function()
      local web = { "prettierd", "prettier", stop_after_first = true }
      return {
        default_format_opts = { lsp_format = "fallback" },
        formatters_by_ft = {
          lua = { "stylua" },
          python = { "ruff_organize_imports", "ruff_format" },
          javascript = web, javascriptreact = web, typescript = web, typescriptreact = web,
          vue = web, svelte = web, astro = web,
          html = web, css = web, scss = web, less = web,
          json = web, jsonc = web, json5 = web,
          yaml = web, ["yaml.docker-compose"] = web, ["yaml.ansible"] = web,
          markdown = web, graphql = web, handlebars = web,
          sh = { "shfmt" }, bash = { "shfmt" }, zsh = { "shfmt" },
          go = { "goimports", "gofumpt" },
          rust = { "rustfmt" },
          terraform = { "terraform_fmt" }, ["terraform-vars"] = { "terraform_fmt" }, hcl = { "terraform_fmt" },
          toml = { "taplo" },
          ["_"] = { "trim_whitespace" },
        },
        formatters = {
          shfmt = { prepend_args = { "-i", "2", "-ci" } },
        },
        format_on_save = function(buf)
          if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then return end
          return { timeout_ms = 1500 }
        end,
      }
    end,
  },

  -- Linting for things LSPs don't cover
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        dockerfile = { "hadolint" },
        terraform = { "tflint" },
      }

      local function try_lint()
        local names = vim.deepcopy(lint._resolve_linter_by_ft(vim.bo.filetype))
        -- GitHub Actions workflows
        if vim.api.nvim_buf_get_name(0):match("%.github/workflows/.*%.ya?ml$") then
          names[#names + 1] = "actionlint"
        end
        -- Only run linters that are actually installed
        names = vim.tbl_filter(function(n)
          local l = lint.linters[n]
          local cmd = type(l) == "table" and l.cmd or n
          if type(cmd) == "function" then cmd = cmd() end
          return vim.fn.executable(cmd) == 1
        end, names)
        if #names > 0 then lint.try_lint(names) end
      end

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
        callback = function() vim.defer_fn(try_lint, 100) end,
      })
      try_lint()
    end,
  },
}
