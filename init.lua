-- Neovim config entry point (requires Neovim >= 0.11)
vim.loader.enable() -- byte-compile & cache Lua modules for faster startup

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.lazy")

-- keymaps/autocmds don't need to block the first screen draw
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    require("config.keymaps")
    require("config.autocmds")
  end,
})
