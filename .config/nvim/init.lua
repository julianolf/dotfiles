-- GLOBAL VARIABLES
-- See `:h lua-vim-variables`

-- Set <space> as the leader key
-- NOTE: Must happen before plugins and `plugin/` files are loaded
-- otherwise wrong leader will be used
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Suppress Netrw banner
vim.g.netrw_banner = 0

-- PLUGINS
--
-- See `:h :packadd`, `:h vim.pack`
vim.pack.add({
  { src = "https://codeberg.org/mfussenegger/nvim-dap", version = "master" },
  { src = "https://codeberg.org/mfussenegger/nvim-dap-python" },
  { src = "https://github.com/leoluz/nvim-dap-go" },
})

-- Development mode: load straight from the local clone
vim.opt.runtimepath:prepend(vim.fs.joinpath(vim.env.HOME, "codeberg/nvim-dap-lldb"))
