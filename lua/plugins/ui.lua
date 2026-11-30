return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
      styles = { sidebars = "dark", floats = "dark" },
      -- Pure black UI: every background is #000000; only cursorline,
      -- selection and borders keep subtle grays so they stay visible.
      on_colors = function(c)
        local black = "#000000"
        c.bg = black
        c.bg_dark = black
        c.bg_dark1 = black
        c.bg_float = black
        c.bg_popup = black
        c.bg_sidebar = black
        c.bg_statusline = black
        c.bg_highlight = "#121212" -- cursorline
        c.bg_visual = "#283457" -- selection
        c.border = "#3b4261"
      end,
      on_highlights = function(hl, c)
        hl.FloatBorder = { fg = c.border, bg = c.bg_float }
        hl.WinSeparator = { fg = c.border, bold = true }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- Icons (mini.icons is faster than nvim-web-devicons and can mock it)
  {
    "nvim-mini/mini.icons",
    opts = {
      file = { [".eslintrc.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" } },
      filetype = { dotenv = { glyph = "\u{f462}", hl = "MiniIconsYellow" } },
    },
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      return {
        options = {
          theme = "auto",
          globalstatus = true,
          component_separators = "",
          section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff" },
          lualine_c = {
            { "diagnostics" },
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            { "filename", path = 1 },
          },
          lualine_x = {
            {
              function()
                local names = {}
                for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do names[#names + 1] = c.name end
                return #names > 0 and ("\u{f085} " .. table.concat(names, ",")) or ""
              end,
            },
            { require("lazy.status").updates, cond = require("lazy.status").has_updates },
          },
          lualine_y = { "progress", "location" },
          lualine_z = { function() return "\u{f017} " .. os.date("%R") end },
        },
        extensions = { "lazy", "mason", "quickfix" },
      }
    end,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
        { "<leader>d", group = "debug" },
        { "<leader>f", group = "file/find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>q", group = "quit/session" },
        { "<leader>s", group = "search" },
        { "<leader>u", group = "ui toggles" },
        { "<leader>w", group = "window" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
        { "gs", group = "surround" },
      },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
    },
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Prev todo" },
      { "<leader>st", function() Snacks.picker.todo_comments() end, desc = "Todo comments" },
    },
  },
}
