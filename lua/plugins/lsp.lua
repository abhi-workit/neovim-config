-- LSP via Neovim's native vim.lsp.config/vim.lsp.enable (0.11+).
-- nvim-lspconfig only supplies default server configs; mason installs binaries.

local has = function(bin) return vim.fn.executable(bin) == 1 end

-- Language servers (lspconfig names). Settings here override lspconfig defaults.
local servers = {
  -- Lua
  lua_ls = {
    settings = {
      Lua = {
        workspace = { checkThirdParty = false },
        completion = { callSnippet = "Replace" },
        hint = { enable = true, setType = false, paramType = true, arrayIndex = "Disable" },
        diagnostics = { disable = { "missing-fields" } },
      },
    },
  },

  -- Web
  vtsls = {
    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
    settings = {
      complete_function_calls = true,
      vtsls = {
        enableMoveToFileCodeAction = true,
        autoUseWorkspaceTsdk = true,
        experimental = { completion = { enableServerSideFuzzyMatch = true } },
        tsserver = { globalPlugins = {} }, -- vue plugin injected below
      },
      typescript = {
        updateImportsOnFileMove = { enabled = "always" },
        suggest = { completeFunctionCalls = true },
        inlayHints = {
          enumMemberValues = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          parameterNames = { enabled = "literals" },
          parameterTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          variableTypes = { enabled = false },
        },
      },
    },
  },
  vue_ls = {},
  eslint = { settings = { workingDirectories = { mode = "auto" } } },
  html = {},
  cssls = {},
  tailwindcss = {
    -- Only start in projects that actually use Tailwind (the server is heavy)
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, {
        "tailwind.config.js", "tailwind.config.cjs", "tailwind.config.mjs", "tailwind.config.ts",
      })
      if not root then
        local pkg = vim.fs.find("package.json", { upward = true, path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)) })[1]
        if pkg then
          local f = io.open(pkg, "r")
          local text = f and f:read("*a") or ""
          if f then f:close() end
          if text:find('"tailwindcss"', 1, true) then root = vim.fs.dirname(pkg) end
        end
      end
      if root then on_dir(root) end
    end,
  },
  emmet_language_server = {},
  jsonls = {
    before_init = function(_, cfg)
      cfg.settings.json.schemas = require("schemastore").json.schemas()
    end,
    settings = { json = { validate = { enable = true } } },
  },

  -- Backend
  basedpyright = {
    settings = {
      basedpyright = { analysis = { typeCheckingMode = "standard", autoImportCompletions = true } },
    },
  },
  ruff = {}, -- Python lint + fix (formatting is done by conform)
  clangd = { cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" } },

  -- DevOps / config
  bashls = {},
  dockerls = {},
  docker_compose_language_service = {},
  yamlls = {
    before_init = function(_, cfg)
      cfg.settings.yaml.schemas = vim.tbl_extend("force", cfg.settings.yaml.schemas or {},
        require("schemastore").yaml.schemas())
    end,
    settings = {
      redhat = { telemetry = { enabled = false } },
      yaml = {
        keyOrdering = false,
        format = { enable = true },
        validate = true,
        schemaStore = { enable = false, url = "" }, -- use SchemaStore.nvim instead
      },
    },
  },
  helm_ls = { settings = { ["helm-ls"] = { yamlls = { path = "yaml-language-server" } } } },
  terraformls = {},
  ansiblels = {},
  taplo = {}, -- TOML
  marksman = {}, -- Markdown
}

-- Only install toolchain-dependent servers when the toolchain exists
if has("go") then servers.gopls = {
  settings = {
    gopls = {
      gofumpt = true,
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      analyses = { unusedparams = true, nilness = true, unusedwrite = true },
      hints = {
        assignVariableTypes = true, compositeLiteralFields = true, constantValues = true,
        functionTypeParameters = true, parameterNames = true, rangeVariableTypes = true,
      },
    },
  },
} end
if has("cargo") then servers.rust_analyzer = {
  settings = { ["rust-analyzer"] = { check = { command = "clippy" }, cargo = { allFeatures = true } } },
} end
if has("java") then servers.jdtls = {} end
if has("go") then servers.sqls = {} end
if has("php") then servers.intelephense = {} end

-- Formatters / linters installed through mason (used by conform & nvim-lint)
local tools = {
  "stylua", "prettierd", "shfmt", "shellcheck", "hadolint", "actionlint", "tflint",
  -- debug adapters (lua/plugins/dap.lua)
  "js-debug-adapter", "debugpy", "codelldb", "bash-debug-adapter",
}
if has("go") then vim.list_extend(tools, { "goimports", "gofumpt", "delve" }) end

return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = { ui = { border = "rounded" } },
    config = function(_, opts)
      require("mason").setup(opts)
      -- Check for missing tools off the critical path (after the UI is up)
      vim.defer_fn(function()
        local registry = require("mason-registry")
        registry.refresh(function()
          for _, name in ipairs(tools) do
            local ok, pkg = pcall(registry.get_package, name)
            if ok and not pkg:is_installed() and not pkg:is_installing() then
              vim.notify("Mason: installing " .. name)
              pkg:install()
            end
          end
        end)
      end, 2000)
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "b0o/SchemaStore.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      -- Diagnostics look & feel
      vim.diagnostic.config({
        severity_sort = true,
        update_in_insert = false,
        underline = true,
        float = { border = "rounded", source = "if_many" },
        virtual_text = { spacing = 2, source = "if_many", prefix = "●" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "\u{f057} ",
            [vim.diagnostic.severity.WARN] = "\u{f071} ",
            [vim.diagnostic.severity.HINT] = "\u{f0eb} ",
            [vim.diagnostic.severity.INFO] = "\u{f05a} ",
          },
        },
      })

      -- Shared capabilities (completion snippets, etc. from blink)
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      -- Vue: let vtsls load the Vue TypeScript plugin shipped with vue-language-server
      local vue_path = vim.fn.expand("$MASON/packages/vue-language-server/node_modules/@vue/language-server")
      servers.vtsls.settings.vtsls.tsserver.globalPlugins = {
        {
          name = "@vue/typescript-plugin",
          location = vue_path,
          languages = { "vue" },
          configNamespace = "typescript",
          enableForWorkspaceTypeScriptVersions = true,
        },
      }

      for name, cfg in pairs(servers) do
        vim.lsp.config(name, cfg)
      end

      -- Install servers via mason; mason-lspconfig calls vim.lsp.enable() for them
      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(servers),
        -- tflint runs via nvim-lint, stylua via conform: don't also start them as LSPs
        automatic_enable = { exclude = { "stylua", "tflint" } },
      })

      -- Buffer-local keymaps when a server attaches
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          local function map(lhs, rhs, desc, mode)
            vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("gd", function() Snacks.picker.lsp_definitions() end, "Goto definition")
          map("gD", function() Snacks.picker.lsp_declarations() end, "Goto declaration")
          map("gR", function() Snacks.picker.lsp_references() end, "References")
          map("gI", function() Snacks.picker.lsp_implementations() end, "Goto implementation")
          map("gy", function() Snacks.picker.lsp_type_definitions() end, "Goto type definition")
          map("K", function() vim.lsp.buf.hover() end, "Hover")
          map("gK", vim.lsp.buf.signature_help, "Signature help")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>cl", "<cmd>checkhealth vim.lsp<cr>", "LSP info")
          map("<leader>cL", "<cmd>lsp restart<cr>", "Restart LSP")
          map("<leader>cA", function()
            vim.lsp.buf.code_action({ apply = true, context = { only = { "source" }, diagnostics = {} } })
          end, "Source action")
          map("<leader>co", function()
            vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
          end, "Organize imports")

          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
          end
          -- Python: let basedpyright handle hover, ruff does diagnostics/fixes
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end
        end,
      })
    end,
  },
}
