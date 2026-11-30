-- Neovim config entry point (requires Neovim >= 0.12)
if vim.fn.has("nvim-0.12") == 0 then
  vim.api.nvim_echo({
    { "This config needs Neovim 0.12 or newer (you have " .. tostring(vim.version()) .. ").\n", "ErrorMsg" },
    { "See docs/installation.md for how to install a current Neovim.", "WarningMsg" },
  }, true, {})
  return
end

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
