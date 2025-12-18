-- Key mappings
--
-- Defines all custom key bindings.  The leader key is configured in
-- `init.lua` before this module is loaded.  Mappings are non‑recursive and
-- silent by default.

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Disable Ctrl+Z (which would normally suspend the process)
map("n", "<C-z>", "<nop>", opts)

-- Copy selection and current line to system clipboard
map("v", "<C-c>", '"+y', opts)
map("n", "<C-c>", '"+yy', opts)

-- Buffer navigation with arrows
map("n", "<Left>", ":bprevious<CR>", opts)
map("n", "<Right>", ":bnext<CR>", opts)
map("n", "<Up>", ":bfirst<CR>", opts)
map("n", "<Down>", ":blast<CR>", opts)

-- Window navigation using Ctrl+{h,j,k,l}
map("n", "<C-K>", "<C-W>k", opts)
map("n", "<C-J>", "<C-W>j", opts)
map("n", "<C-H>", "<C-W>h", opts)
map("n", "<C-L>", "<C-W>l", opts)

-- Resize splits with Shift+Arrows
map("n", "<S-Right>", ":vertical resize +1<CR>", opts)
map("n", "<S-Left>", ":vertical resize -1<CR>", opts)
map("n", "<S-Up>", ":resize +1<CR>", opts)
map("n", "<S-Down>", ":resize -1<CR>", opts)

-- File explorer (nvim-tree) mappings
map("n", "<Tab>", ":Neotree toggle filesystem reveal=true<CR>", opts)
map("n", "<leader>tf", ":Neotree reveal<CR>", opts)
map("n", "<leader>tn", ":Neotree toggle<CR>", opts)
-- map('n', '<leader>tr', ':Neotree refresh<CR>', opts)

-- Telescope fuzzy finder mappings
map(
  "n",
  "<leader>ff",
  ":lua require('telescope.builtin').find_files({ hidden = true, find_command = { 'rg', '--files', '--hidden', '--glob', '!.git/*' } })<CR>",
  opts,
  { desc = "Find files" }
)
map(
  "n",
  "<leader>ft",
  ":lua require('telescope.builtin').live_grep({ additional_args = function() return { '--glob', '!.git/*' } end })<CR>",
  opts,
  { desc = "Find text" }
)
map("n", "<leader>fx", function()
  local ext = vim.fn.input("Extension (e.g. java, txt, py): ")
  require("telescope.builtin").live_grep({
    additional_args = function()
      return { "--glob=*." .. ext }
    end,
  })
end, { desc = "Search only in chosen extension" })

-- Floatterm floating terminal
vim.g.floaterm_wintype = "float"
vim.g.floaterm_position = "center" -- optional, looks nicer
vim.g.floaterm_height = 0.8 -- your desired height
vim.g.floaterm_width = 0.85 -- your desired width
vim.g.floaterm_title = "Trunks_terminal" -- title shown at top of window
-- break the link
vim.cmd("hi! clear FloatBorder")

-- Highlight colors for Floaterm
-- vim.api.nvim_set_hl(0, "NormalFloat", { bg = "lightgray" })          -- window background
vim.api.nvim_set_hl(0, "FloatermBorder", { bg = "gray", fg = "cyan" })
-- vim.api.nvim_set_hl(0, "FloatBorder", { fg = "cyan", bg = "lightgray" }) -- border color
-- vim.api.nvim_set_hl(0, "FloatermNC", { fg = "gray" })

-- Create a new Floaterm
map("n", "<leader>fn", ":FloatermNew<CR>", opts)

-- Toggle Floaterm
map("n", "<S-Tab>", ":FloatermToggle<CR>", opts)
map("t", "<S-Tab>", "<C-\\><C-n>:FloatermToggle<CR>", opts)

-- Switch between floaterm windows in terminal mode (Alt + arrows)
map("t", "<A-Left>", "<C-\\><C-n>:FloatermPrev<CR>", opts)
map("t", "<A-Right>", "<C-\\><C-n>:FloatermNext<CR>", opts)
map("t", "<A-Up>", "<C-\\><C-n>:FloatermFirst<CR>", opts)
map("t", "<A-Down>", "<C-\\><C-n>:FloatermLast<CR>", opts)

-- Copy file name and path helpers – implemented in utils.lua
map("n", "<leader>cfn", [[:lua require('config.utils').copy_to_clipboard(vim.fn.expand('%:t'))<CR>]], opts)
map("n", "<leader>cfp", [[:lua require('config.utils').copy_to_clipboard(vim.fn.expand('%:p'))<CR>]], opts)
map("n", "<leader>cdp", [[:lua require('config.utils').copy_to_clipboard(vim.fn.expand('%:p:h'))<CR>]], opts)
map(
  "n",
  "<leader>cdn",
  [[:lua require('config.utils').copy_to_clipboard(vim.fn.fnamemodify(vim.fn.expand('%:p:h'), ':t'))<CR>]],
  opts
)

-- Change working directory to the current file’s directory
map("n", "<leader>cd", ":cd %:p:h<CR>:pwd<CR>", opts)

-- Copilot Chat mappings
map("n", "<leader>cpn", ":CopilotChat<CR>", { desc = "Open CopilotChat" })
map("n", "<leader>cpt", ":CopilotChatToggle<CR>", { desc = "Toggle CopilotChat window" })
map("n", "<leader>cpr", ":CopilotChatReset<CR>", { desc = "Reset CopilotChat" })
map("n", "<leader>cpm", ":CopilotChatModels<CR>", { desc = "Reset CopilotChat" })
-- Accept Copilot suggestion with leader+Tab in insert mode
vim.g.copilot_no_tab_map = true
map(
  "i",
  "<leader><Tab>",
  'copilot#Accept("<Tab>")',
  { expr = true, silent = true, script = true, replace_keycodes = false }
)
map("n", "<RightMouse>", "<Nop>", { silent = true })

-- Airline tabline configuration (Lua)
vim.g["airline#extensions#tabline#enabled"] = 1
-- vim.g["airline#extensions#tabline#left_sep"] = " "
-- vim.g["airline#extensions#tabline#left_alt_sep"] = "|"
vim.g["airline#extensions#tabline#fnamemod"] = ":t"

-- map("n", "<leader>oi", function()
--   local file = vim.fn.expand("%:p")
--   vim.fn.jobstart({ "wslview", file }, { detach = true })
-- end, { desc = "Open image in Windows viewer" })

-- Diagnostic key mappings
map("n", "<leader>e", function()
  vim.diagnostic.setloclist()
end, { desc = "Show diagnostics list" })
map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Markdown Preview key mapping
map("n", "<leader>mt", "<cmd>MarkdownPreviewToggle<CR>", { desc = "Markdown Preview Toggle" })
map("n", "<leader>mr", "<cmd>MarkdownPreview<CR>", { desc = "Markdown Preview" })

-- PlantUML key mappings
vim.api.nvim_set_keymap("n", "<leader>pu", ":PlantumlOpen<CR>", { noremap = true, silent = true })
