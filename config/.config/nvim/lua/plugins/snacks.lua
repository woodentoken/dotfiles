return {
  {
    "folke/snacks.nvim",
    opts = {
      ---
      notifier = {
        style = "minimal",
        top_down = false,
      },
      ---
      dashboard = {
        preset = {
          pick = function(cmd, opts)
            return LazyVim.pick(cmd, opts)()
          end,
          header = [[

          ]],
          -- stylua: ignore
          ---@type snacks.dashboard.Item[]
          keys = {
            { icon = " ", key = "oo", desc = "oldfiles",    action = ":Fzf oldfiles" },
            { icon = " ", key = "s",  desc = "session",     section = "session" },
            { icon = " ", key = "c",  desc = "config",      action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = " ", key = "l",  desc = "lazy",        action = ":Lazy" },
            { icon = " ", key = "x",  desc = "lazy extras", action = ":LazyExtras" },
          },
        },
      },
      ---
      picker = {
        ui_select = true,
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } },
              ["<c-cr>"] = { "close", mode = { "n", "i" } },
              ["<c-j>"] = { "history_back", mode = { "n", "i" } },
              ["<c-k>"] = { "history_forward", mode = { "n", "i" } },
              ["<c-/>"] = { "toggle_focus", mode = { "n", "i" } },
              ["<c-i>"] = { "toggle_focus", mode = { "n", "i" } },
              -- stylua: ignore start
              ["<c-u>"] = { function() vim.cmd("normal! dd") end, mode = { "n", "i" }, },
              ["<c-a>"] = { function() vim.cmd([[normal! ^i]]) end, mode = { "n", "i" }, },
              ["<c-e>"] = {
                function()
                  vim.cmd([[normal! A]])
                  vim.api.nvim_input("<right>")
                end,
                mode = { "n", "i" },
              },
              -- stylua: ignore end
              ["<c-s-a>"] = "select_all",
              ["<c-s-u>"] = { "list_scroll_up", mode = { "i", "n" } },
              -- Tab selects without moving to the next item
              ["<Tab>"] = { function(picker) picker.list:select() end, mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["o"] = "confirm",
              ["v"] = "edit_vsplit",
              ["s"] = "edit_split",
              ["<Esc>"] = { "close", mode = { "n", "i" } },
              ["<c-cr>"] = { "close", mode = { "n", "i" } },
              ["<c-o>"] = { "confirm", mode = { "n", "i" } },
              ["<c-^>"] = { "confirm", mode = { "n", "i" } },
              ["<c-i>"] = { "toggle_focus", mode = { "n", "i" } },
              ["<c-/>"] = { "toggle_focus", mode = { "n", "i" } },
              ["<leader><leader>"] = "close",
              -- Tab selects without moving to the next item
              ["<Tab>"] = { function(picker) picker.list:select() end, mode = { "n", "x" } },
            },
          },
        },
        sources = {
          explorer = {
            git_untracked = true,
            git_status = true,
            auto_close = false,
            -- sources = { "buffers", "files" },
            win = {
              list = {
                keys = {
                  ["o"] = "confirm",
                  ["v"] = "edit_vsplit",
                  ["<leader>v"] = "edit_vsplit",
                  ["s"] = "edit_split",
                  ["<leader>s"] = "edit_split",
                  ["<Esc>"] = { "close", mode = { "n", "i" } },
                  ["<c-cr>"] = { "close", mode = { "n", "i" } },
                  ["<c-o>"] = { "confirm", mode = { "n", "i" } },
                  ["<c-^>"] = { "confirm", mode = { "n", "i" } },
                  ["<c-i>"] = { "toggle_focus", mode = { "n", "i" } },
                  ["<c-/>"] = { "toggle_focus", mode = { "n", "i" } },
                  ["<leader><leader>"] = "close",
                },
              },
            },
          },
        },
      },
    },
    keys = {
      {
        "<leader>e",
        function()
          local explorer = Snacks.picker.get({ source = "explorer" })[1]

          -- Pressed inside the explorer: close it
          if explorer and explorer:is_focused() then
            explorer:close()
            return
          end

          -- Resolve symlinks (/home -> /var/home on Kinoite, stow links)
          local function real(p)
            return p and (vim.uv.fs_realpath(p) or p) or nil
          end

          -- Target: current file, current directory buffer, or cwd
          local name = vim.api.nvim_buf_get_name(0)
          local stat = name ~= "" and vim.uv.fs_stat(name) or nil
          local target = stat and real(name) or real(vim.uv.cwd())
          local start = (not stat or stat.type == "directory") and target or vim.fs.dirname(target)

          -- Root: LSP root containing the target -> git root -> target's folder
          local root
          for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
            local r = real(client.config.root_dir)
            if r and (target == r or vim.startswith(target, r .. "/")) then
              root = r
              break
            end
          end
          root = root or real(vim.fs.root(start, ".git")) or start

          -- Collapse everything, then open only the path down to the target
          local Tree = require("snacks.explorer.tree")
          local function reveal(picker)
            Tree:close_all(root)
            Tree:open(target)
            require("snacks.explorer.actions").update(picker, { target = target, refresh = true })
          end

          if explorer then
            if explorer:cwd() ~= root then
              explorer:set_cwd(root)
            end
            reveal(explorer)
            explorer:focus()
          else
            Snacks.explorer.open({ cwd = root, on_show = reveal })
          end
        end,
        desc = "Explorer (LSP root, reveal current file)",
      },
    },
  },
}
