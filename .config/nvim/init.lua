-- GLOBAL VARIABLES
--
-- Set <space> as the leader key
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Suppress Netrw banner
vim.g.netrw_banner = 0

-- OPTIONS
--
-- For more options `:h option-list`
-- To see documentation for an option `:h 'optionname'`

vim.o.number = true -- Show line numbers
vim.o.relativenumber = true -- Use relative line numbers
vim.o.cursorline = true -- Highlight the line where the cursor is on
vim.o.signcolumn = "yes" -- Always draw the signcolumn
vim.o.scrolloff = 10 -- Keep this many screen lines above/below the cursor
vim.o.list = true -- Show <tab> and trailing spaces
vim.opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" } -- Define symbols for <tab> and trailing spaces
vim.o.breakindent = true -- Preserve horizontal blocks of text by indenting wrapped lines
vim.o.swapfile = false -- Disable swap files
vim.o.inccommand = "split" -- Show the effects of substitution commands in a preview window as you type

-- Configure completion options
-- 'menuone' - Use a popup menu to show the 1+ possible completions
-- 'noinsert' - Do not insert any text for a match until the user selects an option
-- 'popup' - Show extra information about the currently selected completion
vim.opt.completeopt = { "menuone", "noinsert", "popup" }

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- KEYMAPS
--
-- See `:h vim.keymap.set()`, `:h mapping`, `:h keycodes`

-- Use <Esc> to clear search highlighting
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Use <Esc><Esc> to exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>")

-- Map <C-j>, <C-k>, <C-h>, <C-l> to navigate between windows in normal mode
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")

-- Explore directory of current file
vim.keymap.set("n", "<leader>fd", vim.cmd.Ex)

-- Show diagnostic message
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)

-- AUTOCOMMANDS (EVENT HANDLERS)
--
-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Sync clipboard between OS and Neovim
-- Schedule the setting after `UIEnter` because it can increase startup-time
vim.api.nvim_create_autocmd("UIEnter", {
  callback = function()
    vim.o.clipboard = "unnamedplus"
  end,
})

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})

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

-- DAP (DEBUG ADAPTER PROTOCOL)
--
-- Debugger setup runs only when a buffer with an available debugger is opened
-- See `:h dap.txt`, `:h dap-widgets`
vim.api.nvim_create_augroup("cfg.dap", { clear = true })

-- General DAP config and keymaps, for every buffer with an available debugger
vim.api.nvim_create_autocmd("FileType", {
  group = "cfg.dap",
  pattern = { "c", "cpp", "rust" },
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

    -- Rust: debug the test function above the cursor
    if ev.match == "rust" then
      vim.keymap.set("n", "<leader>dT", require("dap-lldb").debug_test, { buffer = ev.buf })
    end
  end,
})

-- Debugger: CodeLLDB (https://github.com/vadimcn/codelldb)
-- Languages: C, C++, Rust
vim.api.nvim_create_autocmd("FileType", {
  group = "cfg.dap",
  pattern = { "c", "cpp", "rust" },
  once = true,
  callback = function()
    local debugger = vim.fs.joinpath(vim.env.HOME, ".local/share/codelldb/adapter/codelldb")
    require("dap-lldb").setup({ codelldb_path = debugger })
  end,
})

-- LSP (LANGUAGE SERVER PROTOCOL)
--
-- See `:h lsp`

-- Language: Lua
-- Docs: https://luals.github.io/
vim.lsp.config["lua_ls"] = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = {
    {
      ".luarc.json",
      ".luarc.jsonc",
    },
    ".git",
  },
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
      }
    }
  }
}
vim.lsp.enable("lua_ls")

-- Language: Python
-- Docs: https://docs.astral.sh/ruff/
vim.lsp.config["ruff"] = {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = {
    {
      "pyproject.toml",
      "poetry.lock",
      "uv.lock",
    },
    ".git",
  },
}
vim.lsp.enable("ruff")

-- Language: Go
-- Docs: https://go.dev/gopls/
vim.lsp.config["gopls"] = {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork" },
  root_markers = {
    {
      "go.work",
      "go.mod",
    },
    ".git",
  },
}
vim.lsp.enable("gopls")

-- Language: Rust
-- Docs: https://rust-analyzer.github.io/
vim.lsp.config["rust_analyzer"] = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", ".git" },
}
vim.lsp.enable("rust_analyzer")

-- Language: Zig
-- Docs: https://zigtools.org/zls/
vim.lsp.config["zls"] = {
  cmd = { "zls" },
  filetypes = { "zig", "zir" },
  root_markers = {
    {
      "build.zig",
      "build.zig.zon",
    },
    ".git",
  },
}
vim.lsp.enable("zls")

-- Languages: C, C++
-- Docs: https://clangd.llvm.org/
vim.lsp.config["clangd"] = {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders=1",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp" },
  root_markers = {
    {
      "Makefile",
      "CMakeLists.txt",
      "compile_commands.json",
      "compile_flags.txt",
      ".clangd",
    },
    ".git",
  },
}
vim.lsp.enable("clangd")

-- PLUGINS
--
-- See `:h :packadd`, `:h vim.pack`
vim.pack.add({
  { src = "https://codeberg.org/mfussenegger/nvim-dap", version = "master" },
})

-- nvim-dap-lldb: development mode, load straight from the local clone
vim.opt.runtimepath:prepend(vim.fs.joinpath(vim.env.HOME, "codeberg/nvim-dap-lldb"))
