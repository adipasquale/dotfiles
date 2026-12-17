return {
  {
    {
      "nvim-neo-tree/neo-tree.nvim",
      branch = "v3.x",
      dependencies = {
        "nvim-lua/plenary.nvim",
        "MunifTanjim/nui.nvim",
        "nvim-tree/nvim-web-devicons", -- optional, but recommended
      },
      lazy = false, -- neo-tree will lazily load itself
      config = function()
        vim.keymap.set("n", "<leader>fe", ":Neotree filesystem reveal left <CR>", {})
      end,
    },
  },

  {
    "echasnovski/mini.nvim",
    version = "*",
    config = function()
      vim.keymap.set("n", "<leader>fm", function()
        require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
      end, { desc = "Open mini.files (Directory of Current File)" })
      vim.keymap.set("n", "<leader>fM", function()
        require("mini.files").open(vim.uv.cwd(), true)
      end, { desc = "Open mini.files (cwd)" })
    end,
  },

  -- flash.nvim lets you navigate your code with search labels, enhanced character motions, and Treesitter integration.
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = { modes = { search = { enabled = true } } },
    -- stylua: ignore
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- keep the current treesitter context (class / method / block) pinned at the
  -- top of the window when scrolling through long files
  {
    "nvim-treesitter/nvim-treesitter-context",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("treesitter-context").setup({
        max_lines = 3,
        separator = "─",
      })

      -- high-contrast colors for the context window, adapted to the active
      -- colorscheme (nightfox in dark / dayfox in light, via auto-dark-mode)
      local function set_context_hl()
        local dark = vim.o.background == "dark"
        local ctx_bg = dark and "#000000" or "#3c3836"
        local ctx_fg = dark and "#cdd6f4" or "#fbf1c7"
        local accent = dark and "#89b4fa" or "#076678"
        vim.api.nvim_set_hl(0, "TreesitterContext", { bg = ctx_bg, fg = ctx_fg, bold = true })
        vim.api.nvim_set_hl(0, "TreesitterContextLineNumber", { fg = dark and "#7f849c" or "#928374", bg = ctx_bg, bold = true })
        vim.api.nvim_set_hl(0, "TreesitterContextBottom", { fg = accent, bg = ctx_bg })
        vim.api.nvim_set_hl(0, "TreesitterContextSeparator", { fg = accent })
      end
      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_context_hl })
      set_context_hl()

      -- the context is rendered into a dedicated buffer with an empty filetype,
      -- so treesitter highlighting never applies to it: attach a highlighter
      -- using the filetype of the source window
      local function refresh_context_hl()
        local src_ft = ""
        local cur = vim.api.nvim_get_current_win()
        if not vim.w[cur].treesitter_context then
          src_ft = vim.bo[vim.api.nvim_win_get_buf(cur)].filetype
        else
          local prev = vim.fn.win_getid(vim.fn.winnr("#"))
          if vim.api.nvim_win_is_valid(prev) then
            src_ft = vim.bo[vim.api.nvim_win_get_buf(prev)].filetype
          end
        end
        if src_ft == "" then
          return
        end
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if vim.w[win].treesitter_context then
            local buf = vim.api.nvim_win_get_buf(win)
            pcall(vim.treesitter.stop, buf)
            pcall(vim.treesitter.start, buf, src_ft)
          end
        end
      end
      vim.api.nvim_create_autocmd({ "WinNew", "BufEnter", "FileType", "BufWinEnter" }, { callback = refresh_context_hl })
    end,
  },

  -- close all buffers but current one with :BufDelOthers
  {
    "ojroques/nvim-bufdel",
    config = function()
      require("bufdel").setup({
        quit = false,
      })
    end,
  },
}
