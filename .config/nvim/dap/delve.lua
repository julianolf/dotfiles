-- Debugger: Delve (https://github.com/go-delve/delve)
-- Extension: https://github.com/leoluz/nvim-dap-go
return {
  filetypes = { "go" },
  setup = function()
    require("dap-go").setup()
  end,
  attach = function(bufnr)
    -- Debug the test function above the cursor
    vim.keymap.set("n", "<leader>dT", require("dap-go").debug_test, { buffer = bufnr })
  end,
}
