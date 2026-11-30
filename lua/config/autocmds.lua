local function augroup(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end
local au = vim.api.nvim_create_autocmd

-- Highlight yanked text
au("TextYankPost", {
  group = augroup("yank"),
  callback = function() (vim.hl or vim.highlight).on_yank({ timeout = 150 }) end,
})

-- Reload file if changed outside Neovim
au({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then vim.cmd("checktime") end
  end,
})

-- Equalize splits when the terminal is resized
au("VimResized", { group = augroup("resize"), command = "tabdo wincmd =" })

-- Restore cursor position when reopening a file
au("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(ev)
    local ignore = { gitcommit = true, gitrebase = true }
    if ignore[vim.bo[ev.buf].filetype] or vim.b[ev.buf].last_loc_done then return end
    vim.b[ev.buf].last_loc_done = true
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close helper windows with `q`
au("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "lspinfo", "man", "qf", "checkhealth", "notify", "query", "grug-far", "startuptime" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close" })
  end,
})

-- Wrap + spellcheck for prose
au("FileType", {
  group = augroup("prose"),
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Languages that conventionally use 4-space or real tabs
au("FileType", {
  group = augroup("indent"),
  pattern = { "python", "rust", "java", "c", "cpp", "php" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
  end,
})
au("FileType", {
  group = augroup("tabs"),
  pattern = { "go", "make" },
  callback = function() vim.opt_local.expandtab = false end,
})

-- Create missing parent dirs on save
au("BufWritePre", {
  group = augroup("mkdir"),
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then return end
    local file = (vim.uv or vim.loop).fs_realpath(ev.match) or ev.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})
