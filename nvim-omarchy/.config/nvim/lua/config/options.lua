-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.relativenumber = true
vim.opt.scrolloff = 10
vim.opt.hlsearch = false
vim.opt.swapfile = false
vim.opt.inccommand = "split"
vim.opt.updatetime = 50
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Format on save (Omarchy turns this off); C/C++ is excluded in config/autocmds.lua
vim.g.autoformat = true

-- LazyVim <leader> groups that are taken over by own single-key mappings
-- (<leader>w = save, <leader>c = comment, ...). Their LazyVim sub-mappings are
-- removed via config/freed.lua, so the own mapping fires without delay.
vim.g.freed_leader_groups = { "w", "x", "q", "f", "c", "u", "d", "b" }
-- Own sub-mappings inside those groups that must survive
vim.g.kept_leader_maps = { "bc" }
