-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Remove LazyVim's sub-mappings of the groups we took over (see config/options.lua)
require("config.freed").del_global_maps()
-- Plugins loaded later may set global mappings in their config (e.g. Snacks toggles)
vim.api.nvim_create_autocmd("User", {
  pattern = "LazyLoad",
  callback = function()
    vim.schedule(require("config.freed").del_global_maps)
  end,
})

local map = vim.keymap.set

-- Editing
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })
map("x", "p", [["_dP]], { desc = "Paste without yanking" })
map({ "n", "x" }, "<leader>p", '"0p', { desc = "Paste last yank" })
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Buffers / windows
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save current buffer" })
map("n", "<leader>q", function()
  Snacks.bufdelete()
end, { desc = "Close current buffer" })
map("n", "<leader>Q", function()
  Snacks.bufdelete.other()
  vim.cmd("only")
end, { desc = "Close all other buffers" })
map("n", "<leader>v", "<C-w>v", { desc = "Split window vertically" })

-- Comments (Comment.nvim)
map("n", "<leader>c", "<Plug>(comment_toggle_linewise_current)", { desc = "Toggle line comment" })
map("x", "<leader>c", "<Plug>(comment_toggle_linewise_visual)", { desc = "Toggle line comment" })
map("n", "<leader>bc", "<Plug>(comment_toggle_blockwise_current)", { desc = "Toggle block comment" })
map("x", "<leader>bc", "<Plug>(comment_toggle_blockwise_visual)", { desc = "Toggle block comment" })

-- Git: Neogit instead of LazyVim's Lazygit on <leader>gg (Lazygit stays on <leader>gG)
map("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit" })

-- Diagnostics / formatting
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic under cursor" })
map({ "n", "x" }, "<leader>f", function()
  LazyVim.format({ force = true })
end, { desc = "Format buffer" })
