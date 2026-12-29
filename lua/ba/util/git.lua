---@class BA.util.git
local M = {}

local aug = vim.api.nvim_create_augroup('GitQuit', { clear = true })

-- Close Fugitive / git buffers with `q`
vim.api.nvim_create_autocmd('FileType', {
  group = aug,
  pattern = { 'git', 'fugitive', 'fugitiveblame' },
  callback = function(ev)
    local fugitive_win = vim.api.nvim_get_current_win()

    vim.keymap.set('n', 'q', function()
      if vim.fn.winnr '#' > 0 then
        vim.cmd 'wincmd p'
        if vim.api.nvim_win_is_valid(fugitive_win) then
          pcall(vim.api.nvim_win_close, fugitive_win, true)
        end
      elseif #vim.fn.getbufinfo { buflisted = 1 } <= 1 then
        vim.cmd 'quit'
      else
        vim.cmd 'bdelete'
      end
    end, { buffer = ev.buf, silent = true, desc = 'Quit Fugitive buffer' })
  end,
})

-- Quit gitsigns diff window with `q`
vim.api.nvim_create_autocmd('OptionSet', {
  group = aug,
  pattern = 'diff',
  callback = function(e)
    vim.keymap.set('n', 'q', function()
      local has_diff = vim.wo.diff
      local target_win
      if not has_diff then
        return 'q'
      end
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(win)
        local name = vim.api.nvim_buf_get_name(buf)
        if type(name) == 'string' and name:match '^gitsigns://' then
          target_win = win
          break
        end
      end
      if target_win then
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(target_win) then
            pcall(vim.api.nvim_win_close, target_win, true)
          end
        end)
        return ''
      end
      return 'q'
    end, { expr = true, silent = true, buffer = e.buf })
  end,
})

local function set_unique_buf_name(buf, base_name)
  if not pcall(vim.api.nvim_buf_set_name, buf, base_name) then
    pcall(vim.api.nvim_buf_set_name, buf, ('%s [%d]'):format(base_name, buf))
  end
end

-- Diff current line's blame commit vs its parent for THIS file only,
-- handling root commits and renames inside that commit, in its own tabpage.
function M.diff_with_blame_commit()
  local orig_buf = vim.api.nvim_get_current_buf()
  local orig_win = vim.api.nvim_get_current_win()
  local file_abs = vim.api.nvim_buf_get_name(orig_buf)
  if file_abs == '' then
    vim.notify('No file name', vim.log.levels.WARN)
    return
  end

  local file_dir = vim.fs.dirname(file_abs)
  local lnum = vim.api.nvim_win_get_cursor(0)[1]

  -- Blame the exact line; we also want the 'filename' header for the path-at-commit.
  local blame = vim.fn.systemlist { 'git', '-C', file_dir, 'blame', '--porcelain', '-L', lnum .. ',' .. lnum, '--', file_abs }
  if vim.v.shell_error ~= 0 or #blame == 0 then
    vim.notify('git blame failed', vim.log.levels.ERROR)
    return
  end

  -- 1st line: "<sha1> <orig_lineno> <lineno> <num_lines>"
  local sha = blame[1]:match '^([0-9a-f]+) '
  if not sha or sha == string.rep('0', 40) then
    vim.notify('Line not yet committed', vim.log.levels.INFO)
    return
  end

  -- Extract the 'filename' header from blame (path as it exists in that commit)
  local path_at_commit
  for _, line in ipairs(blame) do
    local v = line:match '^filename%s+(.+)$'
    if v then
      path_at_commit = v
      break
    end
  end
  if not path_at_commit then
    path_at_commit = vim.fn.fnamemodify(file_abs, ':.')
  end

  -- Resolve parent (first parent is fine to use for line-introducing commits)
  vim.fn.system { 'git', '-C', file_dir, 'rev-parse', '-q', '--verify', sha .. '^' }
  local has_parent = (vim.v.shell_error == 0)
  local parent = has_parent and (sha .. '^') or '4b825dc642cb6eb9a060e54bf8d69288fbee4904' -- empty tree

  -- If the commit renamed this file, use the old path on the parent side.
  local ns = vim.fn.systemlist { 'git', '-C', file_dir, 'diff-tree', '--no-commit-id', '--name-status', '-r', sha }
  local parent_path = path_at_commit
  if vim.v.shell_error == 0 then
    for _, l in ipairs(ns) do
      local status, oldp, newp = l:match '^(R%d+)%s+([^\t]+)%s+([^\t]+)$'
      if status and newp == path_at_commit then
        parent_path = oldp
        break
      end
    end
  end

  -- Fetch blobs for parent and commit
  local left = vim.fn.systemlist { 'git', '-C', file_dir, 'show', parent .. ':' .. parent_path }
  local left_ok = (vim.v.shell_error == 0)
  local right = vim.fn.systemlist { 'git', '-C', file_dir, 'show', sha .. ':' .. path_at_commit }
  local right_ok = (vim.v.shell_error == 0)

  if not left_ok then
    left = {}
  end
  if not right_ok then
    vim.notify('Could not read file from commit ' .. sha:sub(1, 12), vim.log.levels.ERROR)
    return
  end

  local ft = vim.bo.filetype

  -- Open in a fresh tab so closing returns you to exactly where you were.
  vim.cmd 'tab split'

  -- Left buffer (parent)
  local buf_left = vim.api.nvim_create_buf(false, true)
  set_unique_buf_name(buf_left,
    ('%s (parent:%s)'):format(vim.fn.fnamemodify(path_at_commit, ':t'), has_parent and parent or 'empty-tree'))
  vim.api.nvim_buf_set_lines(buf_left, 0, -1, false, left)
  vim.bo[buf_left].buftype = 'nofile'
  vim.bo[buf_left].bufhidden = 'wipe'
  vim.bo[buf_left].buflisted = false
  vim.bo[buf_left].modifiable = false
  vim.bo[buf_left].filetype = ft
  vim.b[buf_left].__blame_diff_scratch = true

  -- Right buffer (commit)
  local buf_right = vim.api.nvim_create_buf(false, true)
  set_unique_buf_name(buf_right, ('%s (%s)'):format(vim.fn.fnamemodify(path_at_commit, ':t'), sha:sub(1, 12)))
  vim.api.nvim_buf_set_lines(buf_right, 0, -1, false, right)
  vim.bo[buf_right].buftype = 'nofile'
  vim.bo[buf_right].bufhidden = 'wipe'
  vim.bo[buf_right].buflisted = false
  vim.bo[buf_right].modifiable = false
  vim.bo[buf_right].filetype = ft
  vim.b[buf_right].__blame_diff_scratch = true

  -- Display diff: left | right inside the tab
  vim.cmd 'vsplit'
  local win_right = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win_right, buf_right)
  vim.cmd 'wincmd h'
  local win_left = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win_left, buf_left)

  -- Turn on diff mode
  vim.bo[buf_left].modifiable = true
  vim.cmd 'diffthis'
  vim.bo[buf_left].modifiable = false
  vim.api.nvim_set_current_win(win_right)
  vim.bo[buf_right].modifiable = true
  vim.cmd 'diffthis'
  vim.bo[buf_right].modifiable = false
  vim.api.nvim_set_current_win(win_right)

  -- Local 'q' in this tab closes the whole tab (clean exit back to your work)
  local function map_q(buf)
    vim.keymap.set('n', 'q', function()
      pcall(vim.api.nvim_command, 'diffoff!')
      -- wipe scratch buffers
      if vim.api.nvim_buf_is_valid(buf_left) then
        pcall(vim.api.nvim_buf_delete, buf_left, { force = true })
      end
      if vim.api.nvim_buf_is_valid(buf_right) then
        pcall(vim.api.nvim_buf_delete, buf_right, { force = true })
      end

      -- If we have multiple tabs, close this tab; otherwise just restore view.
      if vim.fn.tabpagenr '$' > 1 then
        pcall(vim.api.nvim_command, 'tabclose')
      else
        -- close windows if they still exist
        if vim.api.nvim_win_is_valid(win_left) then
          pcall(vim.api.nvim_win_close, win_left, true)
        end
        if vim.api.nvim_win_is_valid(win_right) then
          pcall(vim.api.nvim_win_close, win_right, true)
        end
        -- go back to your original buffer/window if still valid
        if vim.api.nvim_win_is_valid(orig_win) then
          pcall(vim.api.nvim_set_current_win, orig_win)
        end
        if vim.api.nvim_buf_is_valid(orig_buf) then
          pcall(vim.api.nvim_set_current_buf, orig_buf)
        end
      end
    end, { buffer = buf, nowait = true, silent = true, desc = 'Quit Diff (safe)' })
  end

  map_q(buf_left)
  map_q(buf_right)

  vim.notify(string.format('Diffing %s^ (%s) → %s (%s)', sha:sub(1, 12), parent_path, sha:sub(1, 12), path_at_commit),
    vim.log.levels.INFO)
end

---@param dir string
---@return string|nil
local function git_toplevel(dir)
  if not dir or dir == '' then
    return nil
  end
  local out = vim.fn.systemlist { 'git', '-C', dir, 'rev-parse', '--show-toplevel' }
  if vim.v.shell_error ~= 0 or not out[1] or out[1] == '' then
    return nil
  end
  return vim.fs.normalize(out[1])
end

---@param bufnr number
---@param direction 'next'|'prev'
---@return boolean
local function has_in_buffer_hunk(bufnr, direction)
  local ok_gs, gitsigns = pcall(require, 'gitsigns')
  if not ok_gs or type(gitsigns.get_hunks) ~= 'function' then
    return false
  end
  local hunks = gitsigns.get_hunks(bufnr)
  if not hunks or #hunks == 0 then
    return false
  end

  local cur_line = vim.api.nvim_win_get_cursor(0)[1]
  local line_count = vim.api.nvim_buf_line_count(bufnr)

  local ok_hunks, Hunks = pcall(require, 'gitsigns.hunks')
  if ok_hunks and type(Hunks.find_nearest_hunk) == 'function' then
    local ok_find, idx = pcall(Hunks.find_nearest_hunk, cur_line, hunks, direction, false, line_count)
    if ok_find then
      return idx ~= nil
    end
  end

  for _, h in ipairs(hunks) do
    local start_line = math.max(1, math.min(h.added.start, line_count))
    local end_line = h.added.count > 0 and math.min(h.added.start + h.added.count - 1, line_count) or start_line
    if direction == 'next' and start_line > cur_line then
      return true
    elseif direction == 'prev' and end_line < cur_line then
      return true
    end
  end
  return false
end

---@param root string
---@return string[]
local function collect_changed_files(root)
  local seen = {}
  local files = {}

  local function add(path)
    if type(path) ~= 'string' or path == '' then
      return
    end
    local norm = vim.fs.normalize(path)
    if not seen[norm] and vim.fn.filereadable(norm) == 1 then
      seen[norm] = true
      files[#files + 1] = norm
    end
  end

  -- 1. Unstaged working-tree changes on disk (excluding deleted files).
  local diff_res = vim.system({ 'git', '-C', root, 'diff', '--name-only', '-z', '--diff-filter=d' }, { text = false })
      :wait()
  if diff_res.code == 0 and type(diff_res.stdout) == 'string' and diff_res.stdout ~= '' then
    for _, rel in ipairs(vim.split(diff_res.stdout, '\0', { plain = true, trimempty = true })) do
      add(root .. '/' .. rel)
    end
  end

  -- 2. Loaded buffers inside this repo with unsaved gitsigns hunks.
  local ok_gs, gitsigns = pcall(require, 'gitsigns')
  if ok_gs and type(gitsigns.get_hunks) == 'function' then
    local root_prefix = root .. '/'
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == '' then
        local name = vim.api.nvim_buf_get_name(buf)
        if name ~= '' then
          local norm = vim.fs.normalize(name)
          if norm:sub(1, #root_prefix) == root_prefix then
            local ok_h, hunks = pcall(gitsigns.get_hunks, buf)
            if ok_h and hunks and #hunks > 0 then
              add(norm)
            end
          end
        end
      end
    end
  end

  table.sort(files)
  return files
end

---@param root string
---@param file string
---@param direction 'next'|'prev'
---@return number|nil
local function find_target_hunk_line(root, file, direction)
  local ok_gs, gitsigns = pcall(require, 'gitsigns')
  if ok_gs and type(gitsigns.get_hunks) == 'function' then
    local existing = vim.fn.bufnr(file)
    if existing ~= -1 and vim.api.nvim_buf_is_loaded(existing) then
      local ok_h, hunks = pcall(gitsigns.get_hunks, existing)
      if ok_h and hunks and #hunks > 0 then
        local hunk = direction == 'next' and hunks[1] or hunks[#hunks]
        local line = direction == 'next' and hunk.added.start or (hunk.vend or hunk.added.start)
        return math.max(1, line)
      end
    end
  end

  local diff_lines = vim.fn.systemlist { 'git', '-C', root, 'diff', '-U0', '--no-color', '--', file }
  if vim.v.shell_error ~= 0 or #diff_lines == 0 then
    return nil
  end

  local starts = {}
  for _, line in ipairs(diff_lines) do
    local plus_start, plus_count = line:match '^@@ %-%d+,?%d* %+(%d+),?(%d*) @@'
    if plus_start then
      local s = tonumber(plus_start) or 1
      local c = tonumber(plus_count) or 1
      local target = direction == 'next' and s or (c > 0 and (s + c - 1) or s)
      starts[#starts + 1] = math.max(1, target)
    end
  end

  if #starts == 0 then
    return nil
  end
  return direction == 'next' and starts[1] or starts[#starts]
end

---@return number
local function target_editor_window()
  local cur = vim.api.nvim_get_current_win()
  local cur_cfg = vim.api.nvim_win_get_config(cur)
  local cur_bt = vim.bo[vim.api.nvim_win_get_buf(cur)].buftype
  if cur_cfg.relative == '' and cur_bt == '' then
    return cur
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local cfg = vim.api.nvim_win_get_config(win)
    local bt = vim.bo[vim.api.nvim_win_get_buf(win)].buftype
    if cfg.relative == '' and bt == '' then
      return win
    end
  end
  return cur
end

local preview_restore_group = vim.api.nvim_create_augroup('GitCrossFilePreviewRestore', { clear = true })

---@param bufnr number
---@return 'popup'|'inline'|nil
local function active_hunk_preview_mode(bufnr)
  local ok_popup, Popup = pcall(require, 'gitsigns.popup')
  if ok_popup and type(Popup.is_open) == 'function' and Popup.is_open 'hunk' ~= nil then
    return 'popup'
  end
  local ok_preview, Preview = pcall(require, 'gitsigns.actions.preview')
  if ok_preview and type(Preview.has_preview_inline) == 'function' and Preview.has_preview_inline(bufnr) then
    return 'inline'
  end
  return nil
end

---@param mode 'popup'|'inline'|nil
---@param buf number
---@param win number
---@param line number
local function restore_hunk_preview(mode, buf, win, line)
  vim.api.nvim_clear_autocmds { group = preview_restore_group }
  if not mode then
    return
  end

  local function open_preview()
    if not (vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_win_is_valid(win)) then
      return
    end
    if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf then
      return
    end
    if vim.api.nvim_win_get_cursor(win)[1] ~= line then
      return
    end
    local ok_gs, gitsigns = pcall(require, 'gitsigns')
    if not ok_gs then
      return
    end
    if mode == 'popup' then
      local ok_popup, Popup = pcall(require, 'gitsigns.popup')
      if ok_popup and type(Popup.close) == 'function' then
        pcall(Popup.close, 'hunk')
      end
      gitsigns.preview_hunk()
    elseif mode == 'inline' then
      gitsigns.preview_hunk_inline()
    end
  end

  local function has_hunks()
    local ok_gs, gitsigns = pcall(require, 'gitsigns')
    if not ok_gs or type(gitsigns.get_hunks) ~= 'function' then
      return false
    end
    local ok_h, hunks = pcall(gitsigns.get_hunks, buf)
    return ok_h and hunks ~= nil and #hunks > 0
  end

  if has_hunks() then
    -- Defer past the pending CursorMoved triggered by the buffer/cursor jump,
    -- otherwise gitsigns' own CursorMoved autocmd immediately clears the inline preview.
    vim.defer_fn(open_preview, 15)
    return
  end

  -- Newly opened buffer: wait for gitsigns to finish attaching & computing hunks,
  -- and cancel if the user leaves or enters insert mode before it arrives.
  -- (open_preview itself verifies cursor is still on `line`.)
  vim.api.nvim_create_autocmd({ 'BufLeave', 'InsertEnter' }, {
    group = preview_restore_group,
    buffer = buf,
    once = true,
    callback = function()
      vim.api.nvim_clear_autocmds { group = preview_restore_group }
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    group = preview_restore_group,
    pattern = 'GitSignsUpdate',
    callback = function(ev)
      if ev.data and ev.data.buffer == buf and has_hunks() then
        vim.api.nvim_clear_autocmds { group = preview_restore_group }
        vim.defer_fn(open_preview, 15)
      end
    end,
  })
end

---@param direction 'next'|'prev'
function M.nav_hunk_across_files(direction)
  if vim.wo.diff then
    vim.cmd.normal { direction == 'next' and ']c' or '[c', bang = true }
    return
  end

  local cur_buf = vim.api.nvim_get_current_buf()
  local preview_mode = active_hunk_preview_mode(cur_buf)
  if has_in_buffer_hunk(cur_buf, direction) then
    require('gitsigns').nav_hunk(direction, { wrap = false })
    return
  end

  local cur_name = vim.api.nvim_buf_get_name(cur_buf)
  local search_dir = (cur_name ~= '' and vim.bo[cur_buf].buftype == '' and vim.fs.dirname(cur_name))
      or ((vim.uv and vim.uv.cwd and vim.uv.cwd()) or vim.fn.getcwd())
  local root = git_toplevel(search_dir)
  if not root then
    vim.api.nvim_echo({ { 'Not inside a git repository.', 'WarningMsg' } }, false, {})
    return
  end

  local files = collect_changed_files(root)
  if #files == 0 then
    local staged = vim.fn.systemlist { 'git', '-C', root, 'diff', '--cached', '--name-only' }
    if vim.v.shell_error == 0 and #staged > 0 then
      vim.api.nvim_echo({
        { string.format('No unstaged git changes (%d staged file%s).', #staged, #staged == 1 and '' or 's'), 'WarningMsg' },
      }, false, {})
    else
      vim.api.nvim_echo({ { 'No git changes in repository.', 'WarningMsg' } }, false, {})
    end
    return
  end

  local cur_file = (cur_name ~= '' and vim.bo[cur_buf].buftype == '') and vim.fs.normalize(cur_name) or nil
  local cur_idx = nil
  if cur_file then
    for i, f in ipairs(files) do
      if f == cur_file then
        cur_idx = i
        break
      end
    end
  end

  -- Only one changed file and it's the current buffer: wrap within this file.
  if #files == 1 and cur_idx == 1 then
    local ok_gs, gitsigns = pcall(require, 'gitsigns')
    if ok_gs then
      gitsigns.nav_hunk(direction == 'next' and 'first' or 'last', { wrap = true })
    end
    return
  end

  local step = direction == 'next' and 1 or -1
  local start_idx
  if cur_idx then
    start_idx = ((cur_idx - 1 + step) % #files) + 1
  elseif cur_file then
    -- Current file is clean: pick the nearest changed file in the requested direction.
    if direction == 'next' then
      start_idx = 1
      for i, f in ipairs(files) do
        if f > cur_file then
          start_idx = i
          break
        end
      end
    else
      start_idx = #files
      for i = #files, 1, -1 do
        if files[i] < cur_file then
          start_idx = i
          break
        end
      end
    end
  else
    start_idx = direction == 'next' and 1 or #files
  end

  local target_file, target_line, target_idx
  local idx = start_idx
  for _ = 1, #files do
    local candidate = files[idx]
    local line = find_target_hunk_line(root, candidate, direction)
    if line then
      target_file, target_line, target_idx = candidate, line, idx
      break
    end
    idx = ((idx - 1 + step) % #files) + 1
  end

  if not target_file or not target_line then
    vim.api.nvim_echo({ { 'No navigable text git hunks found.', 'WarningMsg' } }, false, {})
    return
  end

  local win = target_editor_window()
  if win ~= vim.api.nvim_get_current_win() and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  end

  vim.cmd "normal! m'"

  if preview_mode == 'popup' then
    local ok_popup, Popup = pcall(require, 'gitsigns.popup')
    if ok_popup and type(Popup.close) == 'function' then
      pcall(Popup.close, 'hunk')
    end
  end

  local buf = vim.fn.bufadd(target_file)
  vim.bo[buf].buflisted = true
  if vim.api.nvim_get_current_buf() ~= buf then
    vim.cmd('buffer ' .. buf)
  end

  local line_count = math.max(1, vim.api.nvim_buf_line_count(buf))
  local clamped_line = math.max(1, math.min(target_line, line_count))
  local target_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_cursor(target_win, { clamped_line, 0 })
  vim.cmd 'normal! ^zzzv'

  if vim.wo[target_win].foldmethod == 'expr' then
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(target_win) and vim.wo[target_win].foldmethod == 'expr' then
        vim.wo[target_win].foldmethod = 'expr'
      end
    end)
  end

  restore_hunk_preview(preview_mode, buf, target_win, clamped_line)

  local rel = target_file:sub(1, #root + 1) == (root .. '/') and target_file:sub(#root + 2) or target_file
  vim.api.nvim_echo({ { string.format('Git change [%d/%d] %s', target_idx, #files, rel), 'MoreMsg' } }, false, {})
end

local skip_cross_file_fts = {
  gitcommit = true,
  gitrebase = true,
  git = true,
  fugitive = true,
  fugitiveblame = true,
  trouble = true,
  Trouble = true,
  lazy = true,
  help = true,
  qf = true,
}

---@param buf number
---@return boolean
local function should_bind_cross_file_nav(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= '' then
    return false
  end
  local ft = vim.bo[buf].filetype
  if skip_cross_file_fts[ft] or ft:match '^commitpad' then
    return false
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative ~= '' then
      return false
    end
  end
  return true
end

---@param buf? number
function M.map_cross_file_nav(buf)
  local base_opts = buf and { buffer = buf, silent = true } or { silent = true }
  vim.keymap.set('n', ']]', function()
    M.nav_hunk_across_files 'next'
  end, vim.tbl_extend('force', base_opts, { desc = 'Next git change (across files)' }))
  vim.keymap.set('n', '[[', function()
    M.nav_hunk_across_files 'prev'
  end, vim.tbl_extend('force', base_opts, { desc = 'Prev git change (across files)' }))
end

-- Global fallback so ]] / [[ work even in clean or unattached buffers.
M.map_cross_file_nav()

-- Prioritize ]] / [[ over built-in ftplugin section jumps (rust, markdown, python, vim, etc.)
-- on normal file buffers while leaving special UI buffers (commitpad, fugitive, trouble, lazy) intact.
vim.api.nvim_create_autocmd('FileType', {
  group = aug,
  callback = function(ev)
    local buf = ev.buf
    vim.schedule(function()
      if should_bind_cross_file_nav(buf) then
        M.map_cross_file_nav(buf)
      end
    end)
  end,
  desc = 'Prioritize cross-file git change jumps on ]] / [[',
})

return M
