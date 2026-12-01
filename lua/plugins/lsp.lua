return {
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = {
      "neovim/nvim-lspconfig",
      { "nvim-telescope/telescope.nvim", branch = "0.1.x", dependencies = { "nvim-lua/plenary.nvim" } }, -- optional: you can also use fzf-lua, snacks, mini-pick instead.
    },
    ft = "python", -- Load when opening Python files
    keys = {
      -- { ",v", "<cmd>VenvSelect<cr>" }, -- Open picker on keymap
    },
    opts = { -- this can be an empty lua table - just showing below for clarity.
      search = {}, -- if you add your own searches, they go here.
      options = {}, -- if you add plugin options, they go here.
    },
  },

  -- Glance.nvim - 类似 GoLand Cmd+Y 的代码预览（定义/引用/类型定义）
  {
    "dnlhc/glance.nvim",
    event = "LspAttach",
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("glance_list_window", { clear = true }),
        pattern = "Glance",
        callback = function()
          -- The floating list inherits cursor and scroll binding from the source window.
          vim.opt_local.cursorbind = false
          vim.opt_local.scrollbind = false
        end,
      })

      require("glance").setup({
        border = {
          enable = true,
          top_char = "▀",
          bottom_char = "▄",
        },
        theme = {
          enable = true,
          mode = "auto",
        },
        folds = {
          fold_closed = "",
          fold_open = "",
          folded = true,
        },
      })
    end,
    keys = {
      { "gp", "<cmd>Glance definitions<cr>", desc = "[Glance] Preview definitions" },
      { "gP", "<cmd>Glance type_definitions<cr>", desc = "[Glance] Preview type definitions" },
      { "gr", "<cmd>Glance references<cr>", desc = "[Glance] Preview references" },
      { "gy", "<cmd>Glance implementations<cr>", desc = "[Glance] Preview implementations" },
    },
  },
}
