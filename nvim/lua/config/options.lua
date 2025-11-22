-- Editor options
--
-- Sets general Neovim behaviour such as line numbering, indentation, spelling,
-- mouse support and colours.  See `:h options` for more details.

local opt = vim.opt

-- Show line numbers and relative numbers
opt.number = true
opt.relativenumber = true

-- Display whitespace characters
opt.list = true
opt.listchars = { tab = "▸ ", trail = "·", extends = "→", precedes = "←" }

-- Use spaces for tabs and configure indentation width
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

-- Enable the mouse
opt.mouse = "a"

-- Highlight the 120th column
opt.colorcolumn = "120"

-- Highlight the current line
opt.cursorline = true

-- Use system clipboard
opt.clipboard:append("unnamedplus")

-- Enable spell checking by default (consider disabling for performance)
opt.spell = false
opt.spelllang = { "en_us" }

-- Set a GUI font (only used in GUI clients)
vim.o.guifont = "Consolas:h14"

-- Enable true colour support if available
opt.termguicolors = true

opt.encoding = "utf-8"
opt.fileencoding = "utf-8"

opt.splitright = true
opt.splitbelow = true

-- Performance optimizations
opt.lazyredraw = true
opt.timeoutlen = 500
opt.updatetime = 200
opt.undofile = true
opt.backup = false
opt.swapfile = false
