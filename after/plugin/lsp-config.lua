on_attach = function(client, bufnr)
  local function named_opts(desc)
    return { noremap = true, silent = true, desc = desc, buffer = bufnr }
  end

  -- LSP
  vim.keymap.set('n', 'gs', require('telescope.builtin').lsp_dynamic_workspace_symbols,
    named_opts('[G]oto [S]ymbols lsp'))
  vim.keymap.set('n', 'gd', vim.lsp.buf.definition, named_opts('[G]o [d]efinition'))
  vim.keymap.set("n", "[e",
    function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR }) end,
    named_opts("Prev [E]rror"))
  vim.keymap.set("n", "]e",
    function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR }) end,
    named_opts("Next [E]rror"))
  vim.keymap.set("n", "<leader>d", function()
    vim.fn.setqflist({}, 'r', { title = "Diagnostics" })
    vim.diagnostic.setqflist({ severity = { min = vim.diagnostic.severity.WARN } })
  end, named_opts("[D]iagnostics (warnings and above)"))
  vim.keymap.set("n", "<leader>D",
    function()
      vim.fn.setqflist({}, 'r', { title = "Diagnostics" })
      vim.diagnostic.setqflist({ severity = vim.diagnostic.severity.ERROR })
    end,
    named_opts("[D]iagnostics (errors only)"))
  vim.keymap.set("n", "<leader>lf", vim.lsp.buf.format, named_opts("[l]sp [f]ormat"))
  vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, named_opts("[H]elp signature"))
end

vim.diagnostic.config({
  -- Keep underlines: the old publishDiagnostics handler override set
  -- underline = false but never actually applied, so this is the
  -- behaviour that was always in effect.
  underline = true,
  virtual_text = false,
  -- virtual_text = { spacing = 2, severity = { min = vim.diagnostic.severity.ERROR } },
})
