-- Full-page pure-ASCII backdrop canvas engine for the dashboard
-- Renders responsive full-window scenes around a protected cutout for the centered menu.
-- Uses event-driven multi-rate layer timers and row-diffed extmarks (SSH/old-terminal friendly).

---@class BA.dashboard.Canvas
---@field width integer
---@field height integer
---@field chars string[][]
---@field hls (string|false)[][]
local Canvas = {}
Canvas.__index = Canvas

---@param width integer
---@param height integer
---@return BA.dashboard.Canvas
function Canvas.new(width, height)
  local chars = {}
  local hls = {}
  for y = 1, height do
    local crow = {}
    local hrow = {}
    for x = 1, width do
      crow[x] = ' '
      hrow[x] = false
    end
    chars[y] = crow
    hls[y] = hrow
  end
  return setmetatable({ width = width, height = height, chars = chars, hls = hls }, Canvas)
end

--- Stamp an ASCII string at 1-indexed (x, y); spaces are transparent unless `opaque` is true
---@param x integer
---@param y integer
---@param text string
---@param hl string
---@param opaque? boolean
function Canvas:put(x, y, text, hl, opaque)
  if y < 1 or y > self.height then
    return
  end
  local crow = self.chars[y]
  local hrow = self.hls[y]
  for i = 1, #text do
    local cx = x + i - 1
    if cx >= 1 and cx <= self.width then
      local ch = text:sub(i, i)
      if opaque or ch ~= ' ' then
        crow[cx] = ch
        hrow[cx] = hl
      end
    end
  end
end

--- Stamp a multi-line ASCII sprite (list of strings) starting at 1-indexed (x, y)
---@param x integer
---@param y integer
---@param lines string[]
---@param hl string|string[]
---@param opaque? boolean
function Canvas:stamp(x, y, lines, hl, opaque)
  for i, line in ipairs(lines) do
    local row_hl = type(hl) == 'table' and (hl[i] or hl[#hl]) or hl
    self:put(x, y + i - 1, line, row_hl, opaque)
  end
end

--- Tile a pattern horizontally across a row
---@param y integer
---@param pattern string
---@param hl string
---@param offset? integer
function Canvas:tile_row(y, pattern, hl, offset)
  if y < 1 or y > self.height or #pattern == 0 then
    return
  end
  offset = offset or 0
  local crow = self.chars[y]
  local hrow = self.hls[y]
  local plen = #pattern
  for x = 1, self.width do
    local idx = ((x - 1 + offset) % plen) + 1
    local ch = pattern:sub(idx, idx)
    if ch ~= ' ' then
      crow[x] = ch
      hrow[x] = hl
    end
  end
end

---@class BA.dashboard.BackdropSpec
---@field layers? table<string, BA.dashboard.AnimLayer>
---@field mask_pad_x? integer
---@field mask_pad_y? integer
---@field render fun(canvas: BA.dashboard.Canvas, states: table<string, any>, ctx: { width: integer, height: integer, mask: { top: integer, bottom: integer, left: integer, right: integer }? })

local M = {}
M.Canvas = Canvas

local uv = vim.uv or vim.loop
local backdrop_ns = vim.api.nvim_create_namespace 'ba_dashboard_backdrop'

local runtime = {
  timer = nil, ---@type uv.uv_timer_t?
  buf = nil, ---@type integer?
  layer_runtime = nil, ---@type table<string, { idx: integer, due: integer }>?
  row_extmarks = {}, ---@type table<integer, integer[]>
  row_sigs = {}, ---@type table<integer, string>
}

---@param layer BA.dashboard.AnimLayer
---@param idx integer
---@return integer
local function layer_duration(layer, idx)
  local iv = layer.interval_ms
  if type(iv) == 'table' then
    return math.max(80, iv[((idx - 1) % #iv) + 1] or 1500)
  end
  return math.max(80, iv or 1500)
end

--- Measure the bounding box of dashboard content in 1-indexed canvas coordinates
---@param buf integer
---@param bounds BA.dashboard.WeatherBounds
---@param pad_x integer
---@param pad_y integer
---@return { top: integer, bottom: integer, left: integer, right: integer }?
local function compute_menu_mask(buf, bounds, pad_x, pad_y)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local top, bottom, left, right
  for r = bounds.min_row, bounds.max_row do
    local line = lines[r + 1]
    if line then
      local first_non_ws = line:find '%S'
      if first_non_ws then
        local y = (r - bounds.min_row) + 1
        local trimmed = line:gsub('%s+$', '')
        local lcol = vim.fn.strdisplaywidth(line:sub(1, first_non_ws - 1))
        local rcol = vim.fn.strdisplaywidth(trimmed) - 1
        local x1 = (lcol - bounds.min_col) + 1
        local x2 = (rcol - bounds.min_col) + 1
        top = top or y
        bottom = y
        left = left and math.min(left, x1) or x1
        right = right and math.max(right, x2) or x2
      end
    end
  end
  if not top then
    return nil
  end
  local cw = (bounds.max_col - bounds.min_col) + 1
  local ch = (bounds.max_row - bounds.min_row) + 1
  return {
    top = math.max(1, top - pad_y),
    bottom = math.min(ch, bottom + pad_y),
    left = math.max(1, left - pad_x),
    right = math.min(cw, right + pad_x),
  }
end

--- Extract contiguous visible or solid-surface extmark runs on row `y`, skipping masked cells
---@param canvas BA.dashboard.Canvas
---@param y integer
---@param mask { top: integer, bottom: integer, left: integer, right: integer }?
---@return { start_x: integer, vt: table[] }[], string
local function build_row_runs(canvas, y, mask)
  local crow = canvas.chars[y]
  local hrow = canvas.hls[y]
  local in_mask_y = mask and y >= mask.top and y <= mask.bottom

  local runs = {}
  local sig_parts = {}
  local x = 1
  local w = canvas.width

  while x <= w do
    local masked = in_mask_y and x >= mask.left and x <= mask.right
    local hl_x = hrow[x]
    if masked or not hl_x or (crow[x] == ' ' and hl_x == 'BaDashNormal') then
      x = x + 1
    else
      local start_x = x
      local vt = {}
      local cur_hl = nil
      local seg_buf = {}
      while x <= w do
        local m = in_mask_y and x >= mask.left and x <= mask.right
        local hl = hrow[x]
        if m or not hl or (crow[x] == ' ' and hl == 'BaDashNormal') then
          break
        end
        ---@cast hl string
        if hl ~= cur_hl then
          if #seg_buf > 0 then
            local s = table.concat(seg_buf)
            vt[#vt + 1] = { s, cur_hl }
            sig_parts[#sig_parts + 1] = tostring(start_x) .. ':' .. cur_hl .. ':' .. s
            seg_buf = {}
          end
          cur_hl = hl
        end
        seg_buf[#seg_buf + 1] = crow[x]
        x = x + 1
      end
      if #seg_buf > 0 then
        local s = table.concat(seg_buf)
        vt[#vt + 1] = { s, cur_hl }
        sig_parts[#sig_parts + 1] = tostring(start_x) .. ':' .. cur_hl .. ':' .. s
      end
      runs[#runs + 1] = { start_x = start_x, vt = vt }
    end
  end

  return runs, table.concat(sig_parts, '\0')
end

---@param buf integer
---@param bounds BA.dashboard.WeatherBounds
---@param canvas BA.dashboard.Canvas
---@param mask { top: integer, bottom: integer, left: integer, right: integer }?
local function flush_canvas(buf, bounds, canvas, mask)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local line_count = vim.api.nvim_buf_line_count(buf)
  for y = 1, canvas.height do
    local abs_row = bounds.min_row + y - 1
    if abs_row < line_count then
      local runs, sig = build_row_runs(canvas, y, mask)
      if runtime.row_sigs[abs_row] ~= sig then
        runtime.row_sigs[abs_row] = sig
        -- Clear previous extmarks on this row only
        local prev_ids = runtime.row_extmarks[abs_row]
        if prev_ids then
          for _, id in ipairs(prev_ids) do
            pcall(vim.api.nvim_buf_del_extmark, buf, backdrop_ns, id)
          end
        end
        local new_ids = {}
        for _, run in ipairs(runs) do
          local col = bounds.min_col + run.start_x - 1
          local id = vim.api.nvim_buf_set_extmark(buf, backdrop_ns, abs_row, 0, {
            virt_text = run.vt,
            virt_text_win_col = col,
            hl_mode = 'replace',
            priority = 100,
          })
          new_ids[#new_ids + 1] = id
        end
        runtime.row_extmarks[abs_row] = new_ids
      end
    end
  end
end

function M.stop()
  if runtime.timer then
    pcall(function()
      runtime.timer:stop()
      runtime.timer:close()
    end)
    runtime.timer = nil
  end
  if runtime.buf and vim.api.nvim_buf_is_valid(runtime.buf) then
    pcall(vim.api.nvim_buf_clear_namespace, runtime.buf, backdrop_ns, 0, -1)
  end
  runtime.buf = nil
  runtime.layer_runtime = nil
  runtime.row_extmarks = {}
  runtime.row_sigs = {}
end

---@param dash table
---@param spec BA.dashboard.BackdropSpec?
---@param bounds BA.dashboard.WeatherBounds?
---@param animate boolean
function M.start(dash, spec, bounds, animate)
  M.stop()
  if not (dash and dash.buf and dash.win and spec and type(spec.render) == 'function' and bounds) then
    return
  end
  if not (vim.api.nvim_buf_is_valid(dash.buf) and vim.api.nvim_win_is_valid(dash.win)) then
    return
  end

  local line_count = vim.api.nvim_buf_line_count(dash.buf)
  local clamped = {
    min_row = math.max(0, bounds.min_row),
    max_row = math.min(line_count - 1, bounds.max_row),
    min_col = math.max(0, bounds.min_col),
    max_col = math.min(vim.api.nvim_win_get_width(dash.win) - 1, bounds.max_col),
  }
  local cw = (clamped.max_col - clamped.min_col) + 1
  local ch = (clamped.max_row - clamped.min_row) + 1
  if cw < 20 or ch < 8 then
    return
  end

  runtime.buf = dash.buf
  local mask = compute_menu_mask(dash.buf, clamped, spec.mask_pad_x or 3, spec.mask_pad_y or 1)
  local ctx = { width = cw, height = ch, mask = mask, live = true }

  local function collect_vals(rt_map)
    local vals = {}
    if spec.layers then
      for name, layer in pairs(spec.layers) do
        local rt = rt_map and rt_map[name]
        vals[name] = layer.states[rt and rt.idx or 1]
      end
    end
    return vals
  end

  local function render_once(vals)
    local canvas = Canvas.new(cw, ch)
    spec.render(canvas, vals, ctx)
    flush_canvas(dash.buf, clamped, canvas, mask)
  end

  -- Paint initial full-page backdrop immediately
  render_once(collect_vals(nil))

  if not animate or not spec.layers then
    return
  end

  local now = uv.now()
  local rt_map = {}
  local has_animated = false
  for name, layer in pairs(spec.layers) do
    if layer.states and #layer.states > 1 then
      has_animated = true
      local first_wait = layer.initial_delay_ms or layer_duration(layer, 1)
      rt_map[name] = { idx = 1, due = now + first_wait }
    end
  end
  if not has_animated then
    return
  end
  runtime.layer_runtime = rt_map

  local timer = uv.new_timer()
  if not timer then
    return
  end
  runtime.timer = timer

  local function schedule_next()
    if not runtime.timer or not runtime.layer_runtime then
      return
    end
    local cur = uv.now()
    local next_due = math.huge
    for _, rt in pairs(runtime.layer_runtime) do
      if rt.due < next_due then
        next_due = rt.due
      end
    end
    local delay = math.max(80, next_due - cur)
    timer:start(
      delay,
      0,
      vim.schedule_wrap(function()
        if
          not (
            dash.buf
            and vim.api.nvim_buf_is_valid(dash.buf)
            and dash.win
            and vim.api.nvim_win_is_valid(dash.win)
            and vim.api.nvim_win_get_buf(dash.win) == dash.buf
            and runtime.layer_runtime
          )
        then
          M.stop()
          return
        end
        local t = uv.now()
        local changed = false
        for name, layer in pairs(spec.layers) do
          local rt = runtime.layer_runtime[name]
          if rt and t >= rt.due then
            if layer.hold_last and rt.idx >= #layer.states then
              rt.due = math.huge
            else
              rt.idx = (rt.idx % #layer.states) + 1
              if layer.hold_last and rt.idx >= #layer.states then
                rt.due = math.huge
              else
                rt.due = t + layer_duration(layer, rt.idx)
              end
              changed = true
            end
          end
        end
        if changed then
          render_once(collect_vals(runtime.layer_runtime))
        end
        schedule_next()
      end)
    )
  end

  schedule_next()
end

return M
