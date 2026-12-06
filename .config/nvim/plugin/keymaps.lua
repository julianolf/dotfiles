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

-- Show diagnostic message under the cursor
vim.keymap.set("n", "<leader>e", "<C-w>d", { remap = true })
