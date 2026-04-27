-- Lazy.nvim plugin specifications
-- Converted from Packer format with lazy-loading optimizations

return {
  -- Core utilities (loaded on startup - lightweight)
  'tpope/vim-commentary',
  'tpope/vim-surround',
  'tpope/vim-repeat',
  'tpope/vim-unimpaired',
  'tpope/vim-sleuth',

  -- Git plugins (lazy-load on Git commands)
  {
    'tpope/vim-fugitive',
    cmd = { 'Git', 'Gstatus', 'Gblame', 'Gpush', 'Gpull' },
    keys = {
      { '<leader>g', ':Git<cr>', desc = 'Open Git' },
    },
  },
  {
    'tpope/vim-rhubarb',
    dependencies = { 'tpope/vim-fugitive' },
  },
  {
    'shumphrey/fugitive-gitlab.vim',
    dependencies = { 'tpope/vim-fugitive' },
  },

  -- Telescope - fuzzy finder (lazy-load on keys)
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { '<C-n>', '<cmd>lua require("telescope.builtin").find_files({previewer = false})<cr>', desc = 'Find files' },
      { '<C-p>', '<cmd>lua require("telescope.builtin").oldfiles()<cr>', desc = 'Recent files' },
      { '<C-b>', '<cmd>lua require("telescope.builtin").buffers()<cr>', desc = 'Buffers' },
      { '<leader>sb', '<cmd>lua require("telescope.builtin").current_buffer_fuzzy_find()<cr>', desc = 'Search buffer' },
      { '<leader>sh', '<cmd>lua require("telescope.builtin").help_tags()<cr>', desc = 'Search help' },
      { '<leader>st', '<cmd>lua require("telescope.builtin").tags()<cr>', desc = 'Search tags' },
      { '<leader>sd', '<cmd>lua require("telescope.builtin").grep_string()<cr>', desc = 'Grep string' },
      {
        '<leader>sp',
        '<cmd>lua require("telescope.builtin").live_grep({ default_text = vim.fn.expand("<cword>") })<cr>',
        desc = 'Live grep',
      },
      {
        '<leader>so',
        '<cmd>lua require("telescope.builtin").tags{ only_current_buffer = true }<cr>',
        desc = 'Buffer tags',
      },
    },
    config = function()
      require('telescope').setup {
        defaults = {
          mappings = {
            i = {
              ['<C-u>'] = false,
              ['<C-d>'] = false,
              ['<C-j>'] = 'move_selection_next',
              ['<C-k>'] = 'move_selection_previous',
              ['<C-h>'] = 'which_key',
            },
          },
        },
      }
    end,
  },

  -- Ripgrep integration (lazy-load on command)
  {
    'jremmen/vim-ripgrep',
    cmd = 'Rg',
  },

  -- Icons (needed by many plugins, load at startup)
  {
    'nvim-tree/nvim-web-devicons',
    lazy = false,
  },

  -- Buffer bar
  {
    'romgrk/barbar.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    lazy = false,
  },

  -- Status line
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    lazy = false,
    config = function()
      require('lualine').setup({
        options = {
          theme = 'catppuccin',
        },
      })
    end,
  },

  -- Git signs
  {
    'lewis6991/gitsigns.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    lazy = false,
    config = function()
      require('gitsigns').setup {
        signs = {
          add = { text = '┃' },
          change = { text = '┃' },
          delete = { text = '_' },
          topdelete = { text = '‾' },
          changedelete = { text = '~' },
          untracked = { text = '┆' },
        },
      }
    end,
  },

  -- Treesitter - syntax highlighting (main branch: nvim-treesitter was archived;
  -- main is the rewrite required for Neovim 0.12+. Requires `tree-sitter` CLI on PATH.)
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').setup()

      -- Parsers to keep installed
      local ensure_installed = {
        'astro',
        'bash',
        'c',
        'css',
        'html',
        'javascript',
        'jsdoc',
        'json',
        'lua',
        'markdown',
        'markdown_inline',
        'query',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'yaml',
      }
      local installed = require('nvim-treesitter.config').get_installed()
      local to_install = vim
        .iter(ensure_installed)
        :filter(function(p)
          return not vim.list_contains(installed, p)
        end)
        :totable()
      if #to_install > 0 then
        require('nvim-treesitter').install(to_install)
      end

      -- Register Tiltfile as starlark
      vim.treesitter.language.register('starlark', 'tiltfile')

      -- Enable highlight + indent per-buffer (main branch no longer auto-enables).
      -- Only set indentexpr if treesitter started (otherwise breaks native indent).
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('UserTreesitter', { clear = true }),
        callback = function(args)
          local ok = pcall(vim.treesitter.start, args.buf)
          if ok then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- NOTE: `incremental_selection` (gnn/grn/grc/grm) was removed in the main-branch rewrite.
    end,
  },

  -- Treesitter textobjects (main branch; new API — manual keymaps)
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    config = function()
      require('nvim-treesitter-textobjects').setup {
        select = { lookahead = true },
        move = { set_jumps = true },
      }

      local select = require('nvim-treesitter-textobjects.select')
      local move = require('nvim-treesitter-textobjects.move')

      -- Select
      vim.keymap.set({ 'x', 'o' }, 'af', function()
        select.select_textobject('@function.outer', 'textobjects')
      end)
      vim.keymap.set({ 'x', 'o' }, 'if', function()
        select.select_textobject('@function.inner', 'textobjects')
      end)
      vim.keymap.set({ 'x', 'o' }, 'ac', function()
        select.select_textobject('@class.outer', 'textobjects')
      end)
      vim.keymap.set({ 'x', 'o' }, 'ic', function()
        select.select_textobject('@class.inner', 'textobjects')
      end)

      -- Move forward
      vim.keymap.set({ 'n', 'x', 'o' }, ']m', function()
        move.goto_next_start('@function.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, ']]', function()
        move.goto_next_start('@class.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, ']M', function()
        move.goto_next_end('@function.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, '][', function()
        move.goto_next_end('@class.outer', 'textobjects')
      end)

      -- Move backward
      vim.keymap.set({ 'n', 'x', 'o' }, '[m', function()
        move.goto_previous_start('@function.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, '[[', function()
        move.goto_previous_start('@class.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, '[M', function()
        move.goto_previous_end('@function.outer', 'textobjects')
      end)
      vim.keymap.set({ 'n', 'x', 'o' }, '[]', function()
        move.goto_previous_end('@class.outer', 'textobjects')
      end)
    end,
  },

  -- ============================================================================
  -- LSP & COMPLETION STACK (Native Neovim LSP replacing CoC)
  -- ============================================================================

  -- Mason: Package manager for LSP servers, formatters, linters, DAP servers
  -- Central hub for installing and managing all development tools
  -- UI: :Mason to browse and install tools
  {
    'williamboman/mason.nvim',
    lazy = false, -- Load immediately to ensure tools are available
    priority = 800, -- Load before LSP servers
    config = function()
      require('mason').setup({
        ui = {
          border = 'rounded',
          icons = {
            package_installed = '✓',
            package_pending = '➜',
            package_uninstalled = '✗',
          },
        },
      })
    end,
  },

  -- Mason-LSPConfig: Bridges mason.nvim with nvim-lspconfig
  -- Automatically sets up LSP servers installed via Mason
  -- OVERLAP: Also installs LSP servers (along with mason-tool-installer)
  -- but this one specifically handles LSP server configuration
  {
    'williamboman/mason-lspconfig.nvim',
    lazy = false,
    priority = 799, -- Load after mason, before lspconfig
    dependencies = { 'williamboman/mason.nvim', 'neovim/nvim-lspconfig' },
    config = function()
      local lsp_config = require('config.lsp')
      local util = require('lspconfig.util')

      -- Override ts_ls root_dir before mason-lspconfig sets it up
      vim.lsp.config('ts_ls', {
        root_dir = function(bufnr, on_dir)
          local fname = vim.api.nvim_buf_get_name(bufnr)
          local root = util.root_pattern('package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', '.git')(fname)
            or util.root_pattern('package.json', 'tsconfig.json', 'jsconfig.json')(fname)
          on_dir(root or vim.fn.getcwd())
        end,
      })

      require('mason-lspconfig').setup({
        -- Auto-install these LSP servers
        ensure_installed = {
          'ts_ls', -- TypeScript/JavaScript (formerly tsserver)
          'lua_ls', -- Lua
          'jsonls', -- JSON
          'yamlls', -- YAML
          'bashls', -- Bash
        },
        automatic_installation = true,
        -- Handlers automatically set up LSP servers (Neovim 0.11+ compatible)
        handlers = {
          -- Default handler for all servers
          function(server_name)
            local server_config = lsp_config.server_configs[server_name] or {}
            require('lspconfig')[server_name].setup(vim.tbl_deep_extend('force', {
              on_attach = lsp_config.on_attach,
              capabilities = lsp_config.capabilities,
            }, server_config))
          end,
        },
      })
    end,
  },

  -- Mason-Tool-Installer: Auto-installs formatters, linters, etc on startup
  -- OVERLAP: mason-lspconfig also installs LSP servers, but this adds
  -- convenience for formatters/linters and ensures tools are installed on startup
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    lazy = false,
    priority = 798,
    dependencies = { 'williamboman/mason.nvim' },
    config = function()
      require('mason-tool-installer').setup({
        ensure_installed = {
          'prettier', -- Formatter for JS/TS/JSON/YAML/etc
          'stylua', -- Lua formatter
        },
        auto_update = false,
        run_on_start = true,
      })
    end,
  },

  -- NvimLSPConfig: Quickstart configs for Neovim LSP
  -- Provides pre-configured settings for 100+ LSP servers
  -- Core plugin that connects Mason-installed servers to Neovim's LSP client
  {
    'neovim/nvim-lspconfig',
    lazy = false,
    priority = 797,
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
    },
    -- Configuration is in lua/config/lsp.lua (loaded from init.lua)
  },

  -- blink.cmp: Fast completion engine
  -- Replaces nvim-cmp with better performance and built-in sources
  {
    'saghen/blink.cmp',
    lazy = false,
    version = '1.*',
    dependencies = { 'rafamadriz/friendly-snippets' },
    opts = {
      keymap = {
        preset = 'default',
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<CR>'] = { 'accept', 'fallback' },
        ['<C-space>'] = { 'show', 'fallback' },
        ['<C-e>'] = { 'cancel', 'fallback' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
      },
      appearance = { nerd_font_variant = 'mono' },
      completion = {
        documentation = {
          auto_show = true,
          window = { border = 'rounded' },
        },
        menu = { border = 'rounded' },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
      signature = {
        enabled = true,
        window = {
          border = 'rounded',
          max_width = 80,
          show_documentation = false,
        },
      },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
    },
    opts_extend = { 'sources.default' },
  },

  -- conform.nvim: Async formatter
  -- Modern replacement for formatter.nvim and null-ls formatting
  -- OVERLAP: LSP servers can format via vim.lsp.buf.format(), but conform is:
  --   - Faster (async, doesn't block editor)
  --   - More flexible (can chain multiple formatters)
  --   - Works without LSP (standalone formatters like prettier)
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' }, -- Load before saving
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>F',
        function()
          require('conform').format({ async = true, lsp_fallback = true })
        end,
        mode = '',
        desc = 'Format buffer',
      },
    },
    config = function()
      require('conform').setup({
        formatters_by_ft = {
          javascript = { 'prettier' },
          javascriptreact = { 'prettier' },
          typescript = { 'prettier' },
          typescriptreact = { 'prettier' },
          json = { 'prettier' },
          yaml = { 'prettier' },
          lua = { 'stylua' },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_fallback = true,
        },
      })
    end,
  },

  -- trouble.nvim: Pretty diagnostics, references, quickfix list
  -- Beautiful UI for viewing diagnostics, LSP references, etc
  -- OVERLAP: Telescope can show diagnostics, but Trouble is purpose-built for:
  --   - Better grouping by file/severity
  --   - Persistent diagnostics window
  --   - Replaces CoC's :CocList diagnostics
  {
    'folke/trouble.nvim',
    cmd = { 'Trouble', 'TroubleToggle' },
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer Diagnostics (Trouble)' },
      { '<leader>xL', '<cmd>Trouble loclist toggle<cr>', desc = 'Location List (Trouble)' },
      { '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', desc = 'Quickfix List (Trouble)' },
    },
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require('trouble').setup({})
    end,
  },

  -- fidget.nvim: LSP progress notifications
  -- Shows LSP server status in bottom-right (e.g., "Indexing... 50%")
  -- Pure UI enhancement, no functional overlap with other plugins
  {
    'j-hui/fidget.nvim',
    event = 'LspAttach',
    opts = {
      notification = {
        window = {
          winblend = 0,
        },
      },
    },
  },

  -- which-key.nvim: Keybinding discovery and documentation
  -- Shows popup with available keybindings when you pause while typing
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    config = function()
      local wk = require('which-key')

      wk.setup({
        plugins = {
          marks = true,
          registers = true,
          spelling = {
            enabled = true,
            suggestions = 20,
          },
        },
        delay = 300, -- Popup delay in ms
        win = {
          border = 'rounded',
        },
      })

      -- Register keybinding groups with descriptions
      wk.add({
        { '<C-b>', desc = 'Buffers' },
        { '<leader>e', desc = 'Explorer' },
        { '<leader>s', group = 'Search' },
        { '<leader>sb', desc = 'Search buffer' },
        { '<leader>sd', desc = 'Grep string' },
        { '<leader>se', desc = 'Split explorer (horizontal)' },
        { '<leader>sh', desc = 'Search help' },
        { '<leader>so', desc = 'Buffer tags' },
        { '<leader>sp', desc = 'Live grep word' },
        { '<leader>st', desc = 'Search tags' },
        { '<leader>v', group = 'Vertical' },
        { '<leader>ve', desc = 'Vertical explorer' },
        { '<leader>b', desc = 'Git blame' },
        { '<leader>w', desc = 'Write' },
        { '<leader>W', desc = 'Write all' },
        { '<leader>f', desc = 'Find word (Ripgrep)' },
        { '<leader>F', desc = 'Format buffer' },
        { '<leader>g', group = 'Git' },
        { '<leader>gy', desc = 'Copy git link' },
        { '<leader>t', group = 'Terminal/Theme' },
        { '<leader>tv', desc = 'Vertical terminal' },
        { '<leader>th', desc = 'Horizontal terminal' },
        { '<leader>tf', desc = 'Floating terminal' },
        { '<leader>tt', desc = 'Toggle theme' },
        { '<leader>a', desc = 'Code actions' },
        { '<leader>ac', desc = 'Code action (cursor)' },
        { '<leader>rn', desc = 'Rename symbol' },
        { '<leader>qf', desc = 'Quick fix' },
        { '<leader>lf', desc = 'Format (LSP)' },
        { '<leader>x', group = 'Diagnostics' },
        { '<leader>xx', desc = 'Diagnostics' },
        { '<leader>xX', desc = 'Buffer diagnostics' },
        { '<leader>xL', desc = 'Location list' },
        { '<leader>xQ', desc = 'Quickfix list' },
        { '<space>s', desc = 'Workspace symbols' },
        { '<space>o', desc = 'Document symbols' },
        { 'gd', desc = 'Go to definition' },
        { 'gy', desc = 'Go to type definition' },
        { 'gi', desc = 'Go to implementation' },
        { 'gr', desc = 'Go to references' },
        { 'K', desc = 'Hover documentation' },
        { '[d', desc = 'Previous diagnostic' },
        { ']d', desc = 'Next diagnostic' },
      })
    end,
  },

  -- alpha-nvim: Startup dashboard with keybinding reference
  -- Shows on startup when opening nvim without a file
  {
    'goolord/alpha-nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      local alpha = require('alpha')
      local dashboard = require('alpha.themes.dashboard')

      -- Header
      dashboard.section.header.val = {
        [[                                                    ]],
        [[ ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗]],
        [[ ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║]],
        [[ ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║]],
        [[ ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║]],
        [[ ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║]],
        [[ ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
        [[                                                    ]],
      }

      -- Buttons with key shortcuts
      dashboard.section.buttons.val = {
        dashboard.button('e', '  New file', ':ene <BAR> startinsert<CR>'),
        dashboard.button('SPC SPC', '  Find file', ':Telescope find_files<CR>'),
        dashboard.button('SPC f g', '  Live grep', ':Telescope live_grep<CR>'),
        dashboard.button('c', '  Configuration', ':e $MYVIMRC<CR>'),
        dashboard.button('u', '  Update plugins', ':Lazy sync<CR>'),
        dashboard.button('q', '  Quit', ':qa<CR>'),
      }

      -- Footer with keybinding tips
      dashboard.section.footer.val = {
        '',
        'Quick Reference:',
        '',
        'Ctrl+n   Find files      |  Ctrl+p   Recent files',
        'Ctrl+\\   Terminal        |  Leader   Show all shortcuts',
        '',
        'gd       Go to def       |  gr       Go to references',
        'Leader+a Code actions    |  Leader+rn Rename',
        'Leader+F Format          |  Leader+g  Git',
        '',
        'Press <Leader> or <Space> to see all keybindings!',
      }

      -- Apply theme
      alpha.setup(dashboard.config)

      -- Disable folding on alpha buffer
      vim.cmd([[
        autocmd FileType alpha setlocal nofoldenable
      ]])
    end,
  },

  -- React extract (lazy-load on command)
  {
    'napmn/react-extract.nvim',
    cmd = { 'ReactExtract', 'ReactExtractToFile' },
  },

  -- Copy file path and line references
  {
    'cajames/copy-reference.nvim',
    opts = {},
    keys = {
      { 'yr', '<cmd>CopyReference file<cr>', mode = { 'n', 'v' }, desc = 'Copy file path' },
      { 'yrr', '<cmd>CopyReference line<cr>', mode = { 'n', 'v' }, desc = 'Copy file:line reference' },
    },
  },

  -- Git linker (lazy-load on keys)
  {
    'ruifm/gitlinker.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { '<leader>gy', mode = { 'n', 'v' }, desc = 'Copy git link' },
    },
    config = function()
      require 'gitlinker'.setup({
        opts = {
          remote = nil,
          add_current_line_on_normal_mode = true,
          action_callback = require 'gitlinker.actions'.copy_to_clipboard,
          print_url = true,
        },
        callbacks = {
          ['github.com'] = require 'gitlinker.hosts'.get_github_type_url,
          ['gitlab.com'] = require 'gitlinker.hosts'.get_gitlab_type_url,
          ['try.gitea.io'] = require 'gitlinker.hosts'.get_gitea_type_url,
          ['codeberg.org'] = require 'gitlinker.hosts'.get_gitea_type_url,
          ['bitbucket.org'] = require 'gitlinker.hosts'.get_bitbucket_type_url,
          ['try.gogs.io'] = require 'gitlinker.hosts'.get_gogs_type_url,
          ['git.sr.ht'] = require 'gitlinker.hosts'.get_srht_type_url,
          ['git.launchpad.net'] = require 'gitlinker.hosts'.get_launchpad_type_url,
          ['repo.or.cz'] = require 'gitlinker.hosts'.get_repoorcz_type_url,
          ['git.kernel.org'] = require 'gitlinker.hosts'.get_cgit_type_url,
          ['git.savannah.gnu.org'] = require 'gitlinker.hosts'.get_cgit_type_url,
        },
        mappings = '<leader>gy',
      })
    end,
  },

  -- Colorscheme: Catppuccin (load at startup for theme)
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = false,
    priority = 1000, -- Load before other plugins
  },

  -- Terminal (lazy-load on keys)
  {
    'akinsho/toggleterm.nvim',
    version = '*',
    keys = {
      { '<C-\\>', mode = { 'n', 'i', 't' }, desc = 'Toggle terminal' },
      { '<leader>tv', desc = 'Vertical terminal' },
      { '<leader>th', desc = 'Horizontal terminal' },
      { '<leader>tf', desc = 'Floating terminal' },
    },
    config = function()
      require('toggleterm').setup({
        -- Dynamic size based on direction
        size = function(term)
          if term.direction == 'horizontal' then
            return 15 -- 15 lines tall
          elseif term.direction == 'vertical' then
            return math.floor(vim.o.columns * 0.4) -- 40% of screen width
          end
        end,
        open_mapping = [[<C-\>]],
        insert_mappings = true,
        -- Default to vertical direction
        direction = 'vertical',
      })

      -- Keybindings for specific directions
      vim.keymap.set('n', '<leader>tv', function()
        vim.cmd('ToggleTerm direction=vertical')
      end, { desc = 'Vertical terminal' })

      vim.keymap.set('n', '<leader>th', function()
        vim.cmd('ToggleTerm direction=horizontal')
      end, { desc = 'Horizontal terminal' })

      vim.keymap.set('n', '<leader>tf', function()
        vim.cmd('ToggleTerm direction=float')
      end, { desc = 'Floating terminal' })

      -- Terminal navigation keymaps
      function _G.set_terminal_keymaps()
        local opts = { buffer = 0 }
        vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
        vim.keymap.set('t', '<C-j>', [[<Cmd>wincmd j<CR>]], opts)
        vim.keymap.set('t', '<C-k>', [[<Cmd>wincmd k<CR>]], opts)
        vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
        vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-w>]], opts)
      end

      vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')
    end,
  },

  -- Rainbow delimiters (load at startup for syntax highlighting)
  {
    'HiPhish/rainbow-delimiters.nvim',
    lazy = false,
    config = function()
      local rainbow_delimiters = require 'rainbow-delimiters'
      vim.g.rainbow_delimiters = {
        strategy = {
          [''] = rainbow_delimiters.strategy['global'],
          vim = rainbow_delimiters.strategy['local'],
        },
        query = {
          [''] = 'rainbow-delimiters',
          lua = 'rainbow-blocks',
        },
        priority = {
          [''] = 110,
          lua = 210,
        },
        highlight = {
          'RainbowDelimiterRed',
          'RainbowDelimiterYellow',
          'RainbowDelimiterBlue',
          'RainbowDelimiterOrange',
          'RainbowDelimiterGreen',
          'RainbowDelimiterViolet',
          'RainbowDelimiterCyan',
        },
      }
    end,
  },
}
