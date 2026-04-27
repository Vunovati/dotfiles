-- GENERAL SETTINGS
-- Dependencies

-- Load lazy.nvim plugin manager (replaces Packer)
require('config.lazy')

require('keybindings')

-- LSP (Native Neovim LSP)
require('config.lsp') -- LSP server configurations and keybindings

-- Ensure LSP keybindings are set up when LSP attaches
-- This autocmd catches LSP attachment and manually applies our keybindings
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    local lsp_config = require('config.lsp')
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client then
      lsp_config.on_attach(client, ev.buf)
    end
  end,
})

-- Plugin configs are now managed by lazy.nvim in lua/plugins/init.lua

-- Make sure Tiltfile is recognized
vim.api.nvim_create_autocmd({ 'BufRead' }, {
  pattern = { 'Tiltfile' },
  command = 'set filetype=tiltfile',
})

-- Incremental live completion
vim.o.inccommand = 'nosplit'

-- Set highlight on search. This will remove the highlight after searching for text.
vim.o.hlsearch = false

-- Make relative line numbers default. The current line number will be shown as well as relative numbering from that current line. It makes navigating around code easier.
vim.wo.number = true
vim.wo.relativenumber = true

-- Do not save when switching buffers
vim.o.hidden = true

-- Enable break indent.
vim.o.breakindent = true

-- Save undo history.
vim.opt.undofile = true

-- Disable swap/backup (some LSP servers misbehave with them; also avoids E325 on jump-to-def)
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false

-- Case insensitive searching unless /C or capital in search.
vim.o.ignorecase = true
vim.o.smartcase = true

-- Decrease update time.
vim.o.updatetime = 250
vim.wo.signcolumn = 'yes'

-- Set colorscheme defaults (order is important here).
vim.o.termguicolors = true

-- mode already in lualine
vim.opt.showmode = false

-- Highlight on yank (copy). It will do a nice highlight blink of the thing you just copied.
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('YankHighlight', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Y yank until the end of line (consistent with D and C behavior)
vim.api.nvim_set_keymap('n', 'Y', 'y$', { noremap = true })

-- Set dark theme if macOS theme is dark, light otherwise.
local theme = vim.fn.system('defaults read -g AppleInterfaceStyle')
if string.find(theme, 'Dark') then
  vim.o.background = 'dark'
  vim.cmd([[colorscheme catppuccin-mocha]])
else
  vim.o.background = 'light'
  vim.cmd([[colorscheme catppuccin-latte]])
end

-- Manual theme toggle function
function ToggleTheme()
  if vim.o.background == 'dark' then
    vim.o.background = 'light'
    vim.cmd([[colorscheme catppuccin-latte]])
    print('Switched to light theme')
  else
    vim.o.background = 'dark'
    vim.cmd([[colorscheme catppuccin-mocha]])
    print('Switched to dark theme')
  end
end

-- Keybinding to toggle theme: <leader>tt
vim.keymap.set('n', '<leader>tt', ToggleTheme, { noremap = true, silent = true, desc = 'Toggle theme' })
