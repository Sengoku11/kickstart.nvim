---@module 'snacks'

return {
  {
    'akinsho/bufferline.nvim',
    event = 'VeryLazy',
    keys = {
      { '<leader>bp', '<Cmd>BufferLineTogglePin<CR>', desc = 'Toggle Pin' },
      { '<leader>bP', '<Cmd>BufferLineGroupClose ungrouped<CR>', desc = 'Delete Non-Pinned Buffers' },
      { '<leader>br', '<Cmd>BufferLineCloseRight<CR>', desc = 'Delete Buffers to the Right' },
      { '<leader>bl', '<Cmd>BufferLineCloseLeft<CR>', desc = 'Delete Buffers to the Left' },
      { '<leader>bi', function() Snacks.bufdelete.invisible() end, desc = 'Delete Invisible Buffers' },
      { '<leader>bj', '<Cmd>BufferLinePick<CR>', desc = 'Pick Buffer' },
      { 'dQ', '<Cmd>BufferLineCloseOthers<CR>', desc = 'Delete Other Buffers' },
      { '<S-h>',      '<cmd>BufferLineCyclePrev<cr>',            desc = 'Prev Buffer' },
      { '<S-l>',      '<cmd>BufferLineCycleNext<cr>',            desc = 'Next Buffer' },
      { '[b',         '<cmd>BufferLineCyclePrev<cr>',            desc = 'Prev Buffer' },
      { ']b',         '<cmd>BufferLineCycleNext<cr>',            desc = 'Next Buffer' },
      { '[B',         '<cmd>BufferLineMovePrev<cr>',             desc = 'Move buffer prev' },
      { ']B',         '<cmd>BufferLineMoveNext<cr>',             desc = 'Move buffer next' },
    },
    opts = {
      options = {
        -- stylua: ignore
        close_command = function(n) Snacks.bufdelete(n) end,
        -- stylua: ignore
        right_mouse_command = function(n) Snacks.bufdelete(n) end,
        diagnostics = 'nvim_lsp',
        always_show_bufferline = false,
        diagnostics_indicator = function(_, _, diag)
          local icons = BA.config.icons.diagnostics
          local ret = (diag.error and icons.Error .. diag.error .. ' ' or '') ..
              (diag.warning and icons.Warn .. diag.warning or '')
          return vim.trim(ret)
        end,
        buffer_close_icon = BA.config.icons.bufferline.buffer_close_icon,
        modified_icon = BA.config.icons.bufferline.modified_icon,
        close_icon = BA.config.icons.bufferline.close_icon,
        left_trunc_marker = BA.config.icons.bufferline.left_trunc_marker,
        right_trunc_marker = BA.config.icons.bufferline.right_trunc_marker,
        indicator = {
          icon = '┃', -- this should be omitted if indicator style is not 'icon'
          style = 'icon', -- 'icon' | 'underline' | 'none',
        },
        hover = {
          enabled = true,
          delay = 100,
          reveal = { 'close' },
        },
        separator_style = { '', '' }, -- "slant" | "slope" | "thick" | "thin" | { 'any', 'any' },
        offsets = {
          {
            filetype = 'neo-tree',
            text = 'Neo-tree',
            highlight = 'Directory',
            text_align = 'left',
          },
          {
            filetype = 'snacks_layout_box',
          },
        },
        -----@param opts bufferline.IconFetcherOpts
        -- get_element_icon = function(opts)
        --   return BA.config.icons.ft[opts.filetype]
        -- end,
      },
    },
    config = function(_, opts)
      require('bufferline').setup(opts)
      -- Fix bufferline when restoring a session
      vim.api.nvim_create_autocmd({ 'BufAdd', 'BufDelete' }, {
        callback = function()
          vim.schedule(function()
            pcall(nvim_bufferline)
          end)
        end,
      })
    end,
  },
}
