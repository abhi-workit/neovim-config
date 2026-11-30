-- Light theme: white background, black interface text.
-- Every UI element (start screen, statusline, explorer, finder, popups, menus, icons,
-- borders, line numbers) is black on white. Code keeps tokyonight's syntax colors
-- (its light "day" variant, so they stay readable on white).
local WHITE, BLACK = "#ffffff", "#000000"
-- The only grays: faint guides and the current-line / menu-selection bars,
-- which would otherwise hide text or overpower the code.
local GUIDE, CURSORLINE, MENU_SEL = "#d0d0d0", "#f0f0f0", "#e0e0e0"

-- Highlight groups that belong to the interface (anything else is left alone)
local ui_prefixes = { "Snacks", "WhichKey", "Lazy", "Mason", "Trouble", "GrugFar", "MiniIcons", "BlinkCmp", "DapUI" }
local ui_groups = {
  "Directory", "Title", "FloatTitle", "FloatFooter", "FloatBorder", "LineNr", "LineNrAbove", "LineNrBelow",
  "CursorLineNr", "FoldColumn", "MoreMsg", "ModeMsg", "MsgArea", "Question", "StatusLine", "StatusLineNC",
  "TabLine", "TabLineFill", "WinBar", "WinBarNC", "Pmenu", "PmenuSbar", "PmenuKind", "PmenuExtra",
  "PmenuMatch", "qfFileName", "qfLineNr", "MatchParen", "NormalFloat",
}
-- Faint decorations
local guide_groups = {
  "Whitespace", "NonText", "SpecialKey", "SnacksIndent", "SnacksIndent1", "SnacksIndent2", "SnacksIndent3",
  "SnacksIndent4", "SnacksIndent5", "SnacksIndent6", "SnacksIndent7", "SnacksIndent8", "SnacksPickerTree",
  "TroubleIndent", "TroubleIndentFoldClosed", "TroubleIndentFoldOpen", "LazyProgressTodo",
}
-- Left as they are: these show code or are meant to fade text
local keep = { BlinkCmpGhostText = true, SnacksPickerCode = true, TroubleCode = true }

local function luminance(n)
  local r, g, b = bit.rshift(n, 16), bit.band(bit.rshift(n, 8), 255), bit.band(n, 255)
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
end

local function is_ui(name)
  if keep[name] then return false end
  for _, p in ipairs(ui_prefixes) do
    if name:sub(1, #p) == p then return true end
  end
  return vim.tbl_contains(ui_groups, name)
end

-- Rewrite the final (resolved) colors of every interface group to black text on white.
-- Runs after the colorscheme loads and after each plugin loads (plugins define their
-- own highlight groups, often linked to syntax colors).
local function apply_ui_colors()
  local set = vim.api.nvim_set_hl
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    if is_ui(name) then
      local h = vim.api.nvim_get_hl(0, { name = name, link = false })
      local new = {
        bold = h.bold, italic = h.italic, underline = h.underline, undercurl = h.undercurl,
        strikethrough = h.strikethrough, nocombine = h.nocombine,
      }
      if h.bg and h.bg ~= 0xffffff and luminance(h.bg) < 0.6 then
        new.bg, new.fg = BLACK, WHITE -- colored badge -> black badge with white text
      else
        new.bg = h.bg and WHITE or nil
        if h.fg then new.fg = (h.fg == h.bg) and WHITE or BLACK end -- fg == bg means "hidden"
      end
      set(0, name, new)
    end
  end

  for _, g in ipairs(guide_groups) do set(0, g, { fg = GUIDE }) end
  set(0, "WinSeparator", { fg = BLACK })
  set(0, "CursorLine", { bg = CURSORLINE })
  set(0, "CursorLineNr", { fg = BLACK, bold = true })
  set(0, "Folded", { fg = BLACK, bg = CURSORLINE })
  set(0, "Pmenu", { fg = BLACK, bg = WHITE })
  set(0, "PmenuSel", { bg = MENU_SEL, bold = true })
  set(0, "PmenuMatchSel", { fg = BLACK, bg = MENU_SEL, bold = true })
  set(0, "PmenuThumb", { bg = BLACK })
  set(0, "BlinkCmpMenuSelection", { bg = MENU_SEL, bold = true })
  set(0, "SnacksPickerListCursorLine", { bg = MENU_SEL, bold = true })
  set(0, "BlinkCmpLabelMatch", { fg = BLACK, bold = true, underline = true })
  set(0, "SnacksPickerMatch", { fg = BLACK, bold = true, underline = true })
  set(0, "BlinkCmpSignatureHelpActiveParameter", { fg = WHITE, bg = BLACK, bold = true })
  set(0, "BlinkCmpDocSeparator", { fg = BLACK })
  -- Selected text and search matches: white on black
  for _, g in ipairs({ "Visual", "VisualNOS", "Search", "QuickFixLine", "WildMenu" }) do
    set(0, g, { fg = WHITE, bg = BLACK })
  end
  for _, g in ipairs({ "IncSearch", "CurSearch", "TabLineSel", "FlashLabel" }) do
    set(0, g, { fg = WHITE, bg = BLACK, bold = true })
  end
  set(0, "SnacksDashboardHeader", { fg = BLACK, bold = true })
  set(0, "SnacksDashboardKey", { fg = WHITE, bg = BLACK, bold = true })
  set(0, "WhichKey", { fg = BLACK, bold = true })
end

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "day",
      light_style = "day",
      styles = { sidebars = "transparent", floats = "transparent" },
      -- pure white backgrounds everywhere
      on_colors = function(c)
        for _, k in ipairs({ "bg", "bg_dark", "bg_dark1", "bg_float", "bg_popup", "bg_sidebar", "bg_statusline" }) do
          c[k] = WHITE
        end
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      local group = vim.api.nvim_create_augroup("user_ui_colors", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = apply_ui_colors })
      local pending = false
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "LazyLoad", -- a plugin just loaded and may have defined new groups
        callback = function()
          if pending then return end
          pending = true
          vim.schedule(function()
            pending = false
            apply_ui_colors()
          end)
        end,
      })
      vim.o.background = "light"
      vim.cmd.colorscheme("tokyonight-day")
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
          -- white statusline with black text; the mode block is black with white text
          theme = (function()
            local mode = {
              a = { fg = WHITE, bg = BLACK, gui = "bold" },
              b = { fg = BLACK, bg = WHITE },
              c = { fg = BLACK, bg = WHITE },
            }
            return { normal = mode, insert = mode, visual = mode, replace = mode, command = mode,
              terminal = mode, inactive = mode }
          end)(),
          globalstatus = true,
          component_separators = "",
          section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", { "diff", colored = false } },
          lualine_c = {
            { "diagnostics", colored = false },
            { "filetype", icon_only = true, colored = false, separator = "", padding = { left = 1, right = 0 } },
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
