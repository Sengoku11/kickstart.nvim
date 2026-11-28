local function terminal_commands(pids)
  local processes, groups, parents = {}, {}, {}
  if vim.fn.has('unix') == 1 and vim.fn.executable('ps') == 1 then
    for _, line in ipairs(vim.fn.systemlist { 'ps', '-ww', '-eo', 'pid=,ppid=,pgid=,tpgid=,args=' }) do
      local pid, parent, group, foreground, command = line:match('^%s*(%d+)%s+(%d+)%s+(%d+)%s+(-?%d+)%s+(.+)$')
      if pid then
        processes[pid] = { group = group, foreground = foreground, command = command }
        parents[parent] = parents[parent] or command
        if pid == group or not groups[group] then
          groups[group] = command
        end
      end
    end
  end
  local commands = {}
  local shells = { 'ash', 'bash', 'csh', 'dash', 'fish', 'ksh', 'sh', 'tcsh', 'zsh' }
  for _, pid in ipairs(pids) do
    local id = tostring(pid)
    local process = processes[id]
    local command = process and (groups[process.foreground] or process.command) or ('Terminal (PID %d)'):format(pid)
    local shell = process and process.command:match('^%S+$') and vim.fs.basename(process.command):gsub('^-', '')
    if shell and vim.tbl_contains(shells, shell) and process.foreground == process.group then
      command = parents[id]
    end
    if command then
      commands[#commands + 1] = '  ' .. vim.fn.strtrans(command)
    end
  end
  return commands
end

vim.keymap.set('n', '<leader>qa', function()
  local pids = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local job = vim.bo[buf].buftype == 'terminal' and vim.b[buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
      pids[#pids + 1] = vim.fn.jobpid(job)
    end
  end
  if #pids == 0 then
    vim.cmd.wqall()
    return
  end
  local commands = terminal_commands(pids)
  if #commands > 0 then
    local prompt = 'Running terminal processes:\n' .. table.concat(commands, '\n') .. '\nQuit Neovim?'
    if vim.fn.confirm(prompt, '&Quit\n&Cancel', 2) ~= 1 then
      return
    end
  end

  vim.cmd.wall { mods = { silent = true } }
  for _, info in ipairs(vim.fn.getbufinfo { bufmodified = 1 }) do
    local buftype = vim.bo[info.bufnr].buftype
    if buftype == '' or buftype == 'acwrite' then
      vim.notify('Some buffers could not be saved.', vim.log.levels.WARN)
      return
    end
  end
  -- Quit from the editor window when a Snacks terminal has focus.
  if vim.bo.buftype == 'terminal' then
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(win).relative == '' and vim.bo[vim.api.nvim_win_get_buf(win)].buftype ~= 'terminal' then
        vim.api.nvim_set_current_win(win)
        break
      end
    end
  end
  vim.cmd.qall { bang = true }
end, { desc = 'Save all and quit', silent = true })
