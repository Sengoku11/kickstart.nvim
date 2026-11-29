return {
  {
    'Sengoku11/plantuml.nvim',
    keys = {
      { '<leader>pl', '<cmd>PlantumlRenderAscii<cr>', desc = 'Render UML Ascii' },
      { '<leader>pu', '<cmd>PlantumlRenderUtxt<cr>',  desc = 'Render UML Unicode' },
      { '<leader>pi', '<cmd>PlantumlRenderImg<cr>',   desc = 'Render UML Image' },
    },
    cmd = { 'PlantumlRenderAscii', 'PlantumlRenderUtxt', 'PlantumlRenderImg' },
    ft = { 'plantuml', 'puml', 'uml', 'markdown' },
    opts = {
      open = 'right',
      window = {
        right_width_pct = 0.8,   -- ratio 0.0..1.0 (0.0 means no forced sizing)
        bottom_height_pct = 0.0, -- ratio 0.0..1.0 (0.0 means no forced sizing)
      },
    },
  },
  {
    'aklt/plantuml-syntax',
    ft = { 'plantuml', 'puml', 'uml' },
    init = function()
      vim.filetype.add {
        extension = {
          pu = 'plantuml',
          uml = 'plantuml',
          plantuml = 'plantuml',
          puml = 'plantuml',
          iuml = 'plantuml',
        },
        pattern = {
          ['.*'] = {
            function(_, bufnr)
              local first_line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ''
              if first_line:match '@startuml%f[%W]' then
                return 'plantuml'
              end
            end,
            { priority = -math.huge },
          },
        },
      }
    end,
  },
}
