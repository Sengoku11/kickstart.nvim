return {
  {
    'tpope/vim-fugitive',
    event = 'VeryLazy',
    cmd = {
      'G',
      'Git',
      'GBrowse',
      'Gdiffsplit',
      'Gvdiffsplit',
      'Ghdiffsplit',
      'GMove',
      'GRename',
      'GDelete',
      'GRemove',
      'GUnlink',
      'Gclog',
      'Gllog',
      'Gedit',
      'Gsplit',
      'Gvsplit',
      'Gtabedit',
      'Gread',
      'Gwrite',
      'Gwq',
    },
    keys = {
      { '<leader>gg', ':Git<CR>',     desc = 'Git Fugitive',            silent = true },
      { '<leader>gp', ':GBrowse<CR>', desc = 'Open Git Page in Browser' },
    },
    dependencies = {
      'tpope/vim-rhubarb',             -- GitHub GBrowse
      'shumphrey/fugitive-gitlab.vim', -- GitLab GBrowse
    },
  },

  -- A nicer gitblame for statuscolumn (Jetbrains style).
  -- BUG: Conflicting with snacks-picker, toggle-off when using
  {
    'Yu-Leo/blame-column.nvim',
    opts = {}, -- for default options. Refer to the configuration section for custom setup.
    cmd = 'BlameColumnToggle',
    -- stylua: ignore
    keys = {
      { '<leader>bb', mode = { 'n', 'x' }, function() require('blame-column').toggle() end, desc = 'Git: toggle blame' },
    },
  },

  {
    'Sengoku11/commitpad.nvim',
    branch = 'dev',
    dependencies = { 'MunifTanjim/nui.nvim' },
    cmd = { 'CommitPad' },
    keys = {
      { '<leader>gc',  '<cmd>CommitPad<cr>',      desc = 'CommitPad' },
      { '<leader>gac', '<cmd>CommitPadAmend<cr>', desc = 'CommitPadAmend' },
    },
    opts = {
      footer = true,
      stage_files = true, -- Display staged files in UI
      hints = {
        controls = true,  -- Display control hints in the popup border
        titles = false,   -- Display annotations in popup titles
      },
      mappings = {
        commit = '<leader><CR>',
        commit_and_push = '<leader>gp',
        clear_or_reset = '<C-l>',
        jump_to_status = '<leader>l',
        jump_to_input = '<leader>h',
      },
    },
  },

  -- Adds git related signs to the gutter, as well as utilities for managing changes
  {
    'lewis6991/gitsigns.nvim',
    event = 'VeryLazy',
    opts = {
      -- attach_to_untracked = true,
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { desc = 'Jump to next git change' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { desc = 'Jump to previous git change' })

        BA.util.git.map_cross_file_nav(bufnr)

        -- Actions
        -- visual mode
        map('x', '<leader>hs', function()
          gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git stage hunk' })
        map('x', '<leader>hr', function()
          gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git reset hunk' })
        -- normal mode
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'Stage Hunk' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'Reset Hunk' })
        map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'Stage Buffer' })
        map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'Reset Buffer' })
        map('n', '<leader>hh', gitsigns.preview_hunk, { desc = 'Hunk Hovered' })
        map('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = 'Hunk Inline' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'Blame Line' })
        map('n', '<leader>hB', BA.util.git.diff_with_blame_commit, { desc = 'Diff with blame commit (parent → commit)' })
        map('n', '<leader>hd', gitsigns.diffthis, { desc = 'Diff against Index' })
        -- stylua: ignore
        map('n', '<leader>gd', function() gitsigns.diffthis '@' end, { desc = 'Diff against last commit' })
        -- Toggles
        map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = 'Toggle Git Blame' })
        map('n', '<leader>tw', gitsigns.toggle_word_diff, { desc = 'Toggle Git Word' })
      end,
    },
  },
}
