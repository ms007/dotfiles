-- Search mappings from the kickstart config, on top of LazyVim's Snacks picker
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        win = {
          input = {
            keys = {
              ["jk"] = { "close", mode = "i" },
            },
          },
        },
      },
      -- Oil is the file explorer for directories
      explorer = { replace_netrw = false },
    },
  -- stylua: ignore
  keys = {
    { "<leader>sh", function() Snacks.picker.help() end, desc = "Search Help" },
    { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Search Keymaps" },
    { "<leader>sf", function() Snacks.picker.files() end, desc = "Search Files" },
    { "<leader>ss", function() Snacks.picker.pickers() end, desc = "Search Select Picker" },
    { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Search current Word", mode = { "n", "x" } },
    { "<leader>sg", function() Snacks.picker.grep() end, desc = "Search by Grep" },
    { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Search Diagnostics" },
    { "<leader>sr", function() Snacks.picker.resume() end, desc = "Search Resume" },
    { "<leader>s.", function() Snacks.picker.recent() end, desc = "Search Recent Files" },
    { "<leader>sc", function() Snacks.picker.commands() end, desc = "Search Commands" },
    { "<leader><leader>", function() Snacks.picker.buffers() end, desc = "Find existing buffers" },
    { "<leader>/", function() Snacks.picker.lines() end, desc = "Fuzzily search in current buffer" },
    { "<leader>s/", function() Snacks.picker.grep_buffers() end, desc = "Search in Open Files" },
    { "<leader>sn", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Search Neovim files" },
  },
  },
  -- <leader>sr is "resume" above; grug-far stays available via :GrugFar
  {
    "MagicDuck/grug-far.nvim",
    optional = true,
    keys = function(_, keys)
      return vim.tbl_filter(function(k)
        return k[1] ~= "<leader>sr"
      end, keys)
    end,
  },
}
