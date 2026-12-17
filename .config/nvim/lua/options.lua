local o = vim.o

vim.g.mapleader = " "

o.laststatus = 3 -- global statusline
o.showmode = false

o.clipboard = ""

vim.opt.fixendofline = true

-- Indenting
o.expandtab = true
o.shiftwidth = 2
o.smartindent = true
o.tabstop = 2
o.softtabstop = 2

-- Folding
-- foldmethod/foldexpr are set per window by nvim-ufo (lua/plugins/folding.lua);
-- a manual treesitter foldexpr here conflicts with ufo and breaks `za`
vim.opt.foldenable = true
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.sessionoptions:remove("folds")

-- vim.opt.fillchars = { eob = " " }
o.ignorecase = true
o.smartcase = true
o.mouse = "a"

o.number = true

o.signcolumn = "yes"
o.splitbelow = true
o.splitright = true
o.termguicolors = true
o.timeoutlen = 400
o.undofile = true
o.cursorline = true

-- add binaries installed by mason.nvim to path
local is_windows = vim.loop.os_uname().sysname == "Windows_NT"
vim.env.PATH = vim.env.PATH .. (is_windows and ";" or ":") .. vim.fn.stdpath("data") .. "/mason/bin"

-- display relative line numbers in the left gutter
vim.wo.relativenumber = true

vim.opt.listchars = { nbsp = "·" }
vim.opt.list = true

vim.api.nvim_set_hl(0, "SpecialKey", { fg = "#FF0000", bg = "#00FF00" })

-- from https://influentcoder.com/posts/nvim-diagnostics/
vim.diagnostic.config({
  virtual_text = true, -- show inline messages
  signs = true, -- show signs in the gutter
  underline = true, -- underline problematic text
  update_in_insert = false, -- don't update diagnostics while typing
  severity_sort = true, -- sort diagnostics by severity
})

vim.opt.swapfile = false
