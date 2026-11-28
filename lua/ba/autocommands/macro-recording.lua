local group = vim.api.nvim_create_augroup('ba_macro_recording', { clear = true })
local border_windows = {}
local border_layout
local border_buffer
local border_tab
local recording = false

local function set_highlight()
  vim.api.nvim_set_hl(0, 'MacroRecordingBorder', { bg = '#ff4d5a', ctermbg = 9 })
end

local function close_border()
  local windows = border_windows
  border_windows = {}
  border_layout = nil
  border_tab = nil
  for _, win in ipairs(windows) do
    if vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
  if border_buffer and vim.api.nvim_buf_is_valid(border_buffer) then
    pcall(vim.api.nvim_buf_delete, border_buffer, { force = true })
  end
  border_buffer = nil
end

local function show_border()
  if not recording then
    return
  end

  local tab = vim.api.nvim_get_current_tabpage()
  if border_tab ~= tab then
    close_border()
    border_tab = tab
  end

  local width = vim.o.columns
  local height = vim.o.lines - vim.o.cmdheight
  if width < 2 or height < 2 then
    close_border()
    return
  end

  local cursor = vim.fn.getcurpos()
  local position = vim.fn.screenpos(0, cursor[2], cursor[3])
  local cursor_row = position.row - 1
  local cursor_col_start = position.curscol + cursor[4] - 1
  local cursor_col_end = cursor_col_start
  if position.row > 0 and position.curscol == position.col and position.endcol > position.col and cursor[4] == 0 then
    cursor_col_end = position.endcol - 1
  end

  local segments = {}
  local function add_segment(row, col, segment_width, segment_height)
    if segment_width > 0 and segment_height > 0 then
      segments[#segments + 1] = {
        relative = 'editor',
        row = row,
        col = col,
        width = segment_width,
        height = segment_height,
      }
    end
  end

  -- The compositor changes the cursor shape when a float covers its cell.
  for _, row in ipairs { 0, height - 1 } do
    if cursor_row == row and cursor_col_end >= 0 and cursor_col_start < width then
      local left = math.max(0, cursor_col_start)
      local right = math.min(width - 1, cursor_col_end)
      add_segment(row, 0, left, 1)
      add_segment(row, right + 1, width - right - 1, 1)
    else
      add_segment(row, 0, width, 1)
    end
  end
  for _, col in ipairs { 0, width - 1 } do
    if col >= cursor_col_start and col <= cursor_col_end and cursor_row > 0 and cursor_row < height - 1 then
      add_segment(1, col, 1, cursor_row - 1)
      add_segment(cursor_row + 1, col, 1, height - cursor_row - 2)
    else
      add_segment(1, col, 1, height - 2)
    end
  end

  if
      #border_windows == #segments
      and vim.deep_equal(segments, border_layout)
      and vim.iter(border_windows):all(vim.api.nvim_win_is_valid)
  then
    return
  end
  if not border_buffer or not vim.api.nvim_buf_is_valid(border_buffer) then
    border_buffer = vim.api.nvim_create_buf(false, true)
  end
  for i, config in ipairs(segments) do
    local win = border_windows[i]
    if win and vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_set_config(win, config)
    else
      win = vim.api.nvim_open_win(border_buffer, false, vim.tbl_extend('force', config, {
        border = 'none',
        style = 'minimal',
        focusable = false,
        mouse = false,
        noautocmd = true,
        zindex = 1,
      }))
      border_windows[i] = win
      vim.wo[win].fillchars = 'eob: '
      vim.wo[win].winhighlight =
      'Normal:MacroRecordingBorder,NormalFloat:MacroRecordingBorder,EndOfBuffer:MacroRecordingBorder'
      vim.wo[win].winblend = 35
    end
  end
  for i = #border_windows, #segments + 1, -1 do
    if vim.api.nvim_win_is_valid(border_windows[i]) then
      vim.api.nvim_win_close(border_windows[i], true)
    end
    border_windows[i] = nil
  end
  border_layout = segments
end

local function safe_show_border()
  if not recording then
    return
  end
  if not pcall(show_border) then
    vim.schedule(function()
      if recording and vim.fn.reg_recording() ~= '' then
        pcall(show_border)
      end
    end)
  end
end

local function safe_close_border()
  if not pcall(close_border) then
    vim.schedule(function()
      if not recording then
        pcall(close_border)
      end
    end)
  end
end

set_highlight()
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlight })
vim.api.nvim_create_autocmd('RecordingEnter', {
  group = group,
  callback = function()
    recording = true
    safe_show_border()
  end,
})
vim.api.nvim_create_autocmd('RecordingLeave', {
  group = group,
  callback = function()
    recording = false
    safe_close_border()
  end,
})
vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'VimResized', 'WinScrolled', 'WinEnter', 'TabEnter' }, {
  group = group,
  callback = function()
    if recording and vim.fn.reg_recording() ~= '' then
      safe_show_border()
    end
  end,
})
