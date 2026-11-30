-- nvim-treesitter `main` branch (the rewrite for Neovim 0.11+).
-- Parsers compile with the `tree-sitter` CLI + a C compiler.
local ensure = {
  -- core / vim
  "bash", "c", "diff", "lua", "luadoc", "query", "regex", "vim", "vimdoc",
  "markdown", "markdown_inline", "comment",
  -- web
  "html", "css", "scss", "javascript", "jsdoc", "typescript", "tsx", "json", "json5",
  "vue", "svelte", "astro", "graphql", "prisma", "http",
  -- backend
  "python", "go", "gomod", "gosum", "gowork", "rust", "java", "php", "sql", "cpp",
  -- devops / config
  "yaml", "toml", "xml", "dockerfile", "hcl", "terraform", "helm", "make", "cmake",
  "nginx", "ini", "gotmpl", "jinja", "groovy", "requirements", "ssh_config",
  "git_config", "gitcommit", "git_rebase", "gitignore", "gitattributes",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      local installed = {}
      for _, lang in ipairs(ts.get_installed()) do installed[lang] = true end
      local missing = vim.tbl_filter(function(l) return not installed[l] end, ensure)
      if #missing > 0 then ts.install(missing) end

      -- Blocking install of every parser above (used for headless setup, see docs/installation.md)
      vim.api.nvim_create_user_command("TSInstallConfigured", function()
        ts.install(ensure):wait(1800000)
      end, { desc = "Install all configured treesitter parsers and wait" })

      local available ---@type table<string, boolean>?
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if not lang then return end

          if not installed[lang] then
            -- Auto-install any parser we don't have yet, then retry.
            available = available or {}
            if vim.tbl_isempty(available) then
              for _, l in ipairs(ts.get_available()) do available[l] = true end
            end
            if not available[lang] then return end
            installed[lang] = true
            ts.install({ lang }):await(function()
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(ev.buf) then pcall(vim.treesitter.start, ev.buf, lang) end
              end)
            end)
            return
          end

          if pcall(vim.treesitter.start, ev.buf, lang) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Textobject queries (used by mini.ai) + function/class motions
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    config = function()
      require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
      local move = require("nvim-treesitter-textobjects.move")
      local maps = {
        ["]f"] = { move.goto_next_start, "@function.outer", "Next function" },
        ["[f"] = { move.goto_previous_start, "@function.outer", "Prev function" },
        ["]c"] = { move.goto_next_start, "@class.outer", "Next class" },
        ["[c"] = { move.goto_previous_start, "@class.outer", "Prev class" },
        ["]a"] = { move.goto_next_start, "@parameter.inner", "Next argument" },
        ["[a"] = { move.goto_previous_start, "@parameter.inner", "Prev argument" },
      }
      for key, m in pairs(maps) do
        vim.keymap.set({ "n", "x", "o" }, key, function()
          if vim.wo.diff and key:find("[cC]") then return vim.cmd.normal({ key, bang = true }) end
          m[1](m[2], "textobjects")
        end, { desc = m[3] })
      end
    end,
  },
}
