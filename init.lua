-- Enable Neovim fast Lua bytecode loader cache
if vim.loader then
  vim.loader.enable()
end

-- ==========================================================================
-- 1. BASIC SETTINGS & LEADER KEY
-- ==========================================================================
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Essential Editor Options
vim.opt.background = 'dark'        -- Avoid terminal DSR latency on startup
vim.opt.termguicolors = true       -- Enable true color support
vim.opt.number = true              -- Show line numbers
vim.opt.relativenumber = true      -- Show relative line numbers
vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.mouse = 'a'                -- Enable mouse mode
vim.opt.showmode = false           -- Don't show mode in command line (handled by statusline)
vim.opt.breakindent = true         -- Enable break indent
vim.opt.undofile = true            -- Save undo history
vim.opt.ignorecase = true          -- Case-insensitive searching
vim.opt.smartcase = true           -- Case-sensitive if capital letter included
vim.opt.signcolumn = 'yes'         -- Always show the signcolumn
vim.opt.updatetime = 250           -- Decrease update time
vim.opt.timeoutlen = 300           -- Fast mapped sequence wait time (300ms for instant leader response)
vim.opt.splitright = true          -- Split windows to the right
vim.opt.splitbelow = true          -- Split windows to the bottom
vim.opt.list = true                -- Show some invisible characters
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'       -- Preview substitutions live
vim.opt.cursorline = true          -- Highlight current line
vim.opt.scrolloff = 10             -- Keep 10 lines above/below cursor
vim.opt.clipboard = 'unnamedplus'  -- Sync system clipboard
vim.opt.confirm = true            -- Confirm to save changes before exiting modified buffer (Kickstart/LazyVim)
vim.opt.smoothscroll = true       -- Smooth scrolling on wrapped lines (LazyVim)
vim.opt.virtualedit = 'block'     -- Allow cursor to move where there is no text in visual block mode (LazyVim)
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.modeline = false           -- Disable modelines for security against untrusted files

-- Disable unused legacy remote providers for instant startup & clean healthcheck
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- Security: Prevent saving undo history or swap files for sensitive credentials
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  desc = 'Disable persistent undo & swap for sensitive files',
  group = vim.api.nvim_create_augroup('security-sensitive-files', { clear = true }),
  pattern = {
    '/tmp/*', '/dev/shm/*', '*.env', '*.env.*', '.envrc', '.netrc',
    '*.secret', '*.pem', '*.key', '*.p12', '*.pfx',
    'id_rsa*', 'id_ed25519*', 'id_ecdsa*',
  },
  callback = function()
    vim.opt_local.undofile = false
    vim.opt_local.swapfile = false
  end,
})

-- Basic Keymaps & Ergonomics (Kickstart / LazyVim / NvChad)
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlights' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Seamless Window Navigation Mappings (<C-h>, <C-j>, <C-k>, <C-l>)
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Terminal Mode Ergonomics
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Visual Mode Indent & Move Lines (LazyVim / NvChad standard)
vim.keymap.set('v', '<', '<gv', { desc = 'Indent left and retain selection' })
vim.keymap.set('v', '>', '>gv', { desc = 'Indent right and retain selection' })
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selection down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selection up' })

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Auto-sync buffers when files change on disk (LazyVim / NvChad)
vim.api.nvim_create_autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, {
  desc = 'Check if buffers changed on disk',
  group = vim.api.nvim_create_augroup('buffer-auto-checktime', { clear = true }),
  callback = function()
    if vim.bo.buftype ~= 'nofile' and vim.bo.buftype ~= 'terminal' then
      vim.cmd('checktime')
    end
  end,
})

-- Restore cursor to last position when reopening a file (Kickstart / LazyVim / NvChad)
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Go to last cursor position when opening buffer',
  group = vim.api.nvim_create_augroup('restore-last-cursor', { clear = true }),
  callback = function(event)
    local exclude = { 'gitcommit', 'gitrebase' }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].last_pos then
      return
    end
    vim.b[buf].last_pos = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Auto-resize window splits on terminal window resize (LazyVim / NvChad)
vim.api.nvim_create_autocmd('VimResized', {
  desc = 'Auto-resize splits when window is resized',
  group = vim.api.nvim_create_augroup('auto-resize-splits', { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    pcall(vim.cmd, 'tabdo wincmd =')
    pcall(vim.cmd, 'tabnext ' .. current_tab)
  end,
})

-- Quick-close helper windows with 'q' (Kickstart / LazyVim)
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Close helper buffers with q',
  group = vim.api.nvim_create_augroup('close-helper-windows', { clear = true }),
  pattern = { 'help', 'lspinfo', 'man', 'notify', 'qf', 'query', 'checkhealth' },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = event.buf, silent = true, desc = 'Quit helper buffer' })
  end,
})


-- ==========================================================================
-- 2. NATIVE PLUGIN INSTALLATION (vim.pack)
-- ==========================================================================
-- Using Neovim 0.12+ built-in `vim.pack.add` to install and load plugins.
-- Core UI/LSP plugins load eagerly; heavy/on-demand plugins load lazily.
vim.pack.add({
  'https://github.com/folke/tokyonight.nvim',
  'https://github.com/nvim-mini/mini.icons',
  'https://github.com/nvim-mini/mini.statusline',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/hrsh7th/cmp-nvim-lsp',
  'https://github.com/nvim-treesitter/nvim-treesitter',
})

vim.pack.add({
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/nvim-telescope/telescope-ui-select.nvim',
  'https://github.com/windwp/nvim-ts-autotag',
  'https://github.com/nvim-mini/mini.surround',
  'https://github.com/catgoose/nvim-colorizer.lua',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/hrsh7th/nvim-cmp',
  'https://github.com/hrsh7th/cmp-path',
  'https://github.com/hrsh7th/cmp-buffer',
  'https://github.com/L3MON4D3/LuaSnip',
  'https://github.com/saadparwaiz1/cmp_luasnip',
  'https://github.com/windwp/nvim-autopairs',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/nvim-tree/nvim-tree.lua',
}, { load = function() end })

local _loaded_packs = {}
local function packadd_lazy(names)
  local list = type(names) == 'table' and names or { names }
  for _, name in ipairs(list) do
    if not _loaded_packs[name] then
      _loaded_packs[name] = true
      vim.cmd.packadd({ name, magic = { file = false } })
      if vim.v.vim_did_init == 1 then
        local after_files = vim.fn.globpath(vim.o.packpath, 'pack/*/opt/' .. name .. '/after/plugin/**/*.{vim,lua}', false, true)
        for _, file in ipairs(after_files) do
          vim.cmd.source({ file, magic = { file = false } })
        end
      end
    end
  end
end


-- ==========================================================================
-- 3. PLUGIN CONFIGURATION
-- ==========================================================================

-- ------------------------------------------------------------------------
-- Keymap Popup & Hints: which-key.nvim (Deferred after first frame)
-- ------------------------------------------------------------------------
vim.api.nvim_create_autocmd('UIEnter', {
  group = vim.api.nvim_create_augroup('lazy-which-key', { clear = true }),
  once = true,
  callback = function()
    vim.schedule(function()
      packadd_lazy('which-key.nvim')
      local wk_ok, wk = pcall(require, 'which-key')
      if wk_ok then
        wk.setup({
          delay = 300,
        })
        wk.add({
          { '<leader>e', desc = 'Toggle File [E]xplorer' },
          { '<leader>s', group = '[S]earch' },
          { '<leader>r', group = '[R]ename' },
          { '<leader>c', group = '[C]ode' },
          { '<leader>t', group = '[T]oggle' },
          { '<leader>h', group = 'Git [H]unk' },
        })
      end
    end)
  end,
})

-- ------------------------------------------------------------------------
-- Theme: Tokyo Night (with Terminal Transparency)
-- ------------------------------------------------------------------------
local tokyonight_ok, tokyonight = pcall(require, 'tokyonight')
if tokyonight_ok then
  tokyonight.setup({
    transparent = true,
    styles = {
      sidebars = 'transparent',
      floats = 'transparent',
    },
  })
  pcall(vim.cmd.colorscheme, 'tokyonight-moon')
end

-- ------------------------------------------------------------------------
-- Custom LSP Diagnostic Signs & UI
-- ------------------------------------------------------------------------
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN]  = '󰀦 ',
      [vim.diagnostic.severity.INFO]  = '󰋼 ',
      [vim.diagnostic.severity.HINT]  = '󰌵 ',
    },
  },
  virtual_text = true,
  severity_sort = true,
  float = {
    border = 'rounded',
    source = 'if_many',
  },
})

-- ------------------------------------------------------------------------
-- Icons & Statusline: mini.icons & mini.statusline
-- ------------------------------------------------------------------------
local icons_ok, icons = pcall(require, 'mini.icons')
if icons_ok then
  icons.setup()
  pcall(icons.mock_nvim_web_devicons)
end

-- ------------------------------------------------------------------------
-- File Explorer: nvim-tree (VS Code-like sidebar)
-- ------------------------------------------------------------------------
-- Disable netrw for nvim-tree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local _nvim_tree_loaded = false
local function load_nvim_tree()
  if _nvim_tree_loaded then
    return
  end
  _nvim_tree_loaded = true
  packadd_lazy('nvim-tree.lua')

  local nvim_tree_ok, nvim_tree = pcall(require, 'nvim-tree')
  if not nvim_tree_ok then
    return
  end

  nvim_tree.setup({
    sync_root_with_cwd = true,
    respect_buf_cwd = true,
    view = {
      side = 'left',
      width = {
        min = 20,
        max = 50,
        padding = 2,
      },
    },
    renderer = {
      highlight_git = true,
      icons = {
        show = {
          file = true,
          folder = true,
          folder_arrow = true,
          git = true,
        },
      },
    },
    filters = {
      dotfiles = false,
      custom = { '^.git$' },
    },
    update_focused_file = {
      enable = true,
      update_root = false,
    },
    git = {
      enable = true,
      ignore = false,
    },
  })

  -- Auto-close Neovim if nvim-tree is the last remaining window
  vim.api.nvim_create_autocmd('QuitPre', {
    group = vim.api.nvim_create_augroup('nvim-tree-auto-close', { clear = true }),
    callback = function()
      local invalid_buftypes = { nofile = true, quickfix = true, loclist = true }
      if invalid_buftypes[vim.bo.buftype] or vim.bo.filetype == 'NvimTree' then
        return
      end

      local cur_win = vim.api.nvim_get_current_win()
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        if win ~= cur_win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative == '' then
          local buf = vim.api.nvim_win_get_buf(win)
          if vim.bo[buf].filetype ~= 'NvimTree' then
            return
          end
        end
      end

      pcall(vim.cmd, 'NvimTreeClose')
    end,
  })
end

-- <Space> e to toggle VS Code-like file explorer
vim.keymap.set('n', '<leader>e', function()
  load_nvim_tree()
  vim.cmd('NvimTreeToggle')
end, { desc = 'Toggle File [E]xplorer' })

vim.api.nvim_create_autocmd('CmdUndefined', {
  group = vim.api.nvim_create_augroup('lazy-nvim-tree', { clear = true }),
  pattern = 'NvimTree*',
  once = true,
  callback = load_nvim_tree,
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('lazy-nvim-tree-dir', { clear = true }),
  once = true,
  callback = function()
    if vim.fn.argc() > 0 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
      load_nvim_tree()
    end
  end,
})

local mode_icons = {
  ['n']     = '󰋜 NORMAL',
  ['no']    = '󰋜 N-OPERATOR',
  ['nov']   = '󰋜 N-OPERATOR',
  ['noV']   = '󰋜 N-OPERATOR',
  ['no\22'] = '󰋜 N-OPERATOR',
  ['niI']   = '󰋜 NORMAL',
  ['niR']   = '󰋜 NORMAL',
  ['niV']   = '󰋜 NORMAL',
  ['nt']    = '󰋜 NORMAL',
  ['ntT']   = '󰋜 NORMAL',
  ['v']     = '󰈈 VISUAL',
  ['vs']    = '󰈈 VISUAL',
  ['V']     = '󰈈 V-LINE',
  ['Vs']    = '󰈈 V-LINE',
  ['\22']   = '󰈈 V-BLOCK',
  ['\22s']  = '󰈈 V-BLOCK',
  ['s']     = '󰈈 SELECT',
  ['S']     = '󰈈 S-LINE',
  ['\19']   = '󰈈 S-BLOCK',
  ['i']     = '󰏫 INSERT',
  ['ic']    = '󰏫 INSERT',
  ['ix']    = '󰏫 INSERT',
  ['R']     = '󰛔 REPLACE',
  ['Rc']    = '󰛔 REPLACE',
  ['Rx']    = '󰛔 REPLACE',
  ['Rv']    = '󰛔 V-REPLACE',
  ['Rvc']   = '󰛔 V-REPLACE',
  ['Rvx']   = '󰛔 V-REPLACE',
  ['c']     = '󰞷 COMMAND',
  ['cv']    = '󰞷 EX',
  ['ce']    = '󰞷 EX',
  ['r']     = '󰛔 PROMPT',
  ['rm']    = '󰛔 MORE',
  ['r?']    = '󰛔 CONFIRM',
  ['!']     = ' SHELL',
  ['t']     = ' TERMINAL',
}

local statusline_ok, statusline = pcall(require, 'mini.statusline')
if statusline_ok then
  statusline.setup({
    use_icons = true,
    content = {
      active = function()
        local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
        local raw_mode = vim.api.nvim_get_mode().mode
        local custom_mode = mode_icons[raw_mode] or (raw_mode:upper())

        local git           = statusline.section_git({ trunc_width = 40 })
        local diff          = statusline.section_diff({ trunc_width = 75 })
        local diagnostics   = statusline.section_diagnostics({ trunc_width = 75 })
        local filename      = statusline.section_filename({ trunc_width = 140 })
        local fileinfo      = statusline.section_fileinfo({ trunc_width = 120 })
        local location      = statusline.section_location({ trunc_width = 75 })

        return statusline.combine_groups({
          { hl = mode_hl, strings = { custom_mode } },
          { hl = 'MiniStatuslineDevinfo', strings = { git, diff, diagnostics } },
          '%<',
          { hl = 'MiniStatuslineFilename', strings = { filename } },
          '%=',
          { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
          { hl = mode_hl, strings = { location } },
        })
      end,
    },
  })
end

-- ------------------------------------------------------------------------
-- Git Status Signs: gitsigns.nvim (Lazy-loaded on buffer open)
-- ------------------------------------------------------------------------
local _buffer_plugins_loaded = false
local function load_buffer_plugins()
  if _buffer_plugins_loaded then
    return
  end
  _buffer_plugins_loaded = true

  packadd_lazy({
    'gitsigns.nvim',
    'nvim-ts-autotag',
    'mini.surround',
    'nvim-colorizer.lua',
  })

  local gitsigns_ok, gitsigns = pcall(require, 'gitsigns')
  if gitsigns_ok then
    gitsigns.setup({
      signs = {
        add          = { text = '┃' },
        change       = { text = '┃' },
        delete       = { text = '_' },
        topdelete    = { text = '‾' },
        changedelete = { text = '~' },
        untracked    = { text = '┆' },
      },
      on_attach = function(bufnr)
        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation between git change hunks
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal({ ']c', bang = true })
          else
            gitsigns.nav_hunk('next')
          end
        end, { desc = 'Jump to next git change' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal({ '[c', bang = true })
          else
            gitsigns.nav_hunk('prev')
          end
        end, { desc = 'Jump to previous git change' })

        -- Hunk Actions
        map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'Git [H]unk [P]review' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'Git [H]unk [B]lame line' })
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'Git [H]unk [S]tage' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'Git [H]unk [R]eset' })
      end,
    })
  end

  -- Full-Stack HTML/JSX/TSX Auto-tagging & Auto-renaming
  local autotag_ok, autotag = pcall(require, 'nvim-ts-autotag')
  if autotag_ok then
    autotag.setup({
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true,
      },
    })
  end

  -- Full-Stack Surround Operations (Quotes, Brackets, HTML Tags)
  local surround_ok, surround = pcall(require, 'mini.surround')
  if surround_ok then
    surround.setup()
  end

  -- Full-Stack Inline Color Highlighter (Tailwind scoped strictly to web filetypes)
  local colorizer_ok, colorizer = pcall(require, 'colorizer')
  if colorizer_ok then
    local tw_on = { parsers = { tailwind = { enable = true } } }
    colorizer.setup({
      lazy_load = true,
      filetypes = {
        '*',
        '!NvimTree',
        '!TelescopePrompt',
        '!mason',
        '!help',
        '!qf',
        html = tw_on,
        css = tw_on,
        scss = tw_on,
        sass = tw_on,
        less = tw_on,
        javascript = tw_on,
        javascriptreact = tw_on,
        typescript = tw_on,
        typescriptreact = tw_on,
        vue = tw_on,
        svelte = tw_on,
        astro = tw_on,
      },
      options = {
        parsers = {
          css = true,
          css_fn = true,
          names = { enable = false },
          hex = {
            default = true,
            rgb = true,
            rrggbb = true,
            rrggbbaa = true,
            aarrggbb = true,
          },
          rgb = { enable = true },
          hsl = { enable = true },
          tailwind = { enable = false },
        },
        display = {
          mode = 'background',
        },
      },
    })
  end
end

vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  group = vim.api.nvim_create_augroup('lazy-buffer-plugins', { clear = true }),
  once = true,
  callback = load_buffer_plugins,
})

vim.api.nvim_create_autocmd('CmdUndefined', {
  group = vim.api.nvim_create_augroup('lazy-buffer-plugins-cmd', { clear = true }),
  pattern = { 'Gitsigns', 'Colorizer*' },
  once = true,
  callback = load_buffer_plugins,
})

-- ------------------------------------------------------------------------
-- Syntax Highlighting & Full-Stack Parsing: Treesitter
-- ------------------------------------------------------------------------
local function is_large_buffer(buf)
  local max_filesize = 100 * 1024
  local name = vim.api.nvim_buf_get_name(buf)
  if name == '' then
    return false
  end
  local ok, stats = pcall(vim.uv.fs_stat, name)
  return ok and stats and stats.size > max_filesize
end

local ts_parsers = {
  'lua', 'vim', 'vimdoc', 'bash',
  'c', 'cpp',
  'html', 'css', 'javascript', 'typescript', 'tsx',
  'python', 'json', 'json5', 'yaml', 'toml', 'sql',
  'markdown', 'markdown_inline', 'dockerfile',
}

local treesitter_ok, treesitter_configs = pcall(require, 'nvim-treesitter.configs')
if treesitter_ok then
  treesitter_configs.setup({
    ensure_installed = ts_parsers,
    auto_install = false,
    highlight = {
      enable = true,
      disable = function(_, buf)
        return is_large_buffer(buf)
      end,
      additional_vim_regex_highlighting = false,
    },
    indent = { enable = true },
  })
else
  local ts_ok, ts = pcall(require, 'nvim-treesitter')
  if ts_ok then
    pcall(ts.setup)
  end

  vim.api.nvim_create_user_command('TSInstallConfigured', function()
    if vim.fn.executable('tree-sitter') ~= 1 then
      vim.notify('tree-sitter CLI not found in PATH', vim.log.levels.WARN)
      return
    end
    if not ts_ok or not ts.install then
      vim.notify('nvim-treesitter.install is unavailable', vim.log.levels.ERROR)
      return
    end
    local installed = ts.get_installed and ts.get_installed() or {}
    local missing = vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, ts_parsers)
    if #missing == 0 then
      vim.notify('All configured Treesitter parsers are already installed', vim.log.levels.INFO)
      return
    end
    ts.install(missing)
  end, { desc = 'Install missing configured Treesitter parsers' })

  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Enable native Treesitter highlight & indent on main branch',
    group = vim.api.nvim_create_augroup('native-treesitter-start', { clear = true }),
    callback = function(event)
      if is_large_buffer(event.buf) then
        return
      end
      if pcall(vim.treesitter.start, event.buf) and ts_ok then
        vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })
end

-- ------------------------------------------------------------------------
-- File Searching: Telescope (Lazy-loaded on keymap, command, or ui.select)
-- ------------------------------------------------------------------------
local _telescope_loaded = false
local _telescope_builtin = nil

local function load_telescope()
  if _telescope_loaded then
    return _telescope_builtin
  end
  _telescope_loaded = true

  packadd_lazy({
    'plenary.nvim',
    'telescope.nvim',
    'telescope-ui-select.nvim',
  })

  local telescope_ok, telescope = pcall(require, 'telescope')
  if not telescope_ok then
    return nil
  end

  local previewers = require('telescope.previewers')

  -- Prevent previewing large files or binaries (avoids memory exhaustion / crashes)
  local _bad_extensions = {
    'sqlite3', 'db', 'png', 'jpg', 'jpeg', 'gif', 'webp', 'pdf', 'zip', 'tar',
    'gz', '7z', 'rar', 'pyc', 'so', 'dylib', 'dll', 'woff', 'woff2', 'ttf',
    'eot', 'mp4', 'mp3', 'mkv', 'avi', 'mov', 'iso', 'bin', 'exe'
  }

  -- Synchronous and thread-safe buffer previewer maker
  local safe_previewer_maker = function(filepath, bufnr, opts)
    opts = opts or {}
    filepath = vim.fs.normalize(filepath)

    -- Check file extension against binary blacklist
    local ext = string.match(filepath, '%.([a-zA-Z0-9]+)$')
    if ext and vim.tbl_contains(_bad_extensions, string.lower(ext)) then
      return
    end

    -- Check file size synchronously (limit previews to 100KB to prevent memory exhaustion / race conditions)
    local stat = vim.uv.fs_stat(filepath)
    if not stat or stat.size > 100000 then
      return
    end

    previewers.buffer_previewer_maker(filepath, bufnr, opts)
  end

  -- Detect fd / fdfind executable with fallback to rg
  local fd_cmd = vim.fn.executable('fd') == 1 and 'fd' or (vim.fn.executable('fdfind') == 1 and 'fdfind' or nil)
  local find_files_cmd = nil
  if fd_cmd then
    find_files_cmd = {
      fd_cmd,
      '--type', 'f',
      '--strip-cwd-prefix',
      '--hidden',
      '--exclude', '.git',
      '--exclude', '.venv',
      '--exclude', 'venv',
      '--exclude', 'env',
      '--exclude', 'node_modules',
      '--exclude', '__pycache__',
      '--exclude', '*.sqlite3',
      '--exclude', '*.pyc',
      '--exclude', '.cache',
      '--exclude', '.local',
      '--exclude', '.cargo',
      '--exclude', '.rustup',
      '--exclude', '.npm',
      '--exclude', 'snap',
    }
  elseif vim.fn.executable('rg') == 1 then
    find_files_cmd = {
      'rg',
      '--files',
      '--hidden',
      '--glob=!.git/*',
      '--glob=!venv/*',
      '--glob=!.venv/*',
      '--glob=!env/*',
      '--glob=!node_modules/*',
      '--glob=!__pycache__/*',
      '--glob=!*.sqlite3',
      '--glob=!*.pyc',
      '--glob=!.cache/*',
      '--glob=!.local/*',
      '--glob=!.cargo/*',
      '--glob=!.rustup/*',
      '--glob=!.npm/*',
      '--glob=!snap/*',
    }
  end

  telescope.setup({
    defaults = {
      buffer_previewer_maker = safe_previewer_maker,
      file_ignore_patterns = {
        '%.git/',
        'venv/.*',
        '%.venv/.*',
        'env/.*',
        'node_modules/.*',
        '__pycache__/.*',
        '%.sqlite3',
        '%.db',
        '%.pyc',
        'staticfiles/.*',
        'media/.*',
        '%.cache/.*',
        '%.local/.*',
        '%.cargo/.*',
        '%.rustup/.*',
        '%.npm/.*',
        'snap/.*',
        'Downloads/.*',
      },
      vimgrep_arguments = {
        'rg',
        '--color=never',
        '--no-heading',
        '--with-filename',
        '--line-number',
        '--column',
        '--smart-case',
        '--hidden',
        '--glob=!.git/*',
        '--glob=!venv/*',
        '--glob=!.venv/*',
        '--glob=!node_modules/*',
        '--glob=!__pycache__/*',
        '--glob=!*.sqlite3',
        '--glob=!.cache/*',
        '--glob=!.local/*',
        '--glob=!.cargo/*',
        '--glob=!.rustup/*',
        '--glob=!.npm/*',
        '--glob=!snap/*',
      },
    },
    pickers = {
      find_files = {
        hidden = true,
        find_command = find_files_cmd,
      },
    },
    extensions = {
      ['ui-select'] = {
        require('telescope.themes').get_dropdown(),
      },
    },
  })
  pcall(telescope.load_extension, 'ui-select')

  local builtin_ok, builtin = pcall(require, 'telescope.builtin')
  if builtin_ok then
    _telescope_builtin = builtin
  end
  return _telescope_builtin
end

-- Helper function to dynamically resolve the current folder or project root
-- This prevents Telescope from searching the entire $HOME directory
local function get_current_search_dir()
  local buf = vim.api.nvim_get_current_buf()
  local bufname = vim.api.nvim_buf_get_name(buf)
  local home = vim.env.HOME or os.getenv('HOME')

  if bufname and bufname ~= '' and vim.bo[buf].buftype == '' then
    local buf_dir = vim.fs.dirname(bufname)
    if buf_dir and buf_dir ~= '' then
      local root = vim.fs.root(buf, { '.git', 'package.json', 'Cargo.toml', 'pyproject.toml', 'go.mod', 'Makefile', '.root' })
      if root and root ~= home then
        return root
      end
      if buf_dir ~= home then
        return buf_dir
      end
    end
  end

  return vim.fn.getcwd()
end

vim.keymap.set('n', '<leader>sh', function()
  local b = load_telescope()
  if b then b.help_tags() end
end, { desc = '[S]earch [H]elp' })

vim.keymap.set('n', '<leader>sk', function()
  local b = load_telescope()
  if b then b.keymaps() end
end, { desc = '[S]earch [K]eymaps' })

vim.keymap.set('n', '<leader>sf', function()
  local b = load_telescope()
  if b then
    local search_dir = get_current_search_dir()
    b.find_files({
      cwd = search_dir,
      prompt_title = 'Find Files (' .. vim.fs.basename(search_dir) .. ')',
    })
  end
end, { desc = '[S]earch [F]iles (Current Folder/Root)' })

vim.keymap.set('n', '<leader>sw', function()
  local b = load_telescope()
  if b then
    local search_dir = get_current_search_dir()
    b.grep_string({
      cwd = search_dir,
      prompt_title = 'Grep String (' .. vim.fs.basename(search_dir) .. ')',
    })
  end
end, { desc = '[S]earch current [W]ord (Current Folder/Root)' })

vim.keymap.set('n', '<leader>sg', function()
  local b = load_telescope()
  if b then
    local search_dir = get_current_search_dir()
    b.live_grep({
      cwd = search_dir,
      prompt_title = 'Live Grep (' .. vim.fs.basename(search_dir) .. ')',
    })
  end
end, { desc = '[S]earch by [G]rep (Current Folder/Root)' })

vim.keymap.set('n', '<leader>sd', function()
  local b = load_telescope()
  if b then b.diagnostics() end
end, { desc = '[S]earch [D]iagnostics' })

vim.keymap.set('n', '<leader>sb', function()
  local b = load_telescope()
  if b then b.current_buffer_fuzzy_find() end
end, { desc = '[S]earch current [B]uffer' })

vim.keymap.set('n', '<leader><leader>', function()
  local b = load_telescope()
  if b then b.buffers() end
end, { desc = '[ ] Find existing buffers' })

-- Explicit CWD search mappings if needed
vim.keymap.set('n', '<leader>sF', function()
  local b = load_telescope()
  if b then b.find_files({ cwd = vim.fn.getcwd() }) end
end, { desc = '[S]earch [F]iles in CWD' })

vim.keymap.set('n', '<leader>sG', function()
  local b = load_telescope()
  if b then b.live_grep({ cwd = vim.fn.getcwd() }) end
end, { desc = '[S]earch by [G]rep in CWD' })

vim.api.nvim_create_autocmd('CmdUndefined', {
  group = vim.api.nvim_create_augroup('lazy-telescope', { clear = true }),
  pattern = 'Telescope',
  once = true,
  callback = load_telescope,
})

local _orig_ui_select = vim.ui.select
vim.ui.select = function(...)
  vim.ui.select = _orig_ui_select
  load_telescope()
  return vim.ui.select(...)
end

-- ------------------------------------------------------------------------
-- LSP Configuration & Mason (Language Servers) - Full Stack Ready
-- ------------------------------------------------------------------------
local _mason_loaded = false
local function load_mason()
  if _mason_loaded then
    return
  end
  _mason_loaded = true

  packadd_lazy({
    'mason.nvim',
    'mason-lspconfig.nvim',
  })

  local mason_ok, mason = pcall(require, 'mason')
  if mason_ok then
    mason.setup()
  end

  local mason_lsp_ok, mason_lspconfig = pcall(require, 'mason-lspconfig')
  if mason_lsp_ok then
    mason_lspconfig.setup({
      ensure_installed = {},
    })
  end
end

-- 1. Setup global capabilities and root markers for native vim.lsp.config
local caps = vim.lsp.protocol.make_client_capabilities()
local cmp_lsp_ok, cmp_nvim_lsp = pcall(require, 'cmp_nvim_lsp')
if cmp_lsp_ok then
  caps = vim.tbl_deep_extend('force', caps, cmp_nvim_lsp.default_capabilities())
end
vim.lsp.config('*', {
  capabilities = caps,
  root_markers = { '.git' },
})

-- 2. Configure specific servers via the new native vim.lsp.config API
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      diagnostics = { globals = { 'vim' } },
    },
  },
})

-- Full Stack Web: TypeScript / JavaScript / React / Next.js
vim.lsp.config('ts_ls', {
  settings = {
    typescript = {
      inlayHints = {
        includeInlayParameterNameHints = 'all',
        includeInlayVariableTypeHints = true,
      },
    },
    javascript = {
      inlayHints = {
        includeInlayParameterNameHints = 'all',
        includeInlayVariableTypeHints = true,
      },
    },
  },
})

-- Full Stack Web: ESLint (Linting Diagnostics & Auto-fix for JS / TS / React)
vim.lsp.config('eslint', {
  settings = {
    workingDirectories = { mode = 'auto' },
  },
})

-- Full Stack Web: Oxlint (High-performance Rust-based JS/TS Linter)
vim.lsp.config('oxlint', {
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, {
      { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' },
      'package.json',
      '.git',
    })
    if root then
      on_dir(root)
      return
    end
    if vim.bo[bufnr].buftype == '' then
      local name = vim.api.nvim_buf_get_name(bufnr)
      if name ~= '' then
        on_dir(vim.fs.dirname(name))
        return
      end
    end
    on_dir(vim.fn.getcwd())
  end,
  workspace_required = false,
})

-- Full Stack Web: Tailwind CSS
vim.lsp.config('tailwindcss', {
  filetypes = { 'html', 'css', 'scss', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue', 'svelte' },
})

-- Full Stack Web: HTML & CSS
vim.lsp.config('html', {})
vim.lsp.config('cssls', {})

-- Full Stack Web: Emmet (HTML/JSX expansion)
vim.lsp.config('emmet_language_server', {
  filetypes = { 'css', 'html', 'javascriptreact', 'less', 'sass', 'scss', 'typescriptreact', 'vue' },
})

-- Full Stack Data & DevOps: JSON, Docker, SQL
vim.lsp.config('jsonls', {})
vim.lsp.config('dockerls', {})
vim.lsp.config('sqlls', {})

-- Backend: Python (Django / FastAPI / Flask)
vim.lsp.config('pyright', {
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = 'openFilesOnly',
        ignore = { 'venv', '.venv', 'env', 'node_modules', '__pycache__' },
      },
    },
  },
})

-- Systems: C / C++
vim.lsp.config('clangd', {
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
  cmd = {
    'clangd',
    '--background-index',
    '--clang-tidy',
    '--header-insertion=iwyu',
    '--completion-style=detailed',
    '--function-arg-placeholders',
    '--fallback-style=llvm',
    '--enable-config',
    '--query-driver=/usr/bin/g++,/usr/bin/c++,/usr/bin/clang++,/usr/bin/*g++',
  },
})

-- Novel & Prose Writing / Grammar: LTeX (LanguageTool)
-- Deep syntactic grammar analysis, sentence structure checks, and accurate word correction
vim.lsp.config('ltex', {
  filetypes = { 'markdown', 'text', 'gitcommit' },
  settings = {
    ltex = {
      language = 'en-US',
      enabled = { 'markdown', 'text', 'gitcommit' },
      sentenceCacheSize = 5000,
      additionalRules = {
        enablePickyRules = true,
        motherTongue = 'en-US',
      },
    },
  },
})

-- 3. Lazy-load Mason & mason-lspconfig before FileType LSP activation or on :Mason*
vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile', 'FileType' }, {
  group = vim.api.nvim_create_augroup('lazy-mason', { clear = true }),
  once = true,
  callback = load_mason,
})

vim.api.nvim_create_autocmd('CmdUndefined', {
  group = vim.api.nvim_create_augroup('lazy-mason-cmd', { clear = true }),
  pattern = 'Mason*',
  once = true,
  callback = load_mason,
})

-- Enable any configured servers already available on system PATH (outside Mason)
local system_lsp_bins = {
  lua_ls = 'lua-language-server',
  ts_ls = 'typescript-language-server',
  eslint = 'vscode-eslint-language-server',
  oxlint = 'oxlint',
  tailwindcss = 'tailwindcss-language-server',
  html = 'vscode-html-language-server',
  cssls = 'vscode-css-language-server',
  emmet_language_server = 'emmet-language-server',
  jsonls = 'vscode-json-language-server',
  dockerls = 'docker-langserver',
  sqlls = 'sql-language-server',
  pyright = 'pyright-langserver',
  clangd = 'clangd',
  ltex = 'ltex-ls',
}
for server, bin in pairs(system_lsp_bins) do
  if vim.fn.executable(bin) == 1 then
    vim.lsp.enable(server)
  end
end

-- 4. Keybindings & Autocmds for when an LSP attaches
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    local map = function(keys, func, desc, mode)
      vim.keymap.set(mode or 'n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('gd', function()
      local b = load_telescope()
      if b then b.lsp_definitions() else vim.lsp.buf.definition() end
    end, '[G]oto [D]efinition')
    map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
    map('gr', function()
      local b = load_telescope()
      if b then b.lsp_references() else vim.lsp.buf.references() end
    end, '[G]oto [R]eferences')
    map('gI', function()
      local b = load_telescope()
      if b then b.lsp_implementations() else vim.lsp.buf.implementation() end
    end, '[G]oto [I]mplementation')
    map('<leader>D', function()
      local b = load_telescope()
      if b then b.lsp_type_definitions() else vim.lsp.buf.type_definition() end
    end, 'Type [D]efinition')
    map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'v' })
    map('<leader>cd', vim.diagnostic.open_float, '[C]ode [D]iagnostic popup')
    map('K', vim.lsp.buf.hover, 'Hover Documentation')
    map('[d', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'Previous Diagnostic')
    map(']d', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'Next Diagnostic')

    -- Toggle Inlay Hints if supported by LSP (Kickstart standard)
    if client and client:supports_method('textDocument/inlayHint') then
      map('<leader>th', function()
        local current = vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })
        vim.lsp.inlay_hint.enable(not current, { bufnr = event.buf })
      end, '[T]oggle Inlay [H]ints')
    end

    -- Highlight symbol under cursor when idle (if supported by LSP)
    if client and client:supports_method('textDocument/documentHighlight') then
      local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight-' .. event.buf, { clear = true })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        buffer = event.buf,
        group = highlight_augroup,
        callback = function(detach_event)
          vim.lsp.buf.clear_references()
          for _, c in ipairs(vim.lsp.get_clients({ bufnr = detach_event.buf })) do
            if c.id ~= detach_event.data.client_id and c:supports_method('textDocument/documentHighlight') then
              return
            end
          end
          pcall(vim.api.nvim_del_augroup_by_id, highlight_augroup)
        end,
      })
    end
  end,
})

-- ------------------------------------------------------------------------
-- Auto-completion & Auto-pairing (Lazy-loaded on InsertEnter)
-- ------------------------------------------------------------------------
vim.api.nvim_create_autocmd('InsertEnter', {
  group = vim.api.nvim_create_augroup('lazy-insert-plugins', { clear = true }),
  once = true,
  callback = function()
    packadd_lazy({
      'nvim-cmp',
      'LuaSnip',
      'cmp-path',
      'cmp-buffer',
      'cmp_luasnip',
      'nvim-autopairs',
    })

    local cmp_ok, cmp = pcall(require, 'cmp')
    local luasnip_ok, luasnip = pcall(require, 'luasnip')

    if cmp_ok and luasnip_ok then
      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },
        mapping = cmp.mapping.preset.insert({
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-y>'] = cmp.mapping.confirm({ select = true }), -- Accept completion
          ['<C-Space>'] = cmp.mapping.complete({}),           -- Trigger completion manually
          -- Snippet Jump navigation
          ['<C-l>'] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { 'i', 's' }),
          ['<C-h>'] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { 'i', 's' }),
        }),
        sources = {
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'path' },
          { name = 'buffer', keyword_length = 3 },
        },
      })

      -- Clear LuaSnip session on leaving insert mode to prevent ghost jumps
      vim.api.nvim_create_autocmd('ModeChanged', {
        group = vim.api.nvim_create_augroup('luasnip-unlink-on-leave', { clear = true }),
        pattern = '*:n',
        callback = function()
          if ((vim.v.event.old_mode == 's' and vim.v.event.new_mode == 'n') or vim.v.event.old_mode == 'i')
              and luasnip.session.current_nodes[vim.api.nvim_get_current_buf()]
              and not luasnip.session.jump_active
          then
            luasnip.unlink_current()
          end
        end,
      })
    end

    local autopairs_ok, autopairs = pcall(require, 'nvim-autopairs')
    if autopairs_ok then
      autopairs.setup({
        check_ts = true, -- Use treesitter to check for a pair
      })

      -- Automatically add `(` after selecting a function or method from nvim-cmp
      if cmp_ok then
        local cmp_autopairs_ok, cmp_autopairs = pcall(require, 'nvim-autopairs.completion.cmp')
        if cmp_autopairs_ok then
          cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
        end
      end
    end
  end,
})

-- ------------------------------------------------------------------------
-- Formatter: Prettier & Format-on-Save Integration (ESLint + Prettier)
-- ------------------------------------------------------------------------
local prettier_supported_fts = {
  javascript = true,
  javascriptreact = true,
  typescript = true,
  typescriptreact = true,
  vue = true,
  svelte = true,
  css = true,
  scss = true,
  less = true,
  html = true,
  json = true,
  jsonc = true,
  yaml = true,
  markdown = true,
  graphql = true,
}

local _prettier_bin_cache = {}
local function get_prettier_bin(filepath)
  local search_dir = (filepath and filepath ~= '') and vim.fs.dirname(filepath) or vim.fn.getcwd()
  if _prettier_bin_cache[search_dir] ~= nil then
    return _prettier_bin_cache[search_dir] or nil
  end

  -- 1. Check local node_modules upward from buffer directory
  local found_bin = nil
  local dirs = { search_dir }
  for parent in vim.fs.parents(search_dir) do
    dirs[#dirs + 1] = parent
  end
  for _, dir in ipairs(dirs) do
    local candidate = vim.fs.joinpath(dir, 'node_modules', '.bin', 'prettier')
    if vim.fn.executable(candidate) == 1 then
      found_bin = candidate
      break
    end
  end

  -- 2. Check Mason installation
  if not found_bin then
    local mason_bin = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason', 'bin', 'prettier')
    if vim.fn.executable(mason_bin) == 1 then
      found_bin = mason_bin
    end
  end

  -- 3. Check system PATH
  if not found_bin then
    local path_bin = vim.fn.exepath('prettier')
    if path_bin ~= '' then
      found_bin = path_bin
    end
  end

  _prettier_bin_cache[search_dir] = found_bin or false
  return found_bin
end

local function apply_prettier_result(bufnr, lines, orig_text, res, opts, start_tick)
  local timeout_ms = opts.timeout or 1000
  if not res or res.code == 124 then
    if not opts.silent then
      vim.notify(('Prettier timed out after %gs'):format(timeout_ms / 1000), vim.log.levels.WARN)
    end
    return false
  end
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end
  if start_tick and vim.api.nvim_buf_get_changedtick(bufnr) ~= start_tick then
    if not opts.silent then
      vim.notify('Prettier skipped: buffer changed while formatting', vim.log.levels.WARN)
    end
    return false
  end
  if res.code == 0 and res.stdout and #res.stdout > 0 then
    local new_lines = vim.split(res.stdout, '\n', { plain = true })
    if #new_lines > 0 and new_lines[#new_lines] == '' then
      table.remove(new_lines, #new_lines)
    end

    local formatted_text = table.concat(new_lines, '\n')
    if orig_text ~= formatted_text then
      local current_win = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_get_buf(current_win) == bufnr then
        local cursor = vim.api.nvim_win_get_cursor(current_win)
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
        local count = vim.api.nvim_buf_line_count(bufnr)
        if cursor[1] > count then
          cursor[1] = count
        end
        pcall(vim.api.nvim_win_set_cursor, current_win, cursor)
      else
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, new_lines)
      end
      if not opts.silent then
        vim.notify('Formatted with Prettier', vim.log.levels.INFO)
      end
    elseif not opts.silent then
      vim.notify('Prettier: Buffer already formatted', vim.log.levels.INFO)
    end
    return true
  elseif res.code ~= 0 then
    if not opts.silent then
      local err = res.stderr or 'Prettier formatting failed'
      vim.notify('Prettier error: ' .. err, vim.log.levels.ERROR)
    end
    return false
  end
  return false
end

local function format_with_prettier(opts)
  opts = opts or {}
  local bufnr = opts.bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end

  local ft = vim.bo[bufnr].filetype
  if not prettier_supported_fts[ft] and not opts.force then
    if not opts.silent then
      vim.notify('Prettier does not support filetype: ' .. (ft ~= '' and ft or 'unknown'), vim.log.levels.WARN)
    end
    return false
  end

  local filepath = vim.api.nvim_buf_get_name(bufnr)
  local prettier = get_prettier_bin(filepath)
  if not prettier then
    if not opts.silent then
      vim.notify('Prettier executable not found. Install via Mason (:MasonInstall prettier)', vim.log.levels.ERROR)
    end
    return false
  end

  if not opts.force then
    if filepath ~= '' then
      local stat = vim.uv.fs_stat(filepath)
      if stat and stat.size > 100000 then
        return false
      end
    end
    local line_count = vim.api.nvim_buf_line_count(bufnr)
    if vim.api.nvim_buf_get_offset(bufnr, line_count) > 100000 then
      return false
    end
  end

  local args = { prettier }
  if filepath ~= '' then
    table.insert(args, '--stdin-filepath')
    table.insert(args, filepath)
  else
    table.insert(args, '--parser')
    local parser_map = {
      javascript = 'babel',
      javascriptreact = 'babel',
      typescript = 'typescript',
      typescriptreact = 'typescript',
      html = 'html',
      css = 'css',
      scss = 'scss',
      json = 'json',
      yaml = 'yaml',
      markdown = 'markdown',
      graphql = 'graphql',
      vue = 'vue',
      svelte = 'html',
    }
    table.insert(args, parser_map[ft] or 'babel')
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local input = table.concat(lines, '\n')
  local timeout_ms = opts.timeout or (opts.async and 5000 or 1000)

  if opts.async then
    local start_tick = vim.api.nvim_buf_get_changedtick(bufnr)
    vim.system(args, { stdin = input, text = true, timeout = timeout_ms }, vim.schedule_wrap(function(res)
      local ok = apply_prettier_result(bufnr, lines, input, res, opts, start_tick)
      if not ok and opts.on_fail then
        opts.on_fail()
      end
    end))
    return true
  end

  local res = vim.system(args, { stdin = input, text = true, timeout = timeout_ms }):wait(timeout_ms)
  return apply_prettier_result(bufnr, lines, input, res, opts, nil)
end

-- Enable auto format on save by default
vim.g.prettier_autoformat = true

-- User Commands
vim.api.nvim_create_user_command('Prettier', function()
  format_with_prettier({ force = true, silent = false, async = true, timeout = 5000 })
end, { desc = 'Format current buffer with Prettier' })

vim.api.nvim_create_user_command('PrettierToggle', function()
  vim.g.prettier_autoformat = not vim.g.prettier_autoformat
  local status = vim.g.prettier_autoformat and 'enabled' or 'disabled'
  vim.notify('Prettier format-on-save ' .. status, vim.log.levels.INFO)
end, { desc = 'Toggle Prettier format-on-save' })

-- Global Keybindings (Work across all buffers, whether LSP is attached or not)
vim.keymap.set('n', '<leader>cp', function()
  format_with_prettier({ force = true, silent = false, async = true, timeout = 5000 })
end, { desc = '[C]ode [P]rettier Format' })

vim.keymap.set('n', '<leader>cf', function()
  if not format_with_prettier({
    silent = false,
    async = true,
    timeout = 5000,
    on_fail = function()
      vim.lsp.buf.format({ async = true })
    end,
  }) then
    vim.lsp.buf.format({ async = true })
  end
end, { desc = '[C]ode [F]ormat Buffer (Prettier / LSP)' })

vim.keymap.set('n', '<leader>tp', function()
  vim.g.prettier_autoformat = not vim.g.prettier_autoformat
  local status = vim.g.prettier_autoformat and 'enabled' or 'disabled'
  vim.notify('Prettier format-on-save ' .. status, vim.log.levels.INFO)
end, { desc = '[T]oggle [P]rettier format-on-save' })

-- Auto-Format On Save (BufWritePre) for Prettier, ESLint & Oxlint
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Auto-format buffer with Prettier, ESLint & Oxlint on save',
  group = vim.api.nvim_create_augroup('kickstart-format-on-save', { clear = true }),
  callback = function(event)
    if not vim.g.prettier_autoformat then
      return
    end

    -- Run ESLint auto-fixes first if ESLint language server is active on buffer
    local eslint_clients = vim.lsp.get_clients({ bufnr = event.buf, name = 'eslint' })
    if #eslint_clients > 0 then
      vim.api.nvim_buf_call(event.buf, function()
        pcall(vim.cmd, 'silent! LspEslintFixAll')
      end)
    end

    -- Run Oxlint auto-fixes synchronously with bounded timeout so edits land before Prettier & disk write
    local oxlint_clients = vim.lsp.get_clients({ bufnr = event.buf, name = 'oxlint' })
    for _, client in ipairs(oxlint_clients) do
      local exec_provider = client.server_capabilities.executeCommandProvider
      local commands = type(exec_provider) == 'table' and exec_provider.commands or {}
      if vim.list_contains(commands, 'oxc.fixAll') then
        pcall(function()
          client:request_sync('workspace/executeCommand', {
            command = 'oxc.fixAll',
            arguments = { { uri = vim.uri_from_bufnr(event.buf) } },
          }, 1000, event.buf)
        end)
      end
    end

    -- Format with Prettier (bounded 1s timeout so saves never freeze UI)
    format_with_prettier({ bufnr = event.buf, silent = true, timeout = 1000 })
  end,
})

-- ==========================================================================
-- END OF CONFIG
-- ==========================================================================

