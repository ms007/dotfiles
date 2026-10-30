-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- No format on save for C/C++
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_autoformat_c", { clear = true }),
  pattern = { "c", "cpp" },
  callback = function(ev)
    vim.b[ev.buf].autoformat = false
  end,
})

-- gf for TS path aliases ("@/foo" -> <project root>/foo)
-- isfname is global: "@" must count as a file name char so v:fname keeps the "@/" prefix
vim.opt.isfname:append("@-@")

function _G.TsAliasIncludeExpr(fname)
  if not fname:match("^@/") then
    return fname
  end
  local root = vim.fs.root(0, { "tsconfig.json", "jsconfig.json", "package.json" })
  return root and (root .. "/" .. fname:sub(3)) or fname
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ts_alias_gf", { clear = true }),
  pattern = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  callback = function(ev)
    vim.bo[ev.buf].includeexpr = "v:lua.TsAliasIncludeExpr(v:fname)"
  end,
})
