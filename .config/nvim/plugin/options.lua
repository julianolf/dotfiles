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
