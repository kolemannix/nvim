vim.g.mapleader = ' '

vim.keymap.set({ 'n', 'x' }, 's', '<Nop>')
vim.keymap.set("n", "`", "<nop>")
vim.keymap.set("n", "R", "<nop>")

vim.keymap.set("n", "<esc>", "<esc><cmd>noh<cr>", {})

vim.cmd [[ set clipboard+=unnamedplus ]]

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.showtabline = 0
vim.opt.sessionoptions = 'curdir,folds,globals,help,tabpages,terminal,winsize'

vim.opt.completeopt = 'menu,menuone,noselect,noinsert'
vim.opt.pumheight = 10                          -- max items shown in popup menu

-- Completion popup: <CR> accepts the selection. Paging without inserting is
-- native <Down>/<Up>; <C-n>/<C-p> cannot be remapped here (keys valid in
-- CTRL-X mode bypass mappings while the pum is open) and always insert.
vim.keymap.set('i', '<CR>', function()
  if vim.fn.pumvisible() == 1 then
    if vim.fn.complete_info({ 'selected' }).selected ~= -1 then
      return '<C-y>'
    end
    -- complete()-driven pums (vim.lsp.completion) swallow a bare <CR>
    return '<C-e><CR>'
  end
  return '<CR>'
end, { expr = true, desc = 'Accept completion' })

vim.opt.laststatus = 3

vim.wo.number = false
vim.opt.winborder = "rounded"

vim.opt.title = true
vim.opt.expandtab = true
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 10
vim.opt.shell = 'zsh'
vim.opt.backupskip = '/tmp/*,/private/tmp/*'
vim.opt.swapfile = false
vim.opt.inccommand = 'split'
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.breakindent = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.path:append { '**' } -- Finding files, search into subfolders
vim.opt.wildignore:append { '*/node_modules/*', '*/target/*' }
vim.opt.relativenumber = false
vim.opt.termguicolors = true
vim.opt.showmode = false
vim.opt.cursorline = true
vim.opt.cmdwinheight = 15

vim.opt.timeoutlen = 300
vim.opt.timeout = true
vim.opt.updatetime = 50

-- Add asterisks in block comments. Must be per-buffer: ftplugins reset
-- 'formatoptions', so a global append here would be discarded.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('knix-formatoptions', {}),
  callback = function() vim.opt_local.formatoptions:append('r') end,
})

vim.opt.signcolumn = 'yes'

vim.opt.grepprg = "rg --type-add 'k1:*.k1' --vimgrep --smart-case"

-- For Neovide
vim.opt.guifont = { "JetBrainsMonoNL Nerd Font", ":h12" }
vim.g.neovide_scale_factor = 1.5
vim.g.neovide_scroll_animation_length = 0.15
vim.g.neovide_cursor_vfx_mode = "railgun"

vim.cmd [[ au BufRead,BufNewFile *.k1 set syntax=rust ]]

vim.cmd [[ autocmd QuickFixCmdPost [^l]* nested cwindow ]]
vim.cmd [[ autocmd QuickFixCmdPost    l* nested lwindow ]]

-- vim.o.foldmethod = "indent"
-- vim.o.foldminlines = 10
-- vim.o.foldnestmax = 3
--
vim.opt.fillchars:append { vert = '│' }
