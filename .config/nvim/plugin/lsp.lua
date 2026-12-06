-- See `:h lsp`
-- Server configs live in `lsp/<name>.lua` (`:h lsp-config`)

vim.lsp.enable({ "clangd", "gopls", "lua_ls", "ruff", "rust_analyzer", "zls" })

-- Enable LSP features and create keymaps
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("cfg.lsp", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- Enable auto-completion
    -- Note: Use CTRL-Y to select an item
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- Enamble auto-format on save
    -- Intentionally ignoring "textDocument/willSaveWaitUntil"
    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("cfg.lsp", { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end

    -- Set keymap for workspace-wide rename of a symbol
    if client:supports_method("textDocument/rename") then
      vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = ev.buf })
    end

    -- Set keymap to display code actions
    if client:supports_method("textDocument/codeAction") then
      vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = ev.buf })
    end
  end
})
