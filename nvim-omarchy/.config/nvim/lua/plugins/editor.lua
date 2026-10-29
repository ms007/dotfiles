return {
  -- Detect tabstop and shiftwidth automatically
  { "NMAC427/guess-indent.nvim", opts = {} },

  -- mini.surround on the default sa/sd/sr keys instead of LazyVim's gsa/gsd/gsr
  {
    "nvim-mini/mini.surround",
    opts = {
      mappings = {
        add = "sa",
        delete = "sd",
        find = "sf",
        find_left = "sF",
        highlight = "sh",
        replace = "sr",
        update_n_lines = "sn",
      },
    },
  },

  -- Completion: <C-y> accepts, <Enter> is always a new line
  {
    "saghen/blink.cmp",
    opts = {
      keymap = { preset = "default" },
    },
  },
}
