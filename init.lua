-- Neovim Lua configuration entry point
--
-- This file sets up the leader keys, loads custom options, autocommands,
-- key mappings and plugins, and finally sources a Vim‑script file (`coc.vim`)
-- for CoC integration.  All modules are organised under `lua/config`.

-- Set leader keys early so that they are available to all modules
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.cmd([[hi Normal guibg=NONE ctermbg=NONE]])

-- Load configuration modules
require("config.options")
require("config.autocmds")
require("config.keymaps")
require("config.plugins")

-- Load the CoC Vim configuration if present.  This retains legacy mappings
-- and behaviour from the original vimrc.
-- local coc_path = vim.fn.stdpath('config') .. '/coc.vim'
-- if vim.fn.filereadable(coc_path) == 1 then
--   vim.cmd('source ' .. coc_path)
-- end
