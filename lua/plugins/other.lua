return {
  {
    "Gwen0x4c3/leetcode.nvim",
    build = ":TSUpdate html",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "3rd/image.nvim", -- 内联渲染图片必需
    },
    opts = {
      lang = "go",
      cn = {
        enabled = true,
      },
      image_support = true,
    },
  },
  -- image.nvim 需要单独 setup 才会初始化后端
  {
    "3rd/image.nvim",
    init = function()
      -- magick rock (lua 5.1) installed via luarocks into ~/.luarocks
      local lr = vim.fn.expand("$HOME/.luarocks")
      package.path = package.path
        .. ";"
        .. lr
        .. "/share/lua/5.1/?.lua;"
        .. lr
        .. "/share/lua/5.1/?/init.lua"
      package.cpath = package.cpath .. ";" .. lr .. "/lib/lua/5.1/?.so"
      -- let magick's ffi dlopen find libMagickWand in /opt/homebrew/lib
      vim.env.DYLD_FALLBACK_LIBRARY_PATH = "/opt/homebrew/lib:" .. (vim.env.DYLD_FALLBACK_LIBRARY_PATH or "")
    end,
    opts = {}, -- 后端默认自动探测；不渲染时按终端显式设 backend
  },
}
