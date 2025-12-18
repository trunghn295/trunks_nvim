-- lua/plugins/robocop.lua
local M = {}

local function normalize(path)
  if not path or path == "" then
    return ""
  end
  local rp = vim.loop.fs_realpath(path)
  return rp or vim.fs.normalize(path)
end

local function basename(path)
  return (path and path:match("([^/\\]+)$")) or path
end

function M.setup()
  local ns = vim.api.nvim_create_namespace("robocop")

  vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
  })

  local function run_robocop(bufnr, filename)
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end

    if vim.fn.executable("robocop") ~= 1 then
      vim.notify(
        "robocop executable not found. Install it or add to PATH.",
        vim.log.levels.ERROR,
        { title = "robocop" }
      )
      return
    end

    local robocop_bin = vim.fn.exepath("robocop")
    local cmd = {
      robocop_bin,
      "check",
      filename,
    }

    if vim.g.robocop_debug then
      local function esc(s)
        return string.find(s, "%s") and string.format("'%s'", s) or s
      end
      vim.notify(
        "[ROBOCOP] cmd: " .. table.concat(vim.tbl_map(esc, cmd), " "),
        vim.log.levels.DEBUG,
        { title = "robocop" }
      )
    end

    local buf_path = normalize(filename)
    local buf_base = basename(buf_path)

    local function parse_line(line)
      line = line:gsub("%s+$", "")
      if line == "" or line == "|" or line:match("^%s*%|") or line:match("^%d+%s*%|") then
        return nil
      end

      local src, lnum, col, sev, code, msg = line:match("^(.*):(%d+):(%d+):([^:]+):([^:]+):(.*)$")
      if src and lnum and col then
        return {
          src = src,
          lnum = tonumber(lnum),
          col = tonumber(col),
          sev = sev,
          code = code,
          msg = msg,
        }
      end

      local src2, lnum2, col2, code2, msg2 = line:match("^(.*):(%d+):(%d+)%s+([A-Z]+%d+)%s+(.*)$")
      if src2 and lnum2 and col2 then
        return {
          src = src2,
          lnum = tonumber(lnum2),
          col = tonumber(col2),
          sev = nil,
          code = code2,
          msg = msg2,
        }
      end

      return nil
    end

    local function to_severity(sev, _code)
      if sev == "E" or sev == "ERROR" then
        return vim.diagnostic.severity.ERROR
      elseif sev == "I" or sev == "INFO" then
        return vim.diagnostic.severity.INFO
      elseif sev == "W" or sev == "WARNING" then
        return vim.diagnostic.severity.WARN
      end
      return vim.diagnostic.severity.WARN
    end

    local job = vim.fn.jobstart(cmd, {
      stdout_buffered = true,
      stderr_buffered = true,
      on_stdout = function(_, data)
        if vim.g.robocop_debug and data and #data > 0 then
          vim.notify("[ROBOCOP] stdout: " .. vim.inspect(data), vim.log.levels.DEBUG, { title = "robocop" })
        end
        if not data or #data == 0 then
          vim.diagnostic.set(ns, bufnr, {}, {})
          vim.fn.setqflist({}, "r")
          return
        end

        local diags = {}
        local qf = {}
        for _, raw in ipairs(data) do
          if type(raw) == "string" then
            local item = parse_line(raw)
            if item then
              local src_norm = normalize(item.src)
              local src_base = basename(src_norm)
              if src_norm == buf_path or src_base == buf_base then
                local severity = to_severity(item.sev, item.code)
                table.insert(diags, {
                  lnum = (item.lnum or 1) - 1,
                  col = (item.col or 1) - 1,
                  severity = severity,
                  message = vim.trim(item.msg or ""),
                  source = "robocop",
                  code = item.code,
                })
                table.insert(qf, {
                  filename = buf_path,
                  lnum = item.lnum or 1,
                  col = item.col or 1,
                  text = string.format("[%s] %s", item.code or "ROB", vim.trim(item.msg or "")),
                  type = severity == vim.diagnostic.severity.ERROR and "E"
                    or severity == vim.diagnostic.severity.WARN and "W"
                    or severity == vim.diagnostic.severity.INFO and "I"
                    or "W",
                })
              end
            end
          end
        end

        vim.diagnostic.set(ns, bufnr, diags, {})
        vim.fn.setqflist(qf, "r")
        if vim.g.robocop_debug then
          vim.notify(
            string.format("[ROBOCOP] diagnostics: %d, qf: %d", #diags, #qf),
            vim.log.levels.DEBUG,
            { title = "robocop" }
          )
        end
      end,
      on_stderr = function(_, data)
        if vim.g.robocop_debug and data and #data > 0 then
          vim.notify("[ROBOCOP] stderr: " .. vim.inspect(data), vim.log.levels.DEBUG, { title = "robocop" })
        end
        if data and #data > 0 then
          local msg = table.concat(
            vim.tbl_filter(function(s)
              return s and s ~= ""
            end, data),
            "\n"
          )
          if msg ~= "" and not msg:match("^%s*$") then
            vim.notify(msg, vim.log.levels.ERROR, { title = "robocop" })
          end
        end
      end,
      on_exit = function(_, code)
        if vim.g.robocop_debug then
          vim.notify(string.format("[ROBOCOP] exit code: %d", code), vim.log.levels.DEBUG, { title = "robocop" })
        end
      end,
    })

    if job == 0 or job == -1 then
      vim.notify("Failed to start robocop job", vim.log.levels.ERROR, { title = "robocop" })
    end
  end

  -- Use <leader>lr to run robocop on the current buffer (Robot files)
  vim.keymap.set("n", "<leader>lr", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local filename = vim.api.nvim_buf_get_name(bufnr)
    if filename == "" then
      return
    end
    if not (filename:match("%.robot$") or filename:match("%.resource$")) then
      vim.notify("Not a Robot Framework file (*.robot)", vim.log.levels.WARN, { title = "robocop" })
      return
    end
    run_robocop(bufnr, filename)
  end, { desc = "Run Robocop linter" })
end

M.setup()

return M
