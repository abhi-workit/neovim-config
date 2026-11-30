local opt = vim.opt

-- Disable unused remote-plugin providers (each one costs startup time)
for _, p in ipairs({ "node", "perl", "python3", "ruby" }) do
  vim.g["loaded_" .. p .. "_provider"] = 0
end

-- UI
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.termguicolors = true
opt.showmode = false -- statusline shows it
opt.laststatus = 3 -- single global statusline
opt.cmdheight = 1
opt.pumheight = 12
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " ", fold = " ", foldopen = "\u{f47c}", foldclose = "\u{f460}", foldsep = " " }
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"
opt.winborder = "rounded" -- borders for hover/signature/diagnostic floats
opt.confirm = true
opt.shortmess:append({ W = true, I = true, c = true, C = true })

-- Editing
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftround = true
opt.smartindent = true
opt.virtualedit = "block"
opt.completeopt = { "menu", "menuone", "noselect" }
opt.formatoptions = "jcroqlnt"

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview of :s
opt.grepprg = "rg --vimgrep --smart-case"
opt.grepformat = "%f:%l:%c:%m"

-- Folding (treesitter-powered, all open by default)
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""

-- Files & performance
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.updatetime = 200
opt.timeoutlen = 300
opt.mouse = "a"
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- Windows WSL: use the Windows clipboard (from :h clipboard-wsl) unless win32yank is installed
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 0 then
  local paste = 'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))'
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = { ["+"] = "clip.exe", ["*"] = "clip.exe" },
    paste = { ["+"] = paste, ["*"] = paste },
    cache_enabled = 0,
  }
end

-- Clipboard is set after startup: querying the clipboard provider is slow
vim.schedule(function()
  opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"
end)

-- Extra filetype detection used by DevOps language servers
vim.filetype.add({
  extension = { tf = "terraform", tfvars = "terraform", hcl = "hcl", tpl = "gotmpl" },
  filename = {
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    [".env"] = "sh",
    ["Jenkinsfile"] = "groovy",
  },
  pattern = {
    [".*/templates/.*%.ya?ml"] = function(path)
      -- Helm chart templates (a Chart.yaml sits next to templates/)
      local chart = vim.fs.find("Chart.yaml", { upward = true, path = vim.fs.dirname(path) })[1]
      return chart and "helm" or nil
    end,
    [".*/templates/.*%.tpl"] = "helm",
    ["helmfile.*%.ya?ml"] = "helm",
    [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
    ["%.env%.[%w_.-]+"] = "sh",
    ["Dockerfile%..*"] = "dockerfile",
    [".*%.Dockerfile"] = "dockerfile",
  },
})
