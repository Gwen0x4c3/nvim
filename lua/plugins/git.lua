return {
  -- {
  --   "tveskag/nvim-blame-line",
  -- },
  {
    "kdheepak/lazygit.nvim",
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    keys = {
      { "<leader>gg", "<cmd>LazyGit<cr>",            desc = "LazyGit" },
      { "<leader>gf", "<cmd>LazyGitCurrentFile<cr>", desc = "LazyGit current file" },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPost",
    enabled = true,
    opts = {
      signcolumn = true,
      numhl = true,
      current_line_blame = true,
      attach_to_untracked = true,
      preview_config = {
        border = "rounded",
      },
      on_attach = function(bufnr)
        require("snacks")
            .toggle({
              name = "line blame",
              get = function()
                return require("gitsigns.config").config.current_line_blame
              end,
              set = function(enabled)
                require("gitsigns").toggle_current_line_blame(enabled)
              end,
            })
            :map("<leader>gt")
        require("snacks")
            .toggle({
              name = "word diff",
              get = function()
                return require("gitsigns.config").config.word_diff
              end,
              set = function(enabled)
                require("gitsigns").toggle_word_diff(enabled)
              end,
            })
            :map("<leader>gw")
      end,
    },
    config = function(_, opts)
      require("gitsigns").setup(opts)
    end,
  },
  {
    "Yu-Leo/blame-column.nvim",
    cmd = "BlameColumnToggle",
    keys = {
      { "<leader>ga", "<cmd>BlameColumnToggle<cr>", desc = "Toggle Git Blame Column" },
    },
    opts = {
      structurizer_fn = function(info, line)
        if line.is_modified then
          return require("blame-column.structurizers").colorized_date_author(info, line)
        end

        return {
          format = " %s %s ",
          fields = {
            { text = os.date("%Y-%m-%d", line.author_time) },
            { text = line.author },
          },
          hl = line.hash,
        }
      end,
    },
  },
  {
    "folke/snacks.nvim",
    optional = true,
    keys = {
      { "<leader>gd", false },
    },
  },
  {
    "sindrets/diffview.nvim",
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>",             desc = "DiffView Open (working tree)" },
      { "<leader>gm", "<cmd>DiffviewOpen master...HEAD<cr>", desc = "DiffView vs master (3-dot)" },
      { "<leader>gh", "<cmd>DiffviewFileHistory<cr>",      desc = "DiffView History (all)" },
      { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>",    desc = "DiffView File History" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>",            desc = "DiffView Close" },
    },
    opts = function()
      local actions = require("diffview.actions")
      return {
        hooks = {
          diff_buf_read = function()
            -- Auto-unfold all unchanged context when a diff buffer opens
            vim.schedule(function()
              vim.cmd("normal! zR")
            end)
          end,
        },
        keymaps = {
          view = {
            { "n", "<leader>uf", actions.open_all_folds,  { desc = "Unfold all context" } },
            { "n", "<leader>cf", actions.close_all_folds, { desc = "Collapse all context" } },
          },
        },
      }
    end,
  }
}

