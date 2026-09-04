require('base')

local on_attach = require('lsp-attach')

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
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
local plugins = {
  {
    "kolemannix/k1.nvim",
    branch = "main",
    ft = "k1",
  },
  {
    "sindrets/diffview.nvim"
  },
  {
    'yorickpeterse/nvim-grey',
    lazy = false,
    priority = 1000,
  },
  {
    "j-hui/fidget.nvim",
    opts = {
      -- options
    },
  },

  { 'nvim-mini/mini.nvim', version = '*' },

  {
    "nvim-telescope/telescope.nvim",
    -- version = "0.1.8",
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      {
        "nvim-telescope/telescope-live-grep-args.nvim",
        -- This will not install any breaking changes.
        -- For major updates, this must be adjusted manually.
        version = "^1.0.0",
      },
    }
  },

  'lewis6991/gitsigns.nvim',

  {
    'renerocksai/telekasten.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    lazy = true
  },

  {
    'stevearc/oil.nvim',
    lazy = false,
    enabled = true,
    opts = {
      columns = {
        "size", "mtime"
      },
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      keymaps = {
        ["<C-s>"] = false,
        ["<C-v>"] = { "actions.select", opts = { vertical = true } },
        ["q"] = "actions.close",
        ["<esc>"] = "actions.close",
      },
      view_options = {
        is_always_hidden = function(name, bufnr)
          return false
        end,
        sort = {
          { "mtime", "desc" }
        }
      }
    },
    keys = {
      { "-", "<cmd>lua require('oil').toggle_float()<cr>", desc = "Open file browser" }
    },
  },

  {
    'zbirenbaum/copilot.lua',
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = {
          enabled = true,
          auto_trigger = false,
          keymap = {
            accept = "<C-CR>",
            accept_word = false,
            accept_line = false,
            -- next is bound below in a shared <Tab> map: copilot's own
            -- buffer-local <Tab> would shadow the global vim.snippet jump.
            next = false,
            prev = false,
            dismiss = "<C-e>",
          }
        }
      })
    end,
  },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = {
      highlight = {
        backdrop = false,
        matches = false,
      },
      label = {
        style = "overlay"
      }
    },
    -- stylua: ignore
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,   desc = "Flash" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end, desc = "Toggle Flash Search" },
      -- { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash Treesitter" },
      -- { "r",     mode = "o",               function() require("flash").remote() end,            desc = "Remote Flash" },
      -- { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
    },
  },
  {
    "scalameta/nvim-metals",
    lazy = true,
    ft = { "scala", "sbt", "java" },
    opts = function()
      local metals_config = require("metals").bare_config()
      metals_config.init_options.statusBarProvider = "off"
      metals_config.settings.defaultBspToBuildTool = true
      metals_config.settings.enableSemanticHighlighting = false
      metals_config.settings.inlayHints = {
        byNameParameters = { enable = false },
        hintsInPatternMatch = { enable = false },
        implicitArguments = { enable = false },
        implicitConversions = { enable = false },
        inferredTypes = { enable = false },
        typeParameters = { enable = false },
      }
      local metals_on_attach = function(client, buffer)
        vim.keymap.set("n", "<leader>MM", require('telescope').extensions.metals.commands, { desc = "Metals command picker" })
        vim.keymap.set("n", "<leader>Mf", "<cmd>MetalsRunScalafix<CR>", { desc = "[M]etals Scala[f]ix", buffer = buffer })
        vim.keymap.set("n", "<leader>Mx", "<cmd>MetalsCompileCancel<CR>", { desc = "[M]etals Compile cancel" })
        vim.keymap.set("n", "<leader>Mc", "<cmd>MetalsCompileCascade<CR>", { desc = "[M]etals [C]ompile Cascade" })
        vim.keymap.set("n", "<Leader>Ml", "<cmd>MetalsToggleLogs<CR>", {desc = "MetalsToggleLogs", buffer = buffer})
        on_attach(client, buffer)
      end
      metals_config.on_attach = metals_on_attach
      return metals_config
    end,
    config = function(self, metals_config)

      vim.keymap.set('n', '<leader>M', require('telescope').extensions.metals.commands,
        { noremap = true, silent = true, desc = 'Metals command picker' })

      local nvim_metals_group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        pattern = self.ft,
        callback = function()
          require("metals").initialize_or_attach(metals_config)
        end,
        group = nvim_metals_group,
      })
    end
  },
}

require("lazy").setup(plugins)

local default_guicursor = vim.o.guicursor

-- Theme: expedition33 when 'background' is dark, grey when light.
-- Toggle with <leader>tb, or :set background=light / :set background=dark.
local function apply_theme()
  if vim.o.background == "light" then
    vim.cmd.colorscheme("grey")
    vim.opt.guicursor = "n-v-c:block-Cursor,i-ci-ve:ver25-Cursor,r-cr:hor20-Cursor,o:hor50-Cursor"
    vim.api.nvim_set_hl(0, 'CursorLine', { bg = '#ececec' })
    vim.api.nvim_set_hl(0, 'Cursor', { bg = '#f9db70' })
    -- grey uses a flat #cccccc for all git signs; give hunks real colors
    vim.api.nvim_set_hl(0, 'GitSignsAdd', { fg = '#1C5708' })
    vim.api.nvim_set_hl(0, 'GitSignsChange', { fg = '#b37f02' })
    vim.api.nvim_set_hl(0, 'GitSignsDelete', { fg = '#c4331d' })
    vim.api.nvim_set_hl(0, 'GitSignsStagedAdd', { fg = '#1C5708' })
    vim.api.nvim_set_hl(0, 'GitSignsStagedChange', { fg = '#b37f02' })
    vim.api.nvim_set_hl(0, 'GitSignsStagedDelete', { fg = '#c4331d' })
    vim.api.nvim_set_hl(0, 'MiniDiffSignAdd', { fg = '#1C5708' })
    vim.api.nvim_set_hl(0, 'MiniDiffSignChange', { fg = '#b37f02' })
    vim.api.nvim_set_hl(0, 'MiniDiffSignDelete', { fg = '#c4331d' })
  else
    vim.cmd.colorscheme("expedition33")
    vim.opt.guicursor = default_guicursor
  end
end

apply_theme()

vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "background",
  group = vim.api.nvim_create_augroup("knix-theme", {}),
  callback = apply_theme,
})

vim.keymap.set("n", "<leader>tb", function()
  vim.o.background = vim.o.background == "dark" and "light" or "dark"
end, { desc = "Toggle light/dark background" })

require('globals')

-- <Tab>: jump to the next snippet tabstop, else cycle copilot suggestions,
-- else a literal tab. Replaces nvim's default snippet-only <Tab> map.
vim.keymap.set({ 'i', 's' }, '<Tab>', function()
  if vim.snippet.active({ direction = 1 }) then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  end
  local client = package.loaded['copilot.client']
  if client and client.buf_is_attached(0) then
    require('copilot.suggestion').next()
    return '<Ignore>'
  end
  return '<Tab>'
end, { expr = true, silent = true, desc = 'Snippet jump / copilot next / tab' })

vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Setup LSP stuff",
  group = vim.api.nvim_create_augroup("knix-lsp", {}),
  callback = function(ev)
    local buf = ev.buf
    local data = ev.data
    local client_id = data.client_id
    local client = assert(vim.lsp.get_client_by_id(client_id))
    if client:supports_method("textDocument/completion") then
      vim["bo"][buf]["omnifunc"] = "v:lua.vim.lsp.omnifunc"
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end
    if client:supports_method("textDocument/signatureHelp") then
      local provider = client.server_capabilities.signatureHelpProvider or {}
      local trigger_chars = {}
      for _, c in ipairs(provider.triggerCharacters or {}) do trigger_chars[c] = true end
      for _, c in ipairs(provider.retriggerCharacters or {}) do trigger_chars[c] = true end
      if next(trigger_chars) then
        local group = vim.api.nvim_create_augroup("knix-signature-" .. client_id .. "-" .. buf, {})
        vim.api.nvim_create_autocmd("InsertCharPre", {
          group = group,
          buffer = buf,
          callback = function()
            if trigger_chars[vim.v.char] then
              -- focusable=false: retriggering (e.g. the next ',') would
              -- otherwise jump the cursor into the float via focus_id.
              vim.schedule(function()
                vim.lsp.buf.signature_help({ focusable = false, silent = true, max_height = 12 })
              end)
            end
          end,
        })
        vim.api.nvim_create_autocmd("LspDetach", {
          buffer = buf,
          callback = function(dev)
            if dev.data.client_id == client_id then
              pcall(vim.api.nvim_del_augroup_by_id, group)
              return true
            end
          end,
        })
      end
    end
    -- if client:supports_method("textDocument/codeLens") then
    --   vim.lsp.codelens.enable(true, { bufnr = buf, client = client.id })
    -- end
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    end
    return nil
  end,
})

vim.diagnostic.config({
  -- Keep underlines: the old publishDiagnostics handler override set
  -- underline = false but never actually applied, so this is the
  -- behaviour that was always in effect.
  underline = true,
  virtual_text = false,
  -- virtual_text = { spacing = 2, severity = { min = vim.diagnostic.severity.ERROR } },
})

vim.lsp.config('*', {
  on_attach = on_attach
})
vim.lsp.enable('rust_analyzer')
vim.lsp.enable('clangd')
vim.lsp.enable('k1')

local run_in_term = function(prefix)
  return function(opts)
    -- Expand % and # BEFORE opening new buffer
    local current = vim.fn.expand "%:p"
    local alt = vim.fn.expand "#:p"
    local cmd = prefix .. opts.args:gsub("%%:p", current):gsub("%%", current):gsub("#", alt)
    vim.cmd "new"
    vim.bo.buftype = "nofile"
    vim.bo.bufhidden = "hide"
    vim.bo.swapfile = false
    vim.b.no_auto_close = true
    vim.fn.jobstart(cmd, {
      term = true,
      on_stdout = function()
        vim.schedule(function()
          vim.cmd [[ stopinsert ]]
          vim.api.nvim_feedkeys("G", "t", false)
        end)
      end,
    })
    vim.api.nvim_buf_set_keymap(0, "n", "q", ":q!<CR>", { noremap = true, silent = true })
  end
end

vim.api.nvim_create_user_command("R", run_in_term(""), { nargs = "+", complete = "shellcmdline" })
vim.keymap.set('n', '<leader>j', function() vim.api.nvim_feedkeys(":C just ", "t", false) end,
  { desc = "Start a :C just command" })
vim.api.nvim_create_user_command("J", run_in_term("just "), { nargs = "+", complete = "shellcmdline" })
