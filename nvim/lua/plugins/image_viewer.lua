-- lua/plugins/image_viewer.lua
-- Auto-open image files in Windows viewer (works on Windows native + WSL)
-- Fix: don't let Nvim exit by deleting the last visible buffer/window.

local function is_image(path)
  if not path or path == "" then
    return false
  end
  local lower = path:lower()
  return lower:match("%.png$")
    or lower:match("%.jpe?g$")
    or lower:match("%.gif$")
    or lower:match("%.webp$")
    or lower:match("%.bmp$")
end

local function is_wsl()
  local uname = vim.loop.os_uname().release
  return uname and uname:lower():match("microsoft") ~= nil
end

local function open_in_windows_viewer(path)
  if not path or path == "" then
    return
  end

  if is_wsl() then
    -- wslview opens with Windows default associated app
    vim.fn.jobstart({ "wslview", path }, { detach = true })
  else
    vim.fn.jobstart({ "explorer.exe", path }, { detach = true })
  end
end

local function ensure_not_last_window_then_wipe(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- If the image buffer is currently displayed, switch away first.
  local cur = vim.api.nvim_get_current_buf()
  if cur == buf then
    -- If this is the last window, we need to create something to stay open.
    if #vim.api.nvim_list_wins() <= 1 then
      vim.cmd("enew") -- creates a new empty buffer in the current window
    else
      -- Try to go to previous buffer in the same window; fallback to :enew
      pcall(vim.cmd, "bprevious")
      if vim.api.nvim_get_current_buf() == buf then
        vim.cmd("enew")
      end
    end
  end

  -- Now it's safe to wipe the image buffer without closing Neovim.
  pcall(vim.api.nvim_buf_delete, buf, { force = true })
end

return {
  {
    "nvim-lua/plenary.nvim",
    config = function()
      vim.api.nvim_create_autocmd("BufReadPost", {
        pattern = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.bmp" },
        callback = function(args)
          local file = vim.api.nvim_buf_get_name(args.buf)
          if not is_image(file) then
            return
          end

          -- Avoid double-trigger in weird cases (some plugins re-read buffers)
          if vim.b[args.buf].__image_viewer_opened then
            return
          end
          vim.b[args.buf].__image_viewer_opened = true

          open_in_windows_viewer(file)

          -- Close the buffer safely (won't kill Nvim if it's the last buffer)
          vim.schedule(function()
            ensure_not_last_window_then_wipe(args.buf)
          end)
        end,
      })
    end,
  },
}
