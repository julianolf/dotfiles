-- Debugger: CodeLLDB (https://github.com/vadimcn/codelldb)
-- Extension: https://github.com/julianolf/nvim-dap-lldb
return {
  filetypes = { "c", "cpp", "rust" },
  setup = function()
    local codelldb = vim.fs.joinpath(vim.env.HOME, ".local/share/codelldb/adapter/codelldb")
    require("dap-lldb").setup({ codelldb_path = codelldb })
  end,
  attach = function(bufnr)
    -- Rust: debug the test function above the cursor
    if vim.bo[bufnr].filetype == "rust" then
      vim.keymap.set("n", "<leader>dT", require("dap-lldb").debug_test, { buffer = bufnr })
    end
  end,
}
