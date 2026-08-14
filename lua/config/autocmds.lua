-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- 保存前用 goimports 同步处理当前 buffer：
--   * 通过 stdin/stdout 直接拿到整理后的文本，再写回 buffer
--   * 处理的是 buffer 最新内容，避免 LSP code action 异步带来的版本错位
--     （Buffer ... newer than edits）和 UI 卡顿
--   * 走 buffer 而不是磁盘，所以不会触发外部变更感知
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("go_organize_imports", { clear = true }),
  pattern = "*.go",
  callback = function(event)
    if vim.fn.executable("goimports") == 0 then
      return
    end

    local bufnr = event.buf
    local original = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    local input = table.concat(original, "\n")
    if #original > 0 then
      input = input .. "\n"
    end

    local result = vim.system(
      { "goimports", "-srcdir", vim.api.nvim_buf_get_name(bufnr) },
      { stdin = input, text = true }
    ):wait(3000)

    if not result or result.code ~= 0 or not result.stdout or result.stdout == "" then
      if result and result.stderr and result.stderr ~= "" then
        vim.notify("[goimports] " .. result.stderr, vim.log.levels.WARN)
      end
      return
    end

    local stdout = result.stdout:gsub("\n$", "")
    local new_lines = vim.split(stdout, "\n", { plain = true })
    if vim.deep_equal(new_lines, original) then
      return
    end

    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
  end,
})

-- 外部变更感知：磁盘上的文件被外部进程（gopls/git/格式化工具等）修改时
--   buffer 干净 -> 自动重载并提示
--   buffer 有未保存改动 -> 保留本地内容并弹出警告，由你手动决定怎么合并
local file_changed_group = vim.api.nvim_create_augroup("external_file_change", { clear = true })

-- 主动触发 checktime 的更多时机（options.lua 已有 FocusGained/BufEnter/CursorHold）
-- 写盘之后立即 checktime，便于第一时间发现 gopls 等工具改动磁盘
vim.api.nvim_create_autocmd({ "BufWritePost", "TermLeave" }, {
  group = file_changed_group,
  pattern = "*",
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      pcall(vim.cmd, "checktime")
    end
  end,
})

vim.api.nvim_create_autocmd("FileChangedShell", {
  group = file_changed_group,
  pattern = "*",
  callback = function(event)
    local file = vim.fn.fnamemodify(event.file or vim.api.nvim_buf_get_name(event.buf), ":~:.")

    -- v:fcs_reason: "deleted" / "conflict" / "changed" / "mode" / "time"
    if vim.v.fcs_reason == "deleted" then
      vim.v.fcs_choice = ""
      vim.notify(("[external] file deleted on disk: %s"):format(file), vim.log.levels.WARN)
      return
    end

    if vim.bo[event.buf].modified then
      -- 当前 buffer 有未保存改动，保留本地版本，不要覆盖
      vim.v.fcs_choice = "ask"
      vim.schedule(function()
        vim.notify(
          ("[external] %s 在磁盘上被外部修改，但当前 buffer 有未保存改动。\n"
            .. "  :e! 放弃本地改动并加载磁盘最新版本\n"
            .. "  :w  用本地版本覆盖磁盘文件\n"
            .. "  :diffsplit %% 对比差异"):format(file),
          vim.log.levels.WARN
        )
      end)
      return
    end

    -- buffer 干净：自动加载磁盘上的最新内容
    vim.v.fcs_choice = "reload"
    vim.schedule(function()
      vim.notify(("[external] reloaded %s"):format(file), vim.log.levels.INFO)
    end)
  end,
})
