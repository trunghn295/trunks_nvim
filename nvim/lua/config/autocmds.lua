-- Autocommands
--
-- Defines groups of autocommands to perform actions automatically in response
-- to events such as entering insert mode or saving a buffer.

local api = vim.api

-- Toggle relative line numbers when entering and leaving insert mode.  This
-- provides a "hybrid" numbering style similar to many IDEs.
local numbertoggle = api.nvim_create_augroup("NumberToggle", { clear = true })
api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
  group = numbertoggle,
  callback = function()
    if vim.o.number and vim.fn.mode() ~= "i" then
      vim.o.relativenumber = true
    end
  end,
})
api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
  group = numbertoggle,
  callback = function()
    if vim.o.number then
      vim.o.relativenumber = false
    end
  end,
})

-- Remove trailing whitespace on save except for binary or mail buffers.  The
-- cursor position is restored afterwards.
local trim = api.nvim_create_augroup("TrimWhitespace", { clear = true })
api.nvim_create_autocmd("BufWritePre", {
  group = trim,
  callback = function()
    if not vim.bo.binary and vim.bo.filetype ~= "mail" then
      local view = vim.fn.winsaveview()
      vim.cmd([[%s/\s\+$//e]])
      vim.fn.winrestview(view)
    end
  end,
})

-- Use indent based folding for YAML and Groovy files
local fold = api.nvim_create_augroup("YamlGroovyFold", { clear = true })
api.nvim_create_autocmd("FileType", {
  group = fold,
  pattern = { "yaml", "groovy" },
  callback = function()
    vim.opt_local.foldmethod = "indent"
    vim.opt.foldlevelstart = 999 -- global
    vim.opt_local.foldminlines = 0
  end,
})

-- Enable Treesitter syntax highlighting where available
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  callback = function()
    pcall(vim.cmd, "TSBufEnable highlight")
  end,
})

-- Enable autoread
vim.opt.autoread = true
-- Reload files automatically when changed outside Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  callback = function()
    if vim.fn.mode() ~= "c" then -- skip while typing commands
      vim.cmd("checktime")
    end
  end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "FloatermBorder", { bg = "gray", fg = "cyan" })
  end,
})

vim.o.updatetime = 300

vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})
