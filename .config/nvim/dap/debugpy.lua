-- Debugger: debugpy (https://github.com/microsoft/debugpy)
-- Extension: https://codeberg.org/mfussenegger/nvim-dap-python
return {
  filetypes = { "python" },
  setup = function()
    require("dap-python").setup("debugpy-adapter")
  end,
  attach = function(bufnr)
    -- Debug the test method or class above the cursor
    vim.keymap.set("n", "<leader>dT", require("dap-python").test_method, { buffer = bufnr })
    vim.keymap.set("n", "<leader>dK", require("dap-python").test_class, { buffer = bufnr })
  end,
}
