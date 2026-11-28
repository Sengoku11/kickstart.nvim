---@module 'snacks'
local function focus_terminal()
  local term = Snacks.terminal.focus(nil, { win = { enter = true } })

  vim.schedule(function()
    if term and term.win and vim.api.nvim_win_is_valid(term.win) then
      vim.api.nvim_set_current_win(term.win)
    end
    if vim.bo.buftype == 'terminal' then
      vim.cmd.startinsert { bang = true }
    end
  end)
end

return {
  {
    'folke/snacks.nvim',
    event = 'VeryLazy',
    ---@type snacks.Config
    opts = {
      terminal = {
        win = {
          enter = true,
          keys = {
            term_normal = false,
            interrupt = {
              '<C-c>',
              function(term)
                if vim.api.nvim_get_mode().mode ~= 'nt' then
                  vim.cmd.normal { '\27', bang = true }
                end
                local job = term.buf and vim.api.nvim_buf_is_valid(term.buf) and vim.b[term.buf].terminal_job_id
                if not job or vim.fn.jobwait({ job }, 0)[1] ~= -1 then
                  return
                end
                vim.cmd.startinsert { bang = true }
                -- Send the interrupt directly once the mapping returns to terminal input.
                vim.schedule(function()
                  pcall(vim.api.nvim_chan_send, job, '\3')
                end)
              end,
              mode = { 'n', 'x' },
              desc = 'Interrupt terminal process',
            },
          },
        },
      },
    },
    keys = {
      -- stylua: ignore
      { '<leader>tt', focus_terminal, desc = "Terminal (cwd)" },
    },
  },
}
