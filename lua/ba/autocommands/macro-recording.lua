local group = vim.api.nvim_create_augroup('ba_macro_recording', { clear = true })
local border_windows = {}
local border_layout
local border_buffer
local border_tab

local function set_highlight()
  vim.api.nvim_set_hl(0, 'MacroRecordingBorder', { bg = '#ff4d5a', ctermbg = 9, blend = 35 })
end

local function close_border()
  local windows = border_windows
  border_windows = {}
  border_layout = nil
  border_tab = nil
  for _, win in ipairs(windows) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  if border_buffer and vim.api.nvim_buf_is_valid(border_buffer) then
    vim.api.nvim_buf_delete(border_buffer, { force = true })
  end
  border_buffer = nil
end

local function show_border()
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
  local cursor_col = position.curscol + cursor[4] - 1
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
    if cursor_row == row and cursor_col >= 0 and cursor_col < width then
      add_segment(row, 0, cursor_col, 1)
      add_segment(row, cursor_col + 1, width - cursor_col - 1, 1)
    else
      add_segment(row, 0, width, 1)
    end
  end
  for _, col in ipairs { 0, width - 1 } do
    if cursor_col == col and cursor_row > 0 and cursor_row < height - 1 then
      add_segment(1, col, 1, cursor_row - 1)
      add_segment(cursor_row + 1, col, 1, height - cursor_row - 2)
    else
      add_segment(1, col, 1, height - 2)
    end
  end

  if vim.deep_equal(segments, border_layout) and vim.iter(border_windows):all(vim.api.nvim_win_is_valid) then
    return
  end
  border_layout = segments
  if not border_buffer then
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
      vim.wo[win].winhighlight = 'Normal:MacroRecordingBorder,NormalFloat:MacroRecordingBorder,EndOfBuffer:MacroRecordingBorder'
      vim.wo[win].winblend = 35
    end
  end
  for i = #border_windows, #segments + 1, -1 do
    if vim.api.nvim_win_is_valid(border_windows[i]) then
      vim.api.nvim_win_close(border_windows[i], true)
    end
    border_windows[i] = nil
  end
end

set_highlight()
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlight })
vim.api.nvim_create_autocmd('RecordingEnter', { group = group, callback = show_border })
vim.api.nvim_create_autocmd('RecordingLeave', { group = group, callback = close_border })
vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'VimResized', 'WinScrolled', 'WinEnter', 'TabEnter' }, {
  group = group,
  callback = function()
    if vim.fn.reg_recording() ~= '' then
      show_border()
    end
  end,
})
