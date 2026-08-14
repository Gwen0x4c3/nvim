local mod_cache = nil
local std_lib = nil

local function is_non_file_uri(name)
  return name:match("^%a[%w+.-]*://") ~= nil
end

local function identify_go_dir(envvar_id, suffix)
  vim.system({ "go", "env", envvar_id }, { text = true }, function(output)
    local dir = vim.trim(output.stdout or "")
    if output.code ~= 0 or dir == "" then
      return
    end

    if suffix then
      dir = dir .. suffix
    end

    if envvar_id == "GOMODCACHE" then
      mod_cache = dir
    elseif envvar_id == "GOROOT" then
      std_lib = dir
    end
  end)
end

local function get_go_root(fname)
  if mod_cache and vim.startswith(fname, mod_cache) then
    local clients = vim.lsp.get_clients({ name = "gopls" })
    if #clients > 0 then
      return clients[#clients].config.root_dir
    end
  end

  if std_lib and vim.startswith(fname, std_lib) then
    local clients = vim.lsp.get_clients({ name = "gopls" })
    if #clients > 0 then
      return clients[#clients].config.root_dir
    end
  end

  return vim.fs.root(fname, "go.work") or vim.fs.root(fname, "go.mod") or vim.fs.root(fname, ".git")
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {
          root_dir = function(bufnr, on_dir)
            local fname = vim.api.nvim_buf_get_name(bufnr)

            -- Diffview names staged/index buffers as diffview://... while keeping
            -- buftype empty, so Neovim's LSP auto-attach would otherwise send a
            -- non-file URI to gopls and trigger "DocumentURI scheme is not 'file'".
            if fname == "" or is_non_file_uri(fname) then
              return
            end

            if not mod_cache then
              identify_go_dir("GOMODCACHE")
            end
            if not std_lib then
              identify_go_dir("GOROOT", "/src")
            end

            on_dir(get_go_root(fname))
          end,
        },
      },
    },
  },
}
