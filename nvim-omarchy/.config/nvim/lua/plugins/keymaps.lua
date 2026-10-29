-- Adapt LazyVim's keymaps to the own layout (see vim.g.freed_leader_groups in config/options.lua)
local freed = require("config.freed")

local function filter(_, keys)
  return freed.filter_keys(keys)
end

local specs = {
  -- which-key: drop the group labels/proxies of freed groups (e.g. <leader>w = <c-w> proxy)
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      local groups = vim.tbl_map(function(g)
        return "<leader>" .. g
      end, vim.g.freed_leader_groups)
      local function drop(lhs)
        return type(lhs) == "string" and (freed.is_freed(lhs) or vim.tbl_contains(groups, lhs))
      end
      local function strip(spec)
        local out = {}
        for k, v in pairs(spec) do
          if type(k) == "number" and type(v) == "table" then
            if not drop(v[1]) then
              table.insert(out, strip(v))
            end
          else
            out[k] = v
          end
        end
        return out
      end
      opts.spec = strip(opts.spec or {})
    end,
  },

  -- ]c/[c are git hunks (see gitsigns.lua), not classes
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    opts = function(_, opts)
      local moves = vim.tbl_get(opts, "move", "keys") or {}
      for _, keymaps in pairs(moves) do
        keymaps["]c"], keymaps["[c"], keymaps["]C"], keymaps["[C"] = nil, nil, nil, nil
      end
    end,
  },

  -- LSP: own gr* mappings (kickstart style) instead of LazyVim's `gr` (nowait) and <leader>c* code group
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      for _, server in pairs(opts.servers or {}) do
        if type(server) == "table" and server.keys then
          server.keys = vim.tbl_filter(function(k)
            return k[1] ~= "gr" and not freed.is_freed(k[1])
          end, server.keys)
        end
      end
      opts.servers["*"] = opts.servers["*"] or {}
      opts.servers["*"].keys = opts.servers["*"].keys or {}
      -- stylua: ignore
      vim.list_extend(opts.servers["*"].keys, {
        { "grn", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
        { "gra", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "x" }, has = "codeAction" },
        { "grr", function() Snacks.picker.lsp_references() end, desc = "References", nowait = true },
        { "gri", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
        { "grd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition" },
        { "grD", vim.lsp.buf.declaration, desc = "Goto Declaration" },
        { "grt", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto Type Definition" },
        { "gO", function() Snacks.picker.lsp_symbols() end, desc = "Document Symbols" },
        { "gW", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Workspace Symbols" },
        { "<leader>th", function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
        end, desc = "Toggle Inlay Hints", has = "inlayHint" },
      })
    end,
  },
}

-- Plugins whose LazyVim key specs contain sub-mappings of freed groups
for _, name in ipairs({
  "folke/snacks.nvim",
  "folke/trouble.nvim",
  "folke/todo-comments.nvim",
  "folke/persistence.nvim",
  "akinsho/bufferline.nvim",
  "stevearc/conform.nvim",
  "mason-org/mason.nvim",
  "mfussenegger/nvim-dap",
  "rcarriga/nvim-dap-ui",
  "MagicDuck/grug-far.nvim",
}) do
  table.insert(specs, { name, optional = true, keys = filter })
end

return specs
