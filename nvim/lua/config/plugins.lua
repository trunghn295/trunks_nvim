local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins.image_viewer" },
    -- Core plugins
    { "nvim-lua/plenary.nvim", lazy = false },

    -- Telescope
    {
      "nvim-telescope/telescope.nvim",
      -- use latest; or pin: branch = "0.1.x"
      version = false,
      dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-telescope/telescope-ui-select.nvim",
      },
      config = function()
        local telescope = require("telescope")
        local actions = require("telescope.actions")

        telescope.setup({
          defaults = {
            hidden = true,
            vimgrep_arguments = {
              "rg",
              "--color=never",
              "--no-heading",
              "--with-filename",
              "--line-number",
              "--column",
              "--smart-case",
              "--hidden", -- <--- important
              "--glob=!.git/*", -- avoid spamming .git folder (optional)
            },
            mappings = {
              i = {
                ["<esc>"] = actions.close,
                ["<C-j>"] = actions.move_selection_next,
                ["<C-k>"] = actions.move_selection_previous,
              },
              n = {
                ["<C-Down>"] = actions.move_selection_next,
                ["<C-Up>"] = actions.move_selection_previous,
              },
            },
          },
          extensions = {
            ["ui-select"] = require("telescope.themes").get_dropdown({}),
          },
          pickers = {
            find_files = {
              hidden = true, -- show hidden files in file picker
              no_ignore = false, -- still respect .gitignore
              follow = true, -- follow symlinks
            },
          },
        })

        -- don't crash if the extension didn’t install yet
        pcall(telescope.load_extension, "ui-select")
      end,
    },

    -- Neo-Tree
    {
      "nvim-neo-tree/neo-tree.nvim",
      branch = "v3.x",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons", -- optional, for icons
        "MunifTanjim/nui.nvim",
      },
      cmd = "Neotree",
      config = function()
        require("neo-tree").setup({
          close_if_last_window = true,
          popup_border_style = "rounded",
          filesystem = {
            follow_current_file = { enabled = false },
            bind_to_cwd = false,
            use_libuv_file_watcher = false,
            -- optional nice defaults:
            filtered_items = {
              visible = true, -- show hidden files
              hide_dotfiles = false,
              hide_gitignored = true,
              hide_by_name = { "node_modules", ".git" },
            },
          },
          buffers = {
            follow_current_file = { enabled = false },
          },

          git_status = {
            follow_current_file = { enabled = false },
          },
          window = {
            width = 35,
            mappings = {
              ["<space>"] = "none", -- disable space key
              -- make sure *opening* a file is a simple open, no extra reveal/scroll logic
              ["<cr>"] = "open",
              ["l"] = "toggle_node",
              ["h"] = "close_node",
            },
          },
          default_component_configs = {
            container = {
              enable_character_fade = true,
            },
            indent = {
              indent_size = 2,
              padding = 1,
              with_markers = true,
              indent_marker = "│",
              last_indent_marker = "└",
              highlight = "NeoTreeIndentMarker",
              with_expanders = nil, -- auto-enable if nesting files
              expander_collapsed = "",
              expander_expanded = "",
              expander_highlight = "NeoTreeExpander",
            },
            icon = {
              -- devicons are auto-used when nvim-web-devicons is installed
              folder_closed = "📁",
              folder_open = "📂",
              folder_empty = "🗀",
              default = "",
              highlight = "NeoTreeFileIcon",
              use_filtered_colors = true,
            },
            modified = {
              symbol = "[+]",
              highlight = "NeoTreeModified",
            },
            name = {
              trailing_slash = false,
              use_filtered_colors = true,
              use_git_status_colors = true,
              highlight = "NeoTreeFileName",
            },
            git_status = {
              symbols = {
                modified = "✹",
                staged = "✚",
                untracked = "U",
                renamed = "➜",
                conflict = "═",
                deleted = "✖",
                unstaged = "✗",
                ignored = "☒",
                clean = "✔︎",
                unknown = "?",
              },
            },
            -- Optional extra columns (shown only if window is wide enough)
            file_size = { enabled = true, width = 12, required_width = 64 },
            type = { enabled = true, width = 10, required_width = 122 },
            last_modified = { enabled = true, width = 20, required_width = 88 },
            created = { enabled = true, width = 20, required_width = 110 },
            symlink_target = { enabled = false },
          },
        })

        -- Open Neo-tree on start if no file was given
        vim.api.nvim_create_autocmd("VimEnter", {
          callback = function()
            if vim.fn.argc() == 0 and not vim.g.started_by_firenvim then
              require("neo-tree.command").execute({ action = "show" })
            end
          end,
        })
      end,
    },

    {
      "nvim-treesitter/nvim-treesitter",
      build = ":TSUpdate",
      event = { "BufReadPost", "BufNewFile" },
      config = function()
        require("nvim-treesitter.configs").setup({
          -- Automatically install missing parsers when opening a file
          auto_install = true,
          -- Add all languages you actually use (yaml included)
          ensure_installed = {
            "lua",
            "vim",
            "vimdoc",
            "python",
            "bash",
            "json",
            "jsonc",
            "yaml",
            "toml",
            "markdown",
            "markdown_inline",
            "typescript",
          },
          highlight = {
            enable = true,
          },
          indent = { enable = true }, -- optional
        })
      end,
    },

    -- Lualine
    { "nvim-lualine/lualine.nvim", dependencies = { "nvim-tree/nvim-web-devicons" } },

    -- Theme
    {
      "navarasu/onedark.nvim",
      lazy = false,
      priority = 1000,
      config = function()
        -- Enable true color
        vim.opt.termguicolors = true

        -- Load theme safely
        local ok = pcall(vim.cmd, "colorscheme onedark")
        if not ok then
          vim.notify("OneDark theme not found! Using default.", vim.log.levels.WARN)
          vim.cmd("colorscheme habamax")
        end

        -- Lua
        require("onedark").setup({
          -- Main options --
          style = "darker", -- Default theme style. Choose between 'dark', 'darker', 'cool', 'deep', 'warm', 'warmer' and 'light'
          transparent = false, -- Show/hide background
          term_colors = true, -- Change terminal color as per the selected theme style
          ending_tildes = false, -- Show the end-of-buffer tildes. By default they are hidden
          cmp_itemkind_reverse = false, -- reverse item kind highlights in cmp menu

          -- toggle theme style ---
          toggle_style_key = nil, -- keybind to toggle theme style. Leave it nil to disable it, or set it to a string, for example "<leader>ts"
          toggle_style_list = { "dark", "darker", "cool", "deep", "warm", "warmer", "light" }, -- List of styles to toggle between

          -- Change code style ---
          -- Options are italic, bold, underline, none
          -- You can configure multiple style with comma separated, For e.g., keywords = 'italic,bold'
          code_style = {
            comments = "italic",
            keywords = "none",
            functions = "none",
            strings = "none",
            variables = "none",
          },

          -- Lualine options --
          lualine = {
            transparent = false, -- lualine center bar transparency
          },

          -- Custom Highlights --
          colors = {}, -- Override default colors
          highlights = {}, -- Override highlight groups

          -- Plugins Config --
          diagnostics = {
            darker = true, -- darker colors for diagnostic
            undercurl = true, -- use undercurl instead of underline for diagnostics
            background = true, -- use background color for virtual text
          },
        })

        -- Function to make background transparent
        local function set_transparent()
          local groups = {
            "Normal",
            "NormalNC",
            "NormalFloat",
            "SignColumn",
            "LineNr",
            "EndOfBuffer",
          }
          for _, group in ipairs(groups) do
            vim.api.nvim_set_hl(0, group, { bg = "none" })
          end
        end

        -- Apply once on startup
        set_transparent()

        -- Auto re-apply whenever colorscheme changes
        vim.api.nvim_create_autocmd("ColorScheme", {
          pattern = "*",
          callback = set_transparent,
        })
      end,
    },

    -- Git
    { "lewis6991/gitsigns.nvim", event = "BufReadPre", config = true },

    {
      "kdheepak/lazygit.nvim",
      cmd = { "LazyGit", "LazyGitConfig", "LazyGitCurrentFile", "LazyGitFilter", "LazyGitFilterCurrentFile" },
      dependencies = { "nvim-lua/plenary.nvim" },
      keys = {
        { "<leader>lg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
      },
    },

    {
      "f-person/git-blame.nvim",
      event = { "BufReadPre", "BufNewFile" },
      init = function()
        vim.g.gitblame_enabled = 1
        vim.g.gitblame_message_template = " <author> • <date> • <summary>"
        vim.g.gitblame_date_format = "%Y-%m-%d"
        -- optional tweaks:
        -- vim.g.gitblame_delay = 500
        -- vim.g.gitblame_highlight_group = "Comment"
      end,
    },

    -- Copilot integration (GitHub Copilot + CopilotChat)
    {
      "github/copilot.vim",
      lazy = false, -- load on startup (or remove if you prefer manual activation)
    },

    {
      "CopilotC-Nvim/CopilotChat.nvim",
      dependencies = { "nvim-lua/plenary.nvim" },
      event = "VeryLazy", -- loads after UI settles (you can change to CmdlineEnter or InsertEnter)
      config = function()
        require("CopilotChat").setup({
          -- See Configuration section for options
          model = "gpt-5", -- AI model to use (e.g., 'gpt-4', 'gpt-3.5-turbo', etc.)
          window = {
            layout = "vertical", -- Layout of the chat window, can be "float", "horizontal" or "vertical"
            width = 0.4, -- Width of the chat window, can be a number (in columns) or a float (percentage)
            -- height = 0.8, -- Height of the chat window, can be a number (in lines) or a float (percentage)
            border = "rounded", -- 'single', 'double', 'rounded', 'solid'
            title = "🤖 AI Assistant",
            zindex = 100, -- Ensure window stays on top
          },
          headers = {
            user = "👤 Trunks",
            assistant = "🤖 Copilot",
            tool = "🔧 Tool",
          },
          separator = "━━",
          auto_fold = true, -- Automatically folds non-assistant messages
          prompts = {
            improve = {
              prompt = "Please improve the following sentence for clarity and conciseness:\n\n%s",
              description = "Improve the provided text",
            },
            feature = {
              prompt = [[
                Act as a Product Owner. Generate a feature specification based on the following descriptions.
                The feature specification should include a title, a detailed description in about 5 sentences,
                1 benefit hypothesis, and a short list of 4 acceptance criterias.
                Write it in simple languages so that all stakeholder can easily understand.\n\n%s
                ]],
              description = "Generate feature specification",
            },
          },
        })

        --- Keymaps for CopilotChat
        vim.keymap.set("n", "<leader>cpi", function()
          local input = vim.fn.input("Text to improve: ")
          if input == nil or input == "" then
            print("Canceled")
            return
          end
          require("CopilotChat").ask(
            string.format("Please improve the following sentence for clarity and conciseness:\n\n%s", input),
            { selection = false }
          )
        end, { desc = "Improve custom text" })

        vim.keymap.set("n", "<leader>cpf", function()
          local input = vim.fn.input("Raw description to create feature: ")
          if input == nil or input == "" then
            print("Canceled")
            return
          end
          require("CopilotChat").ask(
            string.format(
              [[
                Act as a Product Owner. Generate a feature specification based on the following descriptions.
                The feature specification should include a title, a detailed description in about 5 sentences,
                1 benefit hypothesis, and a short list of 4 acceptance criterias.
                Write it in simple languages so that all stakeholder can easily understand.\n\n%s
                ]],
              input
            ),
            { selection = false }
          )
        end, { desc = "Generate feature specification" })
        ---
      end,
    },

    {
      "vim-airline/vim-airline",
      dependencies = {
        "vim-airline/vim-airline-themes",
      },
      event = "VeryLazy", -- load after UI starts (saves startup time)
      init = function()
        -- Optional airline settings
        vim.g.airline_powerline_fonts = 1
        vim.g.airline_theme = "onedark" -- choose theme here
        -- Enable tabline (buffer tabs across the top)
        vim.g["airline#extensions#tabline#enabled"] = 1

        -- Show only file name, not full path
        vim.g["airline#extensions#tabline#fnamemod"] = ":t"
      end,
    },

    -- Floaterm
    {
      "voldikss/vim-floaterm",
      version = false,
      event = "VeryLazy", -- load after UI starts (saves startup time)
      init = function()
        -- Basic airline settings (you can add more)
        vim.g.airline_powerline_fonts = 1
        vim.g.airline_theme = "onedark" -- or any theme name you prefer
        -- Detect Windows and set default shell to PowerShell
        if vim.loop.os_uname().sysname == "Windows_NT" then
          -- Use PowerShell inside Floaterm
          vim.g.floaterm_shell = "powershell.exe"
        else
          -- Use the user's default shell on Linux/macOS
          vim.g.floaterm_shell = vim.o.shell
        end
      end,
    },

    -- Autopairs
    {
      "windwp/nvim-autopairs",
      event = "InsertEnter",
      config = function()
        require("nvim-autopairs").setup({})
      end,
    },

    -- lua/plugins/mini-map.lua
    {
      "nvim-mini/mini.map",
      version = false, -- use latest (main). For pinned releases, set version = '*'
      event = "VeryLazy", -- loads after UI settles (you can change to CmdlineEnter or InsertEnter)
      config = function()
        local map = require("mini.map")

        map.setup({
          -- Show search, diagnostics, and Git hunks if available
          integrations = {
            map.gen_integration.builtin_search(),
            map.gen_integration.diagnostic(),
            -- Enable one or both of the following if you use them:
            -- require('mini.diff') and its integration
            map.gen_integration.diff(), -- needs mini.diff enabled
            -- Gitsigns integration (plugin optional)
            map.gen_integration.gitsigns(),
          },
          symbols = {
            -- keep defaults; or choose different resolution with:
            encode = map.gen_encode_symbols.dot("3x2"),
            scroll_line = "█",
            scroll_view = "┃",
          },
          window = {
            side = "right",
            width = 25,
            winblend = 25,
            focusable = true,
            show_integration_count = true,
            zindex = 10,
          },
        })

        -- Keymaps similar to MiniMap’s help
        vim.keymap.set("n", "<leader>mm", map.toggle, { desc = "MiniMap toggle" })
        -- vim.keymap.set("n", "<leader>mo", map.open, { desc = "MiniMap open" })
        -- vim.keymap.set("n", "<leader>mc", map.close, { desc = "MiniMap close" })
        -- vim.keymap.set("n", "<leader>mr", map.refresh, { desc = "MiniMap refresh" })
        -- vim.keymap.set("n", "<leader>ms", map.toggle_side, { desc = "MiniMap side" })
        -- vim.keymap.set("n", "<leader>mf", map.toggle_focus, { desc = "MiniMap focus" })

        -- Optional: auto-open on start (Kickstart starts in a real buffer)
        vim.api.nvim_create_autocmd("VimEnter", {
          callback = function()
            -- Skip when no file/buffer (like a dashboard); adjust to your setup
            if vim.bo.buftype == "" then
              map.open()
            end
          end,
        })
      end,
    },

    { -- Useful plugin to show you pending keybinds.
      "folke/which-key.nvim",
      event = "VimEnter", -- Sets the loading event to 'VimEnter'
      opts = {
        -- delay between pressing a key and opening which-key (milliseconds)
        -- this setting is independent of vim.o.timeoutlen
        delay = 300,
        icons = {
          -- set icon mappings to true if you have a Nerd Font
          mappings = vim.g.have_nerd_font,
          -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
          -- default which-key.nvim defined Nerd Font icons, otherwise define a string table
          keys = vim.g.have_nerd_font and {} or {
            Up = "<Up> ",
            Down = "<Down> ",
            Left = "<Left> ",
            Right = "<Right> ",
            C = "<C-…> ",
            M = "<M-…> ",
            D = "<D-…> ",
            S = "<S-…> ",
            CR = "<CR> ",
            Esc = "<Esc> ",
            ScrollWheelDown = "<ScrollWheelDown> ",
            ScrollWheelUp = "<ScrollWheelUp> ",
            NL = "<NL> ",
            BS = "<BS> ",
            Space = "<Space> ",
            Tab = "<Tab> ",
            F1 = "<F1>",
            F2 = "<F2>",
            F3 = "<F3>",
            F4 = "<F4>",
            F5 = "<F5>",
            F6 = "<F6>",
            F7 = "<F7>",
            F8 = "<F8>",
            F9 = "<F9>",
            F10 = "<F10>",
            F11 = "<F11>",
            F12 = "<F12>",
          },
        },

        -- Document existing key chains
        spec = {
          { "<leader>s", group = "[S]earch" },
          { "<leader>t", group = "[T]oggle" },
          { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
        },
      },
    },

    {
      "stevearc/conform.nvim",
      event = { "BufWritePre" },
      cmd = { "ConformInfo", "Format", "FormatDisable", "FormatEnable" },
      keys = {
        {
          "<leader>cf",
          function()
            require("conform").format({ async = true, lsp_fallback = true })
          end,
          desc = "Format file",
        },
      },
      opts = {
        notify_on_error = true,
        format_on_save = {
          lsp_fallback = true,
          timeout_ms = 1500,
        },
        formatters_by_ft = {
          python = { "ruff_format", "black" }, -- ruff first, then black for anything ruff can't fix
          lua = { "stylua" },
          sh = { "shfmt" },
          bash = { "shfmt" },
          robot = { "robotidy" },
          java = { "google-java-format" },
          yaml = { "yamlfmt", "prettier" },
          ["*"] = { "trim_whitespace", "trim_newlines" },
        },
        -- optional per-formatter tweaks
        formatters = {
          shfmt = { prepend_args = { "-i", "2", "-ci" } }, -- 2-space, indent switch cases
          black = { prepend_args = { "--fast" } },
          robotidy = {
            command = "robotidy", -- or absolute path to the binary
            prepend_args = { "--line-length", "120" },
            args = { "$FILENAME" },
            stdin = false,
          },
          stylua = {
            command = "stylua",
            args = {
              "--indent-type",
              "Spaces", -- use spaces
              "--indent-width",
              "2", -- number of spaces per indent
              "-",
              "$FILENAME",
            },
            stdin = false,
          },
          ["google-java-format"] = {
            -- set command if the jar is not in PATH; otherwise conform will find it
            -- command = "google-java-format", -- or absolute path to the binary/jar wrapper
            prepend_args = { "--aosp" },
          },
        },
      },
    },
    {
      "folke/snacks.nvim",
      priority = 1000,
      lazy = false,
      ---@type snacks.Config
      opts = {
        -- your configuration comes here
        -- or leave it empty to use the default settings
        -- refer to the configuration section below
        bigfile = { enabled = true },
        dashboard = { enabled = true },
        explorer = { enabled = false },
        indent = { enabled = true },
        input = { enabled = true },
        picker = { enabled = true },
        notifier = { enabled = true },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true },
        statuscolumn = { enabled = true },
        words = { enabled = true },
        image = { enabled = false },
      },
      config = function(_, opts)
        local Snacks = require("snacks")
        Snacks.setup(opts)

        -- WORKAROUND: make blend safe when fg/bg are nil
        local Util = require("snacks.util")
        local orig_blend = Util.blend

        Util.blend = function(fg, bg, alpha)
          -- if something is missing, just skip blending and fall back
          if not fg or not bg then
            return fg or bg or "#ffffff"
          end
          return orig_blend(fg, bg, alpha)
        end
      end,
    },
    {
      "mfussenegger/nvim-lint",
      event = { "BufWritePost", "InsertLeave" },
      config = function()
        local lint = require("lint")

        lint.linters_by_ft = {
          javascript = { "eslint_d" },
          typescript = { "eslint_d" },
          python = { "flake8", "pylint" },
          bash = { "shellcheck" },
          sh = { "shellcheck" },
        }

        -- TOGGLE DIAGNOSTICS (virtual text, signs, etc.)
        local diagnostics_enabled = false
        vim.keymap.set("n", "<leader>lt", function()
          diagnostics_enabled = not diagnostics_enabled

          if diagnostics_enabled then
            vim.diagnostic.enable()
            lint.try_lint() -- run linter when turning diagnostics ON
            print("Diagnostics: ON")
          else
            vim.diagnostic.disable()
            print("Diagnostics: OFF")
          end
        end, { desc = "Run Linter, Toggle diagnostics" })
      end,
    },
    -- Markdown preview
    {
      "iamcco/markdown-preview.nvim",
      cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
      ft = { "markdown" },

      -- Windows-friendly build command
      -- Plugin will detect Windows and use `powershell` instead
      build = function()
        if vim.loop.os_uname().sysname == "Windows_NT" then
          -- use PowerShell to install dependencies
          vim.fn.system('powershell -Command "cd app; yarn install"')
        else
          -- linux / macOS
          vim.fn.system("cd app && yarn install")
        end
      end,

      init = function()
        vim.g.mkdp_filetypes = { "markdown" }
      end,

      config = function()
        vim.g.mkdp_open_to_the_world = 1
        vim.g.mkdp_auto_start = 0
        vim.g.mkdp_auto_close = 1

        -- Browser setup for Windows
        -- You can use: "firefox", "chrome", "msedge", "msedge.exe", or full path
        if vim.loop.os_uname().sysname == "Windows_NT" then
          vim.g.mkdp_browser = "msedge.exe"
        else
          vim.g.mkdp_browser = "firefox"
        end
      end,
    },

    -- Asciidoctor
    {
      "habamax/vim-asciidoctor",
      ft = { "asciidoc", "adoc", "asciidoctor" },
    },
    -- PlantUML syntax highlighting (fallback if Treesitter fails)
    {
      "aklt/plantuml-syntax",
      ft = { "puml", "plantuml" },
    },

    -- Open browser plugin (required for previewer)
    {
      "tyru/open-browser.vim",
      cmd = { "OpenBrowser", "OpenBrowserSearch" },
    },

    -- PlantUML previewer
    {
      "weirongxu/plantuml-previewer.vim",
      ft = { "puml", "plantuml" },
      dependencies = { "tyru/open-browser.vim" },
    },

    -- Add more plugins below…
    --
    -- Robocop for Robot Framework linting
    require("plugins.robocop").setup(),
  },

  defaults = {
    lazy = true, -- make plugins lazy-loaded by default
    version = false, -- always use latest
  },
  install = { colorscheme = { "onedark", "habamax" } },
  checker = { enabled = true }, -- auto check for plugin updates
})
