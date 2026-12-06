-- See `:h dap.txt`, `:h dap-widgets`
-- Debugger setup runs only when a buffer with an available debugger is opened
--
-- Debugger configs live in `dap/<name>.lua` (like `lsp/<name>.lua`), each returning a table:
--   filetypes  File types the debugger handles
--   setup      Function run once, on the first buffer of one of those file types
--   attach     Optional function(bufnr) run for every buffer of those file types

vim.api.nvim_create_augroup("cfg.dap", { clear = true })

local filetypes = {}

for _, file in ipairs(vim.api.nvim_get_runtime_file("dap/*.lua", true)) do
  local debugger = dofile(file)
  local initialized = false
  vim.list_extend(filetypes, debugger.filetypes)

  vim.api.nvim_create_autocmd("FileType", {
    group = "cfg.dap",
    pattern = debugger.filetypes,
    callback = function(ev)
      if not initialized then
        initialized = true
        debugger.setup()
      end

      if debugger.attach then
        debugger.attach(ev.buf)
      end
    end,
  })
end

-- General DAP config and keymaps, for every buffer with an available debugger
vim.api.nvim_create_autocmd("FileType", {
  group = "cfg.dap",
  pattern = filetypes,
  callback = function(ev)
    local dap = require("dap")
    local widgets = require("dap.ui.widgets")

    -- Debug adapters (`:DapShowLog`)
    -- dap.set_log_level("TRACE")

    -- Signs for breakpoints and current line (`:h dap-signs`)
    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
    vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
    vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })
    vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DiagnosticInfo" })
    vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticOk", linehl = "Visual" })

    -- Session control
    vim.keymap.set("n", "<leader>dc", dap.continue, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dl", dap.run_last, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dt", dap.terminate, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>do", dap.step_over, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>di", dap.step_into, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dO", dap.step_out, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dC", dap.run_to_cursor, { buffer = ev.buf })

    -- Breakpoints
    vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dB", function()
      dap.set_breakpoint(vim.fn.input("Condition: "))
    end, { buffer = ev.buf })

    -- Inspection with nvim-dap's built-in widgets
    vim.keymap.set("n", "<leader>dr", dap.repl.toggle, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>dh", widgets.hover, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>ds", function()
      widgets.sidebar(widgets.scopes).toggle()
    end, { buffer = ev.buf })
    vim.keymap.set("n", "<leader>df", function()
      widgets.centered_float(widgets.frames)
    end, { buffer = ev.buf })
  end,
})
