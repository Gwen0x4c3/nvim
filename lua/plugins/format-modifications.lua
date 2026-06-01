return {
  {
    -- Format only changed lines on save (like VS Code's modificationsIfAvailable)
    -- Based on: https://github.com/stevearc/conform.nvim/issues/92
    name = "format-hunks",
    dir = vim.fn.stdpath("config"),
    event = "VeryLazy",
    config = function()
      local conform = require("conform")

      ---@type string[] Filetypes where range formatting is unreliable (fallback to full format)
      local range_ignore_filetypes = { "lua" }

      ---Format git hunks only (changed lines), falling back to full-file format.
      ---Behaves like VS Code's `editor.formatOnSaveMode: "modificationsIfAvailable"`.
      local function format_hunks()
        -- For filetypes with bad range formatting, just do full format
        if vim.tbl_contains(range_ignore_filetypes, vim.bo.filetype) then
          conform.format({ lsp_format = "fallback", timeout_ms = 500 })
          return
        end

        local ok, gitsigns = pcall(require, "gitsigns")
        if not ok then
          -- No gitsigns, fall back to full format
          conform.format({ lsp_format = "fallback", timeout_ms = 500 })
          return
        end

        local hunks = gitsigns.get_hunks()

        -- No hunks at all - not a git repo or no changes; do nothing
        if hunks == nil or #hunks == 0 then
          return
        end

        -- Check for untracked files: format entire file
        local buf_status = vim.b.gitsigns_status_dict
        if buf_status and buf_status.added == nil and (buf_status.head == "?" or buf_status.head == nil) then
          conform.format({ lsp_format = "fallback", timeout_ms = 500 })
          return
        end

        -- Iterate in reverse so earlier line numbers aren't shifted by later edits
        for i = #hunks, 1, -1 do
          local hunk = hunks[i]
          if hunk ~= nil and hunk.type ~= "delete" then
            local start = math.max(1, hunk.added.start)
            local last = start + hunk.added.count
            -- nvim_buf_get_lines is 0-indexed
            local last_hunk_line = vim.api.nvim_buf_get_lines(0, last - 2, last - 1, true)[1] or ""
            local range = {
              start = { start, 0 },
              ["end"] = { last - 1, #last_hunk_line },
            }
            conform.format({ lsp_format = "fallback", timeout_ms = 500, range = range })
          end
        end
      end

      -- Override LazyVim's default format_on_save to use hunk-aware formatting
      conform.formatters_by_ft = conform.formatters_by_ft or {}
      conform.setup({
        format_on_save = function(_bufnr)
          format_hunks()
        end,
      })

      -- Expose as command for manual use
      vim.api.nvim_create_user_command("FormatHunks", format_hunks, {
        desc = "Format only changed lines (git hunks)",
      })
    end,
  },
}
