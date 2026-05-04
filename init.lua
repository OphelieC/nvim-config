-- Leader key (set before lazy)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Bootstrap Lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- LSP keybindings applied when a language server attaches to a buffer
-- gd = go to definition, K = hover docs, gr = find references
-- Space+rn = rename, Space+ca = code action, [d/]d = prev/next error
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
  end,
})

-- Enable language servers using nvim-lspconfig's built-in configs
-- nvim-lspconfig now acts as a data provider, not a framework
vim.lsp.enable({ "pyright", "ts_ls", "ruby_lsp" })

-- Plugins
require("lazy").setup({

  -- Colour theme: Rose Pine
  -- Variants: "main" (dark), "moon" (softer dark), "dawn" (light)
  {
    "rose-pine/neovim",
    name = "rose-pine",
    priority = 1000,
    config = function()
      require("rose-pine").setup({
        variant = "main",
      })
      vim.cmd("colorscheme rose-pine")
    end,
  },

  -- Telescope: fuzzy finder for files, text search, buffers
  -- Space+ff = find files, Space+fg = search text, Space+fb = buffers, Space+fh = help
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
      vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
    end,
  },

  -- vim-fugitive: Git client inside Neovim
  -- Space+gs = status, Space+gb = blame, Space+gd = diff, Space+gc = commit, Space+gp = push
  {
    "tpope/vim-fugitive",
    config = function()
      vim.keymap.set("n", "<leader>gs", "<cmd>Git<cr>", { desc = "Git status" })
      vim.keymap.set("n", "<leader>gb", "<cmd>Git blame<cr>", { desc = "Git blame" })
      vim.keymap.set("n", "<leader>gd", "<cmd>Git diff<cr>", { desc = "Git diff" })
      vim.keymap.set("n", "<leader>gc", "<cmd>Git commit<cr>", { desc = "Git commit" })
      vim.keymap.set("n", "<leader>gp", "<cmd>Git push<cr>", { desc = "Git push" })
    end,
  },

  -- Undotree: visual edit history tree
  -- Lets you go back to any previous state of a file, even across branches
  -- Space+u = toggle undotree panel
  {
    "mbbill/undotree",
    config = function()
      vim.keymap.set("n", "<leader>u", "<cmd>UndotreeToggle<cr>", { desc = "Toggle undotree" })
    end,
  },

  -- nvim-tree: file explorer sidebar
  -- Space+e = toggle file explorer
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup()
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })
    end,
  },

  -- Mason: language server installer and manager
  -- :Mason to open the UI and install/manage servers
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },

  -- mason-lspconfig: ensures language servers are installed via Mason
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "pyright",    -- Python
          "ts_ls",      -- JavaScript/TypeScript
          "ruby_lsp",   -- Ruby
        },
        automatic_installation = true,
      })
    end,
  },

  -- nvim-lspconfig: provides server configs as data (not framework)
  -- Works with vim.lsp.enable() in Neovim 0.11+
  {
    "neovim/nvim-lspconfig",
  },

  -- nvim-cmp: autocompletion engine
  -- Tab/Shift+Tab to navigate suggestions, Enter to confirm, Ctrl+Space to trigger
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",     -- LSP completions
      "hrsh7th/cmp-buffer",       -- completions from current buffer
      "hrsh7th/cmp-path",         -- file path completions
      "L3MON4D3/LuaSnip",         -- snippet engine
      "saadparwaiz1/cmp_luasnip", -- snippet completions
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- codecompanion: AI coding assistant connected to local Ollama
  -- Default model: qwen2.5-coder:14b (fast, everyday use)
  -- Space+cc = open chat, Space+ci = inline AI on selection
  -- Space+cm = switch to 32b (for complex AFK tasks)
  -- Space+cs = switch back to 14b
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      vim.g.codecompanion_model = "qwen2.5-coder:14b"

      local function setup_companion()
        require("codecompanion").setup({
          adapters = {
            ollama = function()
              return require("codecompanion.adapters").extend("ollama", {
                schema = {
                  model = { default = vim.g.codecompanion_model },
                },
              })
            end,
          },
          strategies = {
            chat = { adapter = "ollama" },
            inline = { adapter = "ollama" },
          },
        })
      end

      setup_companion()

      vim.keymap.set("n", "<leader>cc", "<cmd>CodeCompanionChat<cr>", { desc = "Open AI Chat" })
      vim.keymap.set("v", "<leader>cc", "<cmd>CodeCompanionChat<cr>", { desc = "Send selection to chat" })
      vim.keymap.set("v", "<leader>ci", "<cmd>CodeCompanion<cr>", { desc = "Inline AI on selection" })

      -- Switch to 32b for complex AFK tasks
      vim.keymap.set("n", "<leader>cm", function()
        vim.g.codecompanion_model = "qwen2.5-coder:32b"
        setup_companion()
        print("CodeCompanion: switched to qwen2.5-coder:32b")
      end, { desc = "Switch to 32b model" })

      -- Switch back to 14b
      vim.keymap.set("n", "<leader>cs", function()
        vim.g.codecompanion_model = "qwen2.5-coder:14b"
        setup_companion()
        print("CodeCompanion: switched to qwen2.5-coder:14b")
      end, { desc = "Switch to 14b model" })
    end,
  },

})
