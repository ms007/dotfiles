-- Own gitsigns mappings on top of LazyVim's (]h/[h and <leader>gh* stay available)
return {
  "lewis6991/gitsigns.nvim",
  opts = function(_, opts)
    local lazyvim_on_attach = opts.on_attach
    opts.on_attach = function(bufnr)
      if lazyvim_on_attach then
        lazyvim_on_attach(bufnr)
      end
      local gitsigns = require("gitsigns")

      local function map(mode, l, r, desc)
        vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
      end

      -- Navigation
      map("n", "]c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gitsigns.nav_hunk("next")
        end
      end, "Jump to next git change")
      map("n", "[c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gitsigns.nav_hunk("prev")
        end
      end, "Jump to previous git change")

      -- Actions
      map("v", "<leader>hs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Stage hunk")
      map("v", "<leader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Reset hunk")
      map("n", "<leader>hs", gitsigns.stage_hunk, "Stage hunk")
      map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
      map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
      map("n", "<leader>hu", gitsigns.stage_hunk, "Undo stage hunk")
      map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
      map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
      map("n", "<leader>hb", gitsigns.blame_line, "Blame line")
      map("n", "<leader>hd", gitsigns.diffthis, "Diff against index")
      map("n", "<leader>hD", function()
        gitsigns.diffthis("@")
      end, "Diff against last commit")

      -- Toggles
      map("n", "<leader>tb", gitsigns.toggle_current_line_blame, "Toggle git blame line")
      map("n", "<leader>tD", gitsigns.preview_hunk_inline, "Toggle git show deleted")
    end
  end,
}
