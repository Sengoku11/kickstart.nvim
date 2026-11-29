return {
  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      ---@type false | "classic" | "modern" | "helix"
      preset = 'classic',
      -- delay between pressing a key and opening which-key (milliseconds)
      -- this setting is independent of vim.o.timeoutlen
      delay = 0,
      icons = {
        -- set icon mappings to true if you have a Nerd Font
        mappings = vim.g.have_nerd_font,
        -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
        -- default which-key.nvim defined Nerd Font icons, otherwise define a string table
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- Document existing keychains
      spec = {
        { '<leader>s', group = 'search' },
        { '<leader>t', group = 'toggle' },
        { '<leader>h', group = 'hunk',    mode = { 'n', 'v' } },
        { '<leader>o', group = 'open',    mode = { 'n', 'v' } },
        { '<leader>c',  group = 'code',    mode = { 'n', 'x' } },
        { '<leader>g',  group = 'git',     mode = { 'n', 'v' } },
        { '<leader>gh', group = 'github' },
        { '<leader>f', group = 'find',    mode = { 'n', 'v' } },
        { '<leader>x', group = 'trouble', mode = { 'n', 'v' } },
        { '<leader>d', group = 'debug',   mode = { 'n', 'v' } },
        { '<leader>b', group = 'buffers', mode = { 'n', 'v' } },
      },
    },
  },
}
