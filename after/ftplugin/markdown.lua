vim.treesitter.start()

vim.opt_local.wrap = true
vim.opt_local.conceallevel = 2
vim.opt_local.foldmethod = "expr"
vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt_local.foldlevel = 99


