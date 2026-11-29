return {
  {
    'smjonas/inc-rename.nvim',
    event = 'VeryLazy',
    enabled = true,
    cmd = 'IncRename',
    keys = {
      { '<leader>rn', ':IncRename ', desc = 'Rename' },
    },
    opts = {},
  },
}
