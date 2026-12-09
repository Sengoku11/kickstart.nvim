local M = {}

local flash_ns = vim.api.nvim_create_namespace 'ba_grep_nav_flash'
local flash_timer = nil

local state = {
  items = {},
  index = 0,
  query = '',
  label = 'Grep',
}

---@param item table
---@return string|nil
local function resolve_path(item)
  local ok_snacks, snacks = pcall(require, 'snacks')
  if ok_snacks and snacks.picker and snacks.picker.util and type(snacks.picker.util.path) == 'function' then
    local ok_path, path = pcall(snacks.picker.util.path, item)
    if ok_path and type(path) == 'string' and path ~= '' then
      return path
    end
  end
  if type(item.file) == 'string' and item.file ~= '' then
    return item.file
  end
  return nil
end

---@param item table
---@return table|nil
local function normalize_item(item)
  local file = resolve_path(item)
  local buf = type(item.buf) == 'number' and item.buf or nil
  if not file and not (buf and vim.api.nvim_buf_is_valid(buf)) then
    return nil
  end
  local pos = type(item.pos) == 'table' and item.pos or nil
  local end_pos = type(item.end_pos) == 'table' and item.end_pos or nil
  return {
    file = file,
    buf = buf,
    line = (pos and tonumber(pos[1])) or 1,
    col = (pos and tonumber(pos[2])) or 0,
    end_line = end_pos and tonumber(end_pos[1]) or nil,
    end_col = end_pos and tonumber(end_pos[2]) or nil,
  }
end

local function clear_flash()
  if flash_timer then
    flash_timer:stop()
    flash_timer:close()
    flash_timer = nil
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) then
      pcall(vim.api.nvim_buf_clear_namespace, buf, flash_ns, 0, -1)
    end
  end
end

---@param buf number
---@param line number 1-based
---@param col number 0-based
---@param end_col number|nil 0-based
local function flash_match(buf, line, col, end_col)
  clear_flash()
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local row = line - 1
  local line_text = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ''
  local max_col = #line_text
  local start_col = math.max(0, math.min(col, max_col))
  local finish_col = end_col and math.max(start_col, math.min(end_col, max_col)) or nil

  if finish_col and finish_col > start_col then
    pcall(vim.api.nvim_buf_set_extmark, buf, flash_ns, row, start_col, {
      end_row = row,
      end_col = finish_col,
      hl_group = 'IncSearch',
      priority = 200,
    })
  else
    pcall(vim.api.nvim_buf_set_extmark, buf, flash_ns, row, 0, {
      line_hl_group = 'Visual',
      priority = 200,
    })
  end

  local uv = vim.uv or vim.loop
  if uv and uv.new_timer then
    flash_timer = uv.new_timer()
    flash_timer:start(
      250,
      0,
      vim.schedule_wrap(function()
        clear_flash()
      end)
    )
  end
end

---@param entry table
---@return boolean
local function entry_exists(entry)
  if entry.buf and vim.api.nvim_buf_is_valid(entry.buf) and vim.api.nvim_buf_is_loaded(entry.buf) then
    return true
  end
  if entry.file and vim.fn.filereadable(entry.file) == 1 then
    return true
  end
  return false
end

---@return number
local function target_window()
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

---@param picker table
function M.capture(picker)
  if not picker then
    return
  end

  local selected = picker.selected and picker:selected { fallback = false } or {}
  local raw_items = (#selected > 1) and selected or (picker.items and picker:items() or {})
  if #raw_items == 0 then
    return
  end

  local current = picker.current and picker:current { resolve = false } or nil
  local current_resolved = picker.current and picker:current() or nil
  local current_entry = current_resolved and normalize_item(current_resolved) or nil

  local entries = {}
  local matched_index = nil

  for _, raw in ipairs(raw_items) do
    local entry = normalize_item(raw)
    if entry then
      entries[#entries + 1] = entry
      if not matched_index then
        if current and raw == current then
          matched_index = #entries
        elseif
            current_entry
            and entry.file == current_entry.file
            and entry.line == current_entry.line
            and entry.col == current_entry.col
        then
          matched_index = #entries
        end
      end
    end
  end

  if #entries == 0 then
    return
  end

  if not matched_index then
    local cursor = picker.list and tonumber(picker.list.cursor) or 1
    matched_index = math.max(1, math.min(cursor, #entries))
  end

  local query = ''
  if picker.input and picker.input.filter then
    local filter = picker.input.filter
    query = (type(filter.search) == 'string' and filter.search ~= '' and filter.search)
        or (type(filter.pattern) == 'string' and filter.pattern)
        or ''
  end

  local label = (type(picker.title) == 'string' and picker.title ~= '' and picker.title)
    or (picker.opts and type(picker.opts.source) == 'string' and picker.opts.source)
    or 'Search'

  state.items = entries
  state.index = matched_index
  state.query = vim.trim(query)
  state.label = label
end

---@param delta number
function M.jump(delta)
  local total = #state.items
  if total == 0 then
    vim.api.nvim_echo({ { 'No search results to navigate.', 'WarningMsg' } }, false, {})
    return
  end

  local step = delta >= 0 and 1 or -1
  local idx = ((state.index - 1 + delta) % total) + 1
  local entry = nil

  for _ = 1, total do
    local candidate = state.items[idx]
    if candidate and entry_exists(candidate) then
      entry = candidate
      break
    end
    idx = ((idx - 1 + step) % total) + 1
  end

  if not entry then
    vim.api.nvim_echo({ { 'No readable results remaining.', 'WarningMsg' } }, false, {})
    return
  end

  local win = target_window()
  if win ~= vim.api.nvim_get_current_win() and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  end

  -- Save current location in jumplist before moving.
  vim.cmd "normal! m'"

  local buf = nil
  if entry.buf and vim.api.nvim_buf_is_valid(entry.buf) then
    if not entry.file or vim.api.nvim_buf_get_name(entry.buf) == entry.file then
      buf = entry.buf
    end
  end
  if not buf and entry.file then
    buf = vim.fn.bufadd(entry.file)
  end
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  vim.bo[buf].buflisted = true
  if vim.api.nvim_get_current_buf() ~= buf then
    vim.cmd('buffer ' .. buf)
  end

  local line_count = math.max(1, vim.api.nvim_buf_line_count(buf))
  local line = math.max(1, math.min(entry.line, line_count))
  local line_text = vim.api.nvim_buf_get_lines(buf, line - 1, line, false)[1] or ''
  local col = math.max(0, math.min(entry.col, #line_text))

  local target_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_cursor(target_win, { line, col })
  vim.cmd 'normal! zzzv'

  if vim.wo[target_win].foldmethod == 'expr' then
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(target_win) and vim.wo[target_win].foldmethod == 'expr' then
        vim.wo[target_win].foldmethod = 'expr'
      end
    end)
  end

  local end_col = (not entry.end_line or entry.end_line == entry.line) and entry.end_col or nil
  flash_match(buf, line, col, end_col)

  state.index = idx
  local suffix = state.query ~= '' and ('  ' .. state.query) or ''
  vim.api.nvim_echo({ { string.format('%s [%d/%d]%s', state.label, idx, total, suffix), 'MoreMsg' } }, false, {})
end

function M.next()
  M.jump(vim.v.count1)
end

function M.prev()
  M.jump(-vim.v.count1)
end

---@return { items: table[], index: number, query: string }
function M.state()
  return state
end

return M
