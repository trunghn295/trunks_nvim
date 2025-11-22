-- Utility functions

local M = {}

-- Copy a given string to the system clipboard.  The value is also echoed to
-- the command line to provide feedback.
function M.copy_to_clipboard(value)
	vim.fn.setreg("+", value)
	vim.notify("Copied to clipboard: " .. value)
end

return M
