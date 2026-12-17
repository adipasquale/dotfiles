return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    config = function()
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gitsigns = require("gitsigns")

          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end

          -- Navigation
          map("n", "]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gitsigns.nav_hunk("next")
            end
          end)

          map("n", "[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gitsigns.nav_hunk("prev")
            end
          end)

          -- Actions
          map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "git add hunk" })
          map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "git reset hunk" })
          map("v", "<leader>hs", function()
            gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end)
          map("v", "<leader>hr", function()
            gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end)
          map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "git add file" })
          map("n", "<leader>hu", gitsigns.undo_stage_hunk)
          map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "git reset file" })
          map("n", "<leader>hp", gitsigns.preview_hunk)
          map("n", "<leader>hb", function()
            gitsigns.blame_line({ full = true })
          end)
          map("n", "<leader>tb", gitsigns.toggle_current_line_blame)
          map("n", "<leader>hd", gitsigns.diffthis)
          map("n", "<leader>hD", function()
            gitsigns.diffthis("~")
          end)
          map("n", "<leader>td", gitsigns.toggle_deleted)

          -- Text object
          map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>")
        end,
      })
    end,
  },

  -- git plugin (:G blame)
  {
    "tpope/vim-fugitive",
  },

  -- GitHub extension for fugitive to make GBrowse work
  {
    "tpope/vim-rhubarb",
  },

  -- GitHub: browse/edit issues & PRs (descriptions incluses) from Neovim.
  -- Ouvre une PR avec :Octo pr edit <num>, édite le markdown, puis :w pour sauver.
  {
    "pwntester/octo.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    cmd = "Octo",
    keys = {
      { "<leader>gp", "<cmd>Octo pr list<cr>", desc = "GitHub: list PRs" },
      { "<leader>gP", "<cmd>Octo pr create<cr>", desc = "GitHub: create PR" },
      { "<leader>gi", "<cmd>Octo issue list<cr>", desc = "GitHub: list issues" },
    },
    config = function()
      require("octo").setup({
        picker = "telescope",
        default_remote = { "upstream", "origin" },
      })
      -- Treat octo buffers (PR/issue descriptions) as markdown so markdown tooling
      -- works on them: md-render.nvim preview (<leader>mt), markdown ftplugin, treesitter.
      -- Safe: octo.nvim hooks its autocmds on the buffer name (octo://*), not the
      -- filetype, so :w still saves the description back to GitHub.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "octo",
        callback = function(args)
          vim.bo[args.buf].filetype = "markdown"
        end,
      })
    end,
  },

  -- basic wrapper for fzf
  { "junegunn/fzf" },

  -- interactive search git branches and tags
  {
    "stsewd/fzf-checkout.vim",
    config = function()
      vim.g.fzf_checkout_git_options = "--sort=-committerdate"
    end,
  },

  -- lazygit. open with <leader>gg
  {
    "kdheepak/lazygit.nvim",
    config = function()
      -- Pick a dark or light lazygit theme (delta pager + selection colors) matching nvim,
      -- layered on top of the user's own lazygit config if there is one.
      local user_config = vim.fn.trim(vim.fn.system("lazygit -cd")) .. "/config.yml"
      vim.keymap.set("n", "<leader>gg", function()
        local config_files = {}
        if vim.fn.filereadable(user_config) == 1 then
          table.insert(config_files, user_config)
        end
        table.insert(config_files, vim.fn.stdpath("config") .. "/lazygit/" .. vim.o.background .. ".yml")
        vim.g.lazygit_use_custom_config_file_path = 1
        vim.g.lazygit_config_file_path = config_files
        vim.cmd("LazyGit")
      end)

      local prev_tab_count = 0

      -- Record tab count when lazygit opens so we can detect if 'e' opened a new tab
      vim.api.nvim_create_autocmd("BufWinEnter", {
        callback = function(args)
          if vim.fn.getbufvar(args.buf, "&filetype") == "lazygit" then
            prev_tab_count = vim.fn.tabpagenr("$")
          end
        end,
      })

      -- The plugin calls this at the very end of on_exit, after restoring prev_win.
      -- We defer one tick so any pending RPCs (like --remote-tab) are processed first.
      vim.g.lazygit_on_exit_callback = function()
        local before = prev_tab_count
        vim.schedule(function()
          if vim.fn.tabpagenr("$") > before then
            vim.cmd("tablast")
          end
        end)
      end
    end,
  },

  -- to open the current file on GitHub
  {
    "almo7aya/openingh.nvim",
    config = function()
      vim.keymap.set("n", "<Leader>gf", ":OpenInGHFile <CR>", { silent = true, noremap = true })
      vim.keymap.set("v", "<Leader>gf", ":OpenInGHFileLines <CR>", { silent = true, noremap = true })
    end,
  },
}
