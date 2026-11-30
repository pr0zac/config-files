-- Must be set before lazy.nvim loads so plugin keymaps use the right leader
vim.g.mapleader = ','

-- Global options
vim.cmd('syntax on')
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.colorcolumn = '81'

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.backspace = { 'indent', 'eol', 'start' }
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.clipboard = 'unnamedplus'
vim.opt.modeline = false

vim.opt.history = 1000
vim.opt.showbreak = '...'
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.list = false
vim.opt.hidden = true
vim.opt.cmdheight = 2
vim.opt.updatetime = 250

vim.opt.smarttab = true
vim.opt.softtabstop = 2
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

vim.opt.viminfo:append('n~/.vim_other/viminfo')
vim.opt.undodir = vim.fn.expand('~/.vim_other/_backup')
vim.opt.undofile = true
vim.opt.signcolumn = 'yes'

vim.opt.wildmode = { 'list:longest', 'list:full' }
vim.opt.wildmenu = true
vim.opt.wildignore:append({ '*.o', '*.obj', '.git', '*.rbc', '*.pyc', '__pycache__' })
vim.opt.completeopt = { 'longest', 'menu', 'noinsert', 'noselect' }
vim.opt.mouse = 'a'

vim.opt.laststatus = 2
vim.opt.ttimeoutlen = 50

-- Python host
vim.g.python3_host_prog = vim.fn.expand('~/.venvs/nvim/bin/python')
vim.cmd('silent! python3 1')

-- Global keymaps (non-plugin)

-- dear f1 key, please go fuck yourself, sincerely zac
vim.keymap.set({ 'i', 'n', 'v' }, '<F1>', '<Esc>')

vim.keymap.set({ 'n', 'v' }, '<PageUp>', '<C-U>', { silent = true })
vim.keymap.set('i', '<PageUp>', '<C-\\><C-O><C-U>', { silent = true })
vim.keymap.set({ 'n', 'v' }, '<PageDown>', '<C-D>', { silent = true })
vim.keymap.set('i', '<PageDown>', '<C-\\><C-O><C-D>', { silent = true })

vim.keymap.set('n', 'gh', ':bp<CR>')
vim.keymap.set('n', 'gl', ':bn<CR>')

vim.keymap.set('', '<leader>w', ':%s/\\s\\+$//e<CR>')
vim.keymap.set('n', '<leader>j', ":execute '%!python -m json.tool'<CR>")

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Global autocommands (non-plugin)

local function set_cursor_position()
  if not vim.bo.filetype:lower():match('commit') then
    local last_pos = vim.fn.line("'\"")
    if last_pos > 0 and last_pos <= vim.fn.line('$') then
      vim.cmd("normal! g`\"")
      vim.cmd('normal! zz')
    end
  end
end
vim.api.nvim_create_autocmd('BufReadPost', { callback = set_cursor_position })

vim.api.nvim_create_autocmd('VimResized', { command = 'wincmd =' })

local function rematch_whitespace()
  vim.api.nvim_set_hl(0, 'ExtraWhitespace', { ctermbg = 204, bg = '#E06C75' })
  vim.cmd([[match ExtraWhitespace /\s\+$/]])
  vim.api.nvim_set_hl(0, 'Conceal', { underline = true, ctermfg = 59, fg = '#5c6370' })
end
vim.api.nvim_create_autocmd('ColorScheme', { callback = rematch_whitespace })
vim.api.nvim_create_autocmd('BufRead', { callback = rematch_whitespace })
vim.api.nvim_create_autocmd('InsertEnter', { callback = rematch_whitespace })
vim.api.nvim_create_autocmd('InsertLeave', { callback = rematch_whitespace })

-- Plugins
require('lazy').setup({

  -- Colorscheme — must load first
  {
    'pr0zac/onedark.vim',
    -- Plug('joshdick/onedark.vim')
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd('colorscheme onedark')
    end,
  },

  -- Foundational QoL library — several plugins below depend on it, load early
  {
    'folke/snacks.nvim',
    lazy = false,
    priority = 1000,
    opts = {},
    -- Add some stuff from https://github.com/folke/snacks.nvim at some point
  },

  -- Syntax / filetype plugins
  { 'othree/yajs.vim',              ft = { 'javascript', 'javascriptreact' } },
  { 'HerringtonDarkholme/yats.vim', ft = { 'typescript', 'typescriptreact' } },
  { 'jparise/vim-graphql',          ft = { 'graphql' } },
  { 'hashivim/vim-terraform',       ft = { 'terraform', 'tf' } },
  {
    'elzr/vim-json',
    ft = 'json',
    init = function()
      -- init runs before load, which is when vim-json reads this variable
      vim.g.vim_json_syntax_conceal = 0
    end,
  },

  -- LSP / completion
  {
    'neoclide/coc.nvim',
    branch = 'release',
    config = function()
      vim.api.nvim_set_hl(0, 'CocUnderline', { bg = '#E5C07B', fg = 'black' })
      vim.g.coc_global_extensions = { 'coc-tsserver', 'coc-eslint', 'coc-json', 'coc-prettier', 'coc-css', 'coc-pyright', 'coc-vimlsp', 'coc-go', 'coc-terraform' }

      vim.api.nvim_create_autocmd('User', {
        pattern = 'CocJumpPlaceholder',
        command = "call CocActionAsync('showSignatureHelp')",
      })

      -- Exposed as a global so the VimScript expr mapping can call it via v:lua
      function _G.check_backspace()
        local col = vim.fn.col('.') - 1
        return col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') ~= nil
      end

      -- Kept as VimScript expr strings — coc#pum#* and coc#on_enter() return raw key sequences
      vim.api.nvim_set_keymap('i', '<TAB>',
        [[coc#pum#visible() ? coc#pum#next(1) : v:lua.check_backspace() ? "\<Tab>" : coc#refresh()]],
        { silent = true, expr = true, noremap = true })
      vim.api.nvim_set_keymap('i', '<S-TAB>',
        [[coc#pum#visible() ? coc#pum#prev(1) : "\<S-TAB>"]],
        { expr = true, noremap = true })
      vim.api.nvim_set_keymap('i', '<CR>',
        [[coc#pum#visible() ? coc#_select_confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"]],
        { silent = true, expr = true, noremap = true })

      vim.keymap.set('i', '<C-Space>', 'coc#refresh()', { silent = true, expr = true })

      vim.keymap.set('n', ']d', '<Plug>(coc-diagnostic-next)', { silent = true })
      vim.keymap.set('n', '[d', '<Plug>(coc-diagnostic-prev)', { silent = true })

      vim.keymap.set('n', 'gd', '<Plug>(coc-definition)', { silent = true })
      vim.keymap.set('n', 'gt', '<Plug>(coc-type-definition)', { silent = true })
      vim.keymap.set('n', 'gi', '<Plug>(coc-implementation)', { silent = true })
      vim.keymap.set('n', 'gr', '<Plug>(coc-references)', { silent = true })

      vim.keymap.set('n', '<C-j>', function()
        local ft = vim.bo.filetype
        if ft == 'vim' or ft == 'help' then
          vim.cmd('h ' .. vim.fn.expand('<cword>'))
        else
          vim.fn['CocActionAsync']('jumpDefinition')
        end
      end, { silent = true })

      vim.keymap.set({ 'n', 'v' }, '<C-t>', function()
        if vim.fn['CocAction']('hasProvider', 'hover') then
          vim.fn['CocActionAsync']('doHover')
        end
      end, { silent = true })

      vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
        if vim.bo.filetype == 'python' then
          vim.cmd('Black')
        else
          vim.fn['CocActionAsync']('format')
        end
      end)

      vim.keymap.set({ 'n', 'v' }, '<leader>n', '<Plug>(coc-rename)')
      vim.keymap.set({ 'n', 'v' }, '<leader>`', ':CocRestart<CR>')

      vim.api.nvim_create_autocmd('CursorHold', {
        command = "silent call CocActionAsync('highlight')",
      })
    end,
  },

  -- AI completion — not lazy-loaded since expr keymaps don't play well with lazy wrappers
  -- {
  --   'github/copilot.vim',
  --   config = function()
  --     vim.g.copilot_no_tab_map = false
  --     -- Kept as VimScript expr strings — copilot#Accept etc. return raw key sequences
  --     vim.api.nvim_set_keymap('i', '<C-l>', 'copilot#Accept("")', { silent = true, expr = true })
  --     vim.api.nvim_set_keymap('i', '<C-j>', 'copilot#Next()', { silent = true, expr = true })
  --     vim.api.nvim_set_keymap('i', '<C-k>', 'copilot#Previous()', { silent = true, expr = true })
  --     vim.api.nvim_set_keymap('i', '<C-h>', 'copilot#Dismiss()', { silent = true, expr = true })
  --   end,
  -- },

  -- Fuzzy finding — fzf/fzf.vim as deps of telescope
  {
    'nvim-telescope/telescope.nvim',
    branch = '0.1.x',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'junegunn/fzf',          build = function() vim.fn['fzf#install']() end },
      'junegunn/fzf.vim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      'fannheyward/telescope-coc.nvim',
    },
    keys = {
      { '<C-p>',     '<cmd>Telescope find_files<CR>', silent = true },
      { '<C-b>',     '<cmd>Telescope buffers<CR>',    silent = true },
      { '<C-s>',     '<cmd>Telescope live_grep<CR>',  silent = true },
      { '<leader>t', '<cmd>Telescope<CR>' },
    },
    config = function()
      require('telescope').setup {
        extensions = {
          fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = 'smart_case',
          },
        },
      }
      require('telescope').load_extension('fzf')
      require('telescope').load_extension('coc')
    end,
  },

  -- -- Remote development over SSHFS
  -- {
  --   'uhs-robert/sshfs.nvim',
  --   dependencies = { 'vim-airline/vim-airline-themes', "nvim-telescope/telescope.nvim" },
  --   opts = {
  --     connections = {
  --       ssh_configs = { -- which ssh configs to parse for hosts list
  --         "/Users/zac/.ssh/config",
  --         "/Users/zac/.ssh/codespaces",
  --         "/Users/zac/.ssh/codespace-remote",
  --       },
  --       -- NOTE: Can define ssh_configs similarly to include all configs in a folder
  --       -- ssh_configs = vim.split(vim.fn.globpath(vim.fn.expand "$HOME" .. "/.ssh/configs", "*"), "\n")
  --       sshfs_options = {
  --         reconnect = true,
  --         ConnectTimeout = 5,
  --         NoHostAuthenticationForLocalhost = "yes",
  --       },
  --     },
  --     ui = {
  --       local_picker = {
  --         preferred_picker = "snacks",  -- one of: "auto", "snacks", "fzf-lua", "mini", "telescope", "oil", "neo-tree", "nvim-tree", "yazi", "lf", "nnn", "ranger", "netrw"
  --         fallback_to_netrw = true,   -- fallback to netrw if no picker is available
  --         netrw_command = "Explore",  -- netrw command: "Explore", "Lexplore", "Sexplore", "Vexplore", "Texplore"
  --       },
  --       remote_picker = {
  --         preferred_picker = "snacks",  -- one of: "auto", "snacks", "fzf-lua", "telescope", "mini"
  --       },
  --     },
  --     lead_prefix = "<leader>m",      -- change keymap prefix (default: <leader>m)
  --     keymaps = {
  --       mount = "<leader>mm",         -- creates an ssh connection and mounts via sshfs
  --       unmount = "<leader>mu",       -- disconnects an ssh connection and unmounts via sshfs
  --       unmount_all = "<leader>mU",   -- disconnects all ssh connections and unmounts via sshfs
  --       explore = "<leader>me",       -- explore an sshfs mount using your native editor
  --       change_dir = "<leader>md",    -- change dir to mount
  --       command = "<leader>mo",       -- run command on mount
  --       config = "<leader>mc",        -- edit ssh config
  --       reload = "<leader>mr",        -- manually reload ssh config
  --       files = "<leader>mf",         -- browse files using chosen picker
  --       grep = "<leader>mg",          -- grep files using chosen picker
  --       terminal = "<leader>mt",      -- open ssh terminal session
  --     },
  --   },
  -- },

    -- Remote development over SSHFS
  {
    'nosduco/remote-sshfs.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim', 'nvim-lua/plenary.nvim' },
    opts = {
      connections = {
        ssh_configs = { -- which ssh configs to parse for hosts list
          "/Users/zac/.ssh/config",
          "/Users/zac/.ssh/codespaces",
          "/Users/zac/.ssh/codespace-remote",
        },
        ssh_known_hosts = "/Users/zac/.ssh/known_hosts",
        -- NOTE: Can define ssh_configs similarly to include all configs in a folder
        -- ssh_configs = vim.split(vim.fn.globpath(vim.fn.expand "$HOME" .. "/.ssh/configs", "*"), "\n")
        sshfs_args = { -- arguments to pass to the sshfs command
          "-o reconnect",
          "-o ConnectTimeout=5",
          "-o NoHostAuthenticationForLocalhost=yes"
        },
      },
      ui = { picker = "telescope" }
    },
    keys = {
      { '<leader>rc', function() require('remote-sshfs.api').connect() end,    desc = 'RemoteSSHFS connect' },
      { '<leader>rd', function() require('remote-sshfs.api').disconnect() end, desc = 'RemoteSSHFS disconnect' },
      { '<leader>re', function() require('remote-sshfs.api').edit() end,       desc = 'RemoteSSHFS edit config' },
    },
    config = function(_, opts)
      require('remote-sshfs').setup(opts)
      require('telescope').load_extension('remote-sshfs')
    end,
  },

  -- Statusline
  {
    'vim-airline/vim-airline',
    dependencies = { 'vim-airline/vim-airline-themes' },
    config = function()
      vim.g['airline#extensions#branch#enabled'] = 1
      vim.g['airline#extensions#branch#notexists'] = '✖'
      vim.g['airline#extensions#branch#symbol'] = ' '
      -- CustomBranchName must be a VimScript function; airline references it by name as a string
      vim.cmd([[
        function! CustomBranchName(name)
          return a:name . ' '
        endfunction
      ]])
      vim.g['airline#extensions#branch#format'] = 'CustomBranchName'
      vim.g['airline#extensions#hunks#enabled'] = 1
      vim.g['airline#extensions#hunks#non_zero_only'] = 1
      vim.g.airline_extensions = { 'branch', 'hunks', 'coc', 'tabline' }
      vim.g['airline#extensions#coc#enabled'] = 1
      vim.g['airline#extensions#coc#error_symbol'] = ' '
      vim.g['airline#extensions#coc#warning_symbol'] = ' '
      vim.g.airline_section_error = '%{airline#util#wrap(airline#extensions#coc#get_error(),0)}'
      vim.g.airline_section_warning = '%{airline#util#wrap(airline#extensions#coc#get_warning(),0)}'
      vim.g['airline#extensions#tabline#enabled'] = 1
      vim.g['airline#extensions#tabline#show_buffers'] = 1
      vim.g['airline#extensions#tabline#show_splits'] = 1
      vim.g['airline#extensions#tabline#buffer_nr_show'] = 0
      vim.g['airline#extensions#tabline#formatter'] = 'unique_tail'
      vim.g['airline#extensions#tabline#buffer_idx_mode'] = 1
      vim.g['airline#extensions#tabline#show_tab_nr'] = 1
      vim.g['airline#extensions#tabline#tab_nr_type'] = 1
      vim.g['airline#extensions#tabline#show_tab_type'] = 0
      vim.g.airline_theme = 'onedark'
      vim.g.airline_powerline_fonts = 1
      vim.keymap.set('n', '<leader>1', '<Plug>AirlineSelectTab1', { remap = true })
      vim.keymap.set('n', '<leader>2', '<Plug>AirlineSelectTab2', { remap = true })
      vim.keymap.set('n', '<leader>3', '<Plug>AirlineSelectTab3', { remap = true })
      vim.keymap.set('n', '<leader>4', '<Plug>AirlineSelectTab4', { remap = true })
      vim.keymap.set('n', '<leader>5', '<Plug>AirlineSelectTab5', { remap = true })
      vim.keymap.set('n', '<leader>6', '<Plug>AirlineSelectTab6', { remap = true })
      vim.keymap.set('n', '<leader>7', '<Plug>AirlineSelectTab7', { remap = true })
      vim.keymap.set('n', '<leader>8', '<Plug>AirlineSelectTab8', { remap = true })
      vim.keymap.set('n', '<leader>9', '<Plug>AirlineSelectTab9', { remap = true })
      vim.keymap.set('n', '<leader>0', '<Plug>AirlineSelectTab0', { remap = true })
      vim.keymap.set('n', '<leader>[', '<Plug>AirlineSelectPrevTab', { remap = true })
      vim.keymap.set('n', '<leader>]', '<Plug>AirlineSelectNextTab', { remap = true })
    end,
  },

  -- File tree
  -- devicons is standalone (not just a NERDTree dep) so airline/startify get the integration too
  {
    'ryanoasis/vim-devicons',
    config = function()
      vim.g.webdevicons_enable = 1
      vim.g.webdevicons_enable_nerdtree = 1
      vim.g.webdevicons_enable_airline_tabline = 1
      vim.g.webdevicons_enable_airline_statusline = 1
      vim.g.webdevicons_enable_startify = 1
      vim.g.WebDevIconsUnicodeDecorateFileNodes = 1
      vim.g.WebDevIconsUnicodeGlyphDoubleWidth = 1
      vim.g.WebDevIconsNerdTreeAfterGlyphPadding = '  '
      vim.g.WebDevIconsNerdTreeGitPluginForceVAlign = 1
      vim.g.WebDevIconsUnicodeDecorateFolderNodes = 1
      vim.g.DevIconsEnableFoldersOpenClose = 1
      vim.g.DevIconsEnableFolderPatternMatching = 1
      vim.g.DevIconsEnableFolderExtensionPatternMatching = 1
      vim.g.WebDevIconsUnicodeDecorateFolderNodesExactMatches = 1
    end,
  },
  {
    'scrooloose/nerdtree',
    cmd = 'NERDTreeToggle',
    keys = { { '<C-n>', ':NERDTreeToggle<CR>' } },
    config = function()
      vim.api.nvim_create_autocmd('StdinReadPre', {
        callback = function() vim.g.std_in = 1 end,
      })
      -- b:NERDTree.isTabTree() is a VimScript dict method call, kept as a command string
      vim.api.nvim_create_autocmd('BufEnter', {
        command = 'if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | endif',
      })
      vim.g.NERDTreeQuitOnOpen = 1
      vim.g.NERDTreeMinimalUI = 1
      vim.g.NERDTreeIgnore = {
        '^\\.DS_Store$',
        '^node_modules$[[dir]]',
        '^tags$',
        '\\.git$[[dir]]',
        '\\.idea$[[dir]]',
        '\\.sass-cache$',
      }
      vim.g.NERDTreeStatusline = ''
    end,
  },

  -- Editing utilities
  'tpope/vim-commentary',
  'tpope/vim-fugitive',
  'tpope/vim-surround',
  'airblade/vim-gitgutter',
  { 'blueyed/vim-diminactive' },
  { 'mhinz/vim-startify' },
  { 'myusuf3/numbers.vim' },

  {
    'luochen1990/rainbow',
    config = function()
      vim.g.rainbow_active = 1
    end,
  },

  {
    'qpkorr/vim-bufkill',
    lazy = false,
    keys = { { 'gq', ':BD<CR>' } },
  },

  {
      'windwp/nvim-autopairs',
      event = "InsertEnter",
      config = true
      -- use opts = {} for passing setup options
      -- this is equivalent to setup({}) function
  },

  {
    'Yggdroot/indentLine',
    cmd = 'IndentLinesToggle',
    keys = { { '<leader>l', ':IndentLinesToggle<CR>' } },
    config = function()
      vim.g.indentLine_enabled = 0
      vim.g.indentLine_char = '|'
      vim.g.indentLine_color_term = 236
      vim.g.indentLine_color_gui = '#272A33'
    end,
  },

  {
    'bkad/CamelCaseMotion',
    keys = {
      { '<leader>b',  '<Plug>CamelCaseMotion_b',  mode = { 'n', 'v', 'o' }, silent = true, remap = true },
      { '<leader>e',  '<Plug>CamelCaseMotion_e',  mode = { 'n', 'v', 'o' }, silent = true, remap = true },
      { '<leader>ge', '<Plug>CamelCaseMotion_ge', mode = { 'n', 'v', 'o' }, silent = true, remap = true },
    },
  },

  {
    'simnalamburt/vim-mundo',
    keys = { { '<leader>u', ':MundoToggle<CR>' } },
  },

  -- Python
  {
    'psf/black',
    branch = 'stable',
    ft = 'python',
  },

  -- Go — coc-go owns LSP/completion/formatting, so go.nvim's native-LSP features are off
  {
    'ray-x/go.nvim',
    dependencies = { 'ray-x/guihua.lua' },
    ft = { 'go', 'gomod' },
    event = { 'CmdlineEnter' },
    build = ':lua require("go.install").update_all_sync()',
    opts = {
      lsp_cfg = false,
      lsp_keymaps = false,
      lsp_codelens = false,
      lsp_inlay_hints = { enable = false },
      dap_debug = false,
    },
    config = function(_, opts)
      require('go').setup(opts)
    end,
  },

  -- vnenv-selector integration
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = {
      { "nvim-telescope/telescope.nvim", version = "*", dependencies = { "nvim-lua/plenary.nvim" } }, -- optional: you can also use fzf-lua, snacks, mini-pick instead.
    },
    ft = "python", -- Load when opening Python files
    keys = { { ",v", "<cmd>VenvSelect<cr>" } }, -- Open picker on keymap
    opts = {
      options = {}, -- plugin-wide options
      search = {}   -- custom search definitions
    },
  },

  -- Treesitter
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    config = function()
      -- The rewrite automatically handles core modules like syntax highlighting.
      -- You no longer need a massive configs.setup block.
    end
  },

  -- Claude Code integration
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    config = true,
    -- `cmd` lets lazy.nvim create command stubs that load the plugin on first use,
    -- so `:ClaudeCode` and friends work on a fresh start. Without it, a keys-only
    -- spec defers loading until a <leader>a* mapping is pressed and the commands
    -- would not exist yet.
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    keys = {
      { "<leader>a", nil, desc = "AI/Claude Code" },
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      -- Diff management
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    },
  },
  -- Shared dependencies
  { 'nvim-lua/plenary.nvim', lazy = true },
  { 'MunifTanjim/nui.nvim',  lazy = true },
})
