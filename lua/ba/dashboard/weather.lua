-- Ambient pure-ASCII weather/wind particle effects for the dashboard
-- Runs strictly in open whitespace inside the frame, passing behind text & art.

---@class BA.dashboard.WeatherSpec
---@field kind 'wind'|'leaves'|'snow'|'rain'
---@field interval_ms? integer
---@field max_particles? integer
---@field spawn_chance? number
---@field glyphs? string[]
---@field hls? string[]

---@class BA.dashboard.WeatherBounds
---@field min_row integer 0-indexed inclusive
---@field max_row integer 0-indexed inclusive
---@field min_col integer 0-indexed inclusive
---@field max_col integer 0-indexed inclusive
---@field art_box? { top: integer, bottom: integer, left: integer, right: integer }

local M = {}

local uv = vim.uv or vim.loop
local weather_ns = vim.api.nvim_create_namespace 'ba_dashboard_weather'

local PRESETS = {
  wind = {
    interval_ms = 280,
    max_particles = 7,
    spawn_chance = 0.34,
    glyphs = { '~~', '-~', '~-', '~', '.-', '.' },
    hls = { 'BaDashArtDim', 'BaDashFrameGrain', 'BaDashFooter' },
    spawn_edge = 'anywhere_left',
    dx = { 2, 2, 1, 2 },
    dy = { 0, 0, 0, 0, -1, 1 },
    life_range = { 24, 52 },
  },
  leaves = {
    interval_ms = 420,
    max_particles = 8,
    spawn_chance = 0.28,
    glyphs = { ',', '`', "'", ';', '~', 'v' },
    hls = { 'BaDashArt2', 'BaDashArt3', 'BaDashArt4', 'BaDashArt1' },
    spawn_edge = 'top_left',
    dx = { 1, 1, 0, 1, 2, 0 },
    dy = { 1, 1, 1, 0, 1 },
    life_range = { 30, 64 },
  },
  snow = {
    interval_ms = 480,
    max_particles = 12,
    spawn_chance = 0.32,
    glyphs = { '.', '*', '+', ',' },
    hls = { 'BaDashDesc', 'BaDashArtDim', 'BaDashFooter' },
    spawn_edge = 'top',
    dx = { 0, 0, -1, 1, 0 },
    dy = { 1, 1, 1 },
    life_range = { 32, 68 },
  },
  rain = {
    interval_ms = 220,
    max_particles = 12,
    spawn_chance = 0.42,
    glyphs = { '/', '/', "'", ',' },
    hls = { 'BaDashArtDim', 'BaDashDir' },
    spawn_edge = 'top_right',
    dx = { -1, -1, -1 },
    dy = { 1, 1, 1 },
    life_range = { 24, 52 },
  },
}

local runtime = {
  timer = nil, ---@type uv.uv_timer_t?
  buf = nil, ---@type integer?
  particles = {}, ---@type table[]
}

---@param list any[]
local function pick(list)
  return list[math.random(1, #list)]
end

--- Build an occupancy grid (blocked[row][col] = true) for all visible text + art card
---@param buf integer
---@param bounds BA.dashboard.WeatherBounds
---@return table<integer, table<integer, boolean>>
local function build_blocked_map(buf, bounds)
  local blocked = {}
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  for r = bounds.min_row, bounds.max_row do
    local line = lines[r + 1]
    if line and line ~= '' then
      -- Mark every non-space character + 1 col horizontal cushion so particles don't touch text
      local row_map = {}
      local col = 0
      local len = #line
      local i = 1
      local last_non_ws_end = nil
      while i <= len do
        local byte = line:byte(i)
        -- Advance UTF-8 codepoint safely (pure ASCII is 1 byte, fallback handles any UTF-8)
        local char_len = 1
        if byte >= 0xF0 then
          char_len = 4
        elseif byte >= 0xE0 then
          char_len = 3
        elseif byte >= 0xC0 then
          char_len = 2
        end
        local ch = line:sub(i, i + char_len - 1)
        local w = math.max(1, vim.fn.strdisplaywidth(ch))
        if ch ~= ' ' and ch ~= '\t' then
          -- Bridge narrow interior gaps (<= 7 cols) like inside ASCII banner letters (O, V, M) or words
          if last_non_ws_end and (col - last_non_ws_end) <= 7 then
            for c = last_non_ws_end, col - 1 do
              row_map[c] = true
            end
          end
          for c = col - 1, col + w do
            row_map[c] = true
          end
          last_non_ws_end = col + w
        end
        col = col + w
        i = i + char_len
      end
      if next(row_map) then
        blocked[r] = row_map
      end
    end
  end

  -- Protect the entire Pane 2 art card interior as well
  local ab = bounds.art_box
  if ab then
    for r = math.max(bounds.min_row, ab.top - 1), math.min(bounds.max_row, ab.bottom + 1) do
      blocked[r] = blocked[r] or {}
      for c = ab.left - 1, ab.right + 1 do
        blocked[r][c] = true
      end
    end
  end

  return blocked
end

---@param cfg table
---@param bounds BA.dashboard.WeatherBounds
---@return table
local function spawn_particle(cfg, bounds)
  local w = bounds.max_col - bounds.min_col
  local h = bounds.max_row - bounds.min_row
  local edge = cfg.spawn_edge or 'top'
  local row, col

  if edge == 'anywhere_left' then
    -- Emerge across the entire canvas (35% from left edge, 65% anywhere across the width)
    row = bounds.min_row + math.random(0, math.max(0, h))
    if math.random() < 0.35 then
      col = bounds.min_col
    else
      col = bounds.min_col + math.random(0, math.max(0, w - 6))
    end
  elseif edge == 'left' then
    row = bounds.min_row + math.random(0, math.max(0, h))
    col = bounds.min_col
  elseif edge == 'top_left' then
    if math.random() < 0.80 then
      row = bounds.min_row
      col = bounds.min_col + math.random(0, math.max(0, w))
    else
      row = bounds.min_row + math.random(0, math.max(0, math.floor(h * 0.65)))
      col = bounds.min_col
    end
  elseif edge == 'top_right' then
    if math.random() < 0.80 then
      row = bounds.min_row
      col = bounds.min_col + math.random(0, math.max(0, w))
    else
      row = bounds.min_row + math.random(0, math.max(0, math.floor(h * 0.65)))
      col = bounds.max_col
    end
  else
    row = bounds.min_row
    col = bounds.min_col + math.random(0, math.max(0, w))
  end

  local lr = cfg.life_range or { 24, 52 }
  -- Scale lifetime so particles can traverse wide/tall screens cleanly
  local span_min = math.max(lr[1], math.floor(h * 0.8))
  local span_max = math.max(lr[2], math.floor(math.max(w * 0.65, h * 1.4)))
  return {
    row = row,
    col = col,
    glyph = pick(cfg.glyphs),
    hl = pick(cfg.hls),
    ttl = math.random(span_min, math.max(span_min, span_max)),
    age = 0,
  }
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
    pcall(vim.api.nvim_buf_clear_namespace, runtime.buf, weather_ns, 0, -1)
  end
  runtime.buf = nil
  runtime.particles = {}
end

---@param dash table
---@param spec BA.dashboard.WeatherSpec?
---@param bounds BA.dashboard.WeatherBounds?
function M.start(dash, spec, bounds)
  M.stop()
  if not (dash and dash.buf and dash.win and spec and bounds) then
    return
  end
  if not (vim.api.nvim_buf_is_valid(dash.buf) and vim.api.nvim_win_is_valid(dash.win)) then
    return
  end

  local preset = PRESETS[spec.kind or 'wind'] or PRESETS.wind
  local cfg = vim.tbl_deep_extend('force', vim.deepcopy(preset), spec)

  local line_count = vim.api.nvim_buf_line_count(dash.buf)
  local clamped = {
    min_row = math.max(0, bounds.min_row),
    max_row = math.min(line_count - 1, bounds.max_row),
    min_col = math.max(0, bounds.min_col),
    max_col = math.min(vim.api.nvim_win_get_width(dash.win) - 1, bounds.max_col),
    art_box = bounds.art_box,
  }
  if clamped.max_row - clamped.min_row < 2 or clamped.max_col - clamped.min_col < 8 then
    return
  end

  math.randomseed((uv.hrtime() + 7919) % 2147483647)

  local blocked = build_blocked_map(dash.buf, clamped)
  runtime.buf = dash.buf
  runtime.particles = {}

  -- Seed a few subtle initial particles spread across the full width & height
  for _ = 1, math.min(3, cfg.max_particles) do
    local p = spawn_particle(cfg, clamped)
    p.row = clamped.min_row + math.random(0, clamped.max_row - clamped.min_row)
    p.col = clamped.min_col + math.random(0, clamped.max_col - clamped.min_col)
    runtime.particles[#runtime.particles + 1] = p
  end

  local timer = uv.new_timer()
  if not timer then
    return
  end
  runtime.timer = timer

  local function step()
    if
      not (
        dash.buf
        and vim.api.nvim_buf_is_valid(dash.buf)
        and dash.win
        and vim.api.nvim_win_is_valid(dash.win)
        and vim.api.nvim_win_get_buf(dash.win) == dash.buf
      )
    then
      M.stop()
      return
    end

    -- Spawn a new particle lazily when below cap
    if #runtime.particles < cfg.max_particles and math.random() < cfg.spawn_chance then
      runtime.particles[#runtime.particles + 1] = spawn_particle(cfg, clamped)
    end

    -- Advance particles and keep those still in bounds and alive
    local alive = {}
    for _, p in ipairs(runtime.particles) do
      p.age = p.age + 1
      p.col = p.col + pick(cfg.dx)
      p.row = p.row + pick(cfg.dy)

      -- Softly morph glyph occasionally (e.g. tumbling leaf or fading gust)
      if p.age % 3 == 0 and #cfg.glyphs > 1 then
        if cfg.kind == 'wind' and p.age > p.ttl - 3 then
          p.glyph = '.'
        elseif cfg.kind == 'leaves' then
          p.glyph = pick(cfg.glyphs)
        end
      end

      local gw = #p.glyph
      if
        p.age <= p.ttl
        and p.row >= clamped.min_row
        and p.row <= clamped.max_row
        and p.col >= clamped.min_col
        and (p.col + gw - 1) <= clamped.max_col
      then
        alive[#alive + 1] = p
      end
    end
    runtime.particles = alive

    -- Redraw weather extmarks strictly in unblocked cells
    vim.api.nvim_buf_clear_namespace(dash.buf, weather_ns, 0, -1)
    local used = {}
    for _, p in ipairs(runtime.particles) do
      local gw = #p.glyph
      local row_blocked = blocked[p.row]
      local row_used = used[p.row]
      local can_draw = true
      for c = p.col, p.col + gw - 1 do
        if (row_blocked and row_blocked[c]) or (row_used and row_used[c]) then
          can_draw = false
          break
        end
      end
      if can_draw then
        used[p.row] = used[p.row] or {}
        for c = p.col, p.col + gw - 1 do
          used[p.row][c] = true
        end
        vim.api.nvim_buf_set_extmark(dash.buf, weather_ns, p.row, 0, {
          virt_text = { { p.glyph, p.hl } },
          virt_text_win_col = p.col,
          hl_mode = 'replace',
          priority = 110,
        })
      end
    end
  end

  local interval = math.max(120, cfg.interval_ms or 320)
  timer:start(interval, interval, vim.schedule_wrap(step))
end

return M
