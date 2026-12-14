---@class BA.dashboard.HlSpec
---@field fg? string
---@field bg? string
---@field bold? boolean
---@field italic? boolean
---@field underline? boolean
---@field ctermfg? integer|string
---@field ctermbg? integer|string
---@field cterm16_fg? integer|string
---@field cterm16_bg? integer|string

---@class BA.dashboard.Segment
---@field [1] string
---@field hl? string

---@class BA.dashboard.FrameSpec
---@field style? 'wood'|'minimal'|string
---@field anchor? 'window'|'content'
---@field top_label? string
---@field bottom_label? string
---@field edge_margin_x? integer
---@field edge_margin_y? integer
---@field pad_x? integer
---@field pad_y? integer
---@field render? fun(ctx: { width: integer, height: integer, top_label?: string, bottom_label?: string }): { top: BA.dashboard.Segment[], bottom: BA.dashboard.Segment[], left: fun(idx: integer): BA.dashboard.Segment[], right: fun(idx: integer): BA.dashboard.Segment[], rail_width: integer }

---@class BA.dashboard.AnimLayer
---@field states any[]
---@field interval_ms integer|integer[]
---@field initial_delay_ms? integer

---@class BA.dashboard.ArtSpec
---@field width integer
---@field interval_ms? integer
---@field frames? BA.dashboard.Segment[][][]
---@field layers? table<string, BA.dashboard.AnimLayer>
---@field render? fun(states: table<string, any>): BA.dashboard.Segment[][]

---@class BA.dashboard.Theme
---@field id string
---@field label string
---@field palette table<string, BA.dashboard.HlSpec>
---@field header BA.dashboard.Segment[][]
---@field subtitle? BA.dashboard.Segment[]
---@field art? BA.dashboard.ArtSpec
---@field backdrop? BA.dashboard.BackdropSpec
---@field weather? BA.dashboard.WeatherSpec
---@field frame? BA.dashboard.FrameSpec
---@field icons? table<string, string>
---@field startup_icon? string
---@field quotes? string[]

local M = {}

local uv = vim.uv or vim.loop
local backdrop = require 'ba.dashboard.backdrop'
local weather = require 'ba.dashboard.weather'
local frame_ns = vim.api.nvim_create_namespace 'ba_dashboard_frame'
local anim_ns = vim.api.nvim_create_namespace 'ba_dashboard_anim'
local hl_ns = vim.api.nvim_create_namespace 'ba_dashboard_hl'
local state_file = vim.fn.stdpath 'state' .. '/dashboard-theme.json'

M.config = {
  -- Selection mode: 'default' | 'random' | 'sequence'
  mode = 'default',
  -- Active theme set name (e.g. 'full', 'minimal', 'all') or list of set names (e.g. { 'full', 'minimal' })
  active_set = 'full',
  -- Named theme sets; M.next(), M.random(), and startup selection all draw from `active_set`
  sets = {
    full = { 'full/nord_snow' },
    minimal = { 'minimal/osaka' },
  },
  -- Optional explicit default theme when mode == 'default' (falls back to first item of active_set)
  default_theme = nil,
  -- Legacy fallback list (used only when `sets` is empty)
  themes = {},
  animate = true,
  weather = true,
  frame = true,
  pane2_min_cols = 108,
}

local state = {
  theme_id = nil, ---@type string?
  theme = nil, ---@type BA.dashboard.Theme?
  quote_index = nil, ---@type integer?
  dash = nil, ---@type table?
  art_pos = nil, ---@type { [1]: integer, [2]: integer }?
  art_pad_top = 0,
  art_start_col = nil, ---@type integer?
  frame_inner = nil, ---@type BA.dashboard.WeatherBounds?
  hl_ns_wins = {}, ---@type table<integer, boolean>
  saved_fillchars = {}, ---@type table<integer, string>
  saved_laststatus = nil, ---@type integer?
  saved_cmdheight = nil, ---@type integer?
  chrome_guard = false,
  timer = nil, ---@type uv.uv_timer_t?
  frame_idx = 1,
  layer_runtime = nil, ---@type table<string, { idx: integer, due: integer }>?,
  anim_extmarks = {}, ---@type table<integer, integer>
  anim_row_sig = {}, ---@type table<integer, string>
  setup_done = false,
}

local HL_MAP = {
  Normal = 'BaDashNormal',
  Frame = 'BaDashFrame',
  FrameGrain = 'BaDashFrameGrain',
  FrameAccent = 'BaDashFrameAccent',
  Header = 'BaDashHeader',
  HeaderAccent = 'BaDashHeaderAccent',
  Icon = 'BaDashIcon',
  Key = 'BaDashKey',
  Desc = 'BaDashDesc',
  Title = 'BaDashTitle',
  Dir = 'BaDashDir',
  File = 'BaDashFile',
  Footer = 'BaDashFooter',
  Special = 'BaDashSpecial',
  Art1 = 'BaDashArt1',
  Art2 = 'BaDashArt2',
  Art3 = 'BaDashArt3',
  Art4 = 'BaDashArt4',
  ArtDim = 'BaDashArtDim',
}

local function is_low_color_term()
  if vim.o.termguicolors then
    return false
  end
  local term = (vim.env.TERM or ''):lower()
  if term:find '256color' or term:find 'direct' or term:find 'kitty' or term:find 'alacritty' or term:find 'wezterm' then
    return false
  end
  return true
end

---@return table
local function read_persisted_state()
  if vim.fn.filereadable(state_file) == 0 then
    return {}
  end
  local ok, lines = pcall(vim.fn.readfile, state_file)
  if not ok or #lines == 0 then
    return {}
  end
  local ok_dec, decoded = pcall(vim.json.decode, table.concat(lines, '\n'))
  return (ok_dec and type(decoded) == 'table') and decoded or {}
end

---@param data table
local function write_persisted_state(data)
  vim.fn.mkdir(vim.fn.fnamemodify(state_file, ':h'), 'p')
  local ok_enc, encoded = pcall(vim.json.encode, data)
  if ok_enc then
    pcall(vim.fn.writefile, { encoded }, state_file)
  end
end

---@param id string
---@return BA.dashboard.Theme?
local function load_theme(id)
  if type(id) ~= 'string' or id == '' then
    return nil
  end
  local mod = id:gsub('/', '.')
  local candidates
  if mod:find('%.') then
    candidates = { 'ba.dashboard.themes.' .. mod }
  else
    candidates = {
      'ba.dashboard.themes.full.' .. mod,
      'ba.dashboard.themes.minimal.' .. mod,
      'ba.dashboard.themes.' .. mod,
    }
  end
  for _, path in ipairs(candidates) do
    local ok, theme = pcall(require, path)
    if ok and type(theme) == 'table' then
      return theme
    end
  end
  return nil
end

---@param set_spec? string|string[]
---@return string
local function active_set_key(set_spec)
  set_spec = set_spec or M.config.active_set or 'full'
  if type(set_spec) == 'table' then
    return table.concat(set_spec, '+')
  end
  return tostring(set_spec)
end

---@return string[]
function M.set_names()
  local names = {}
  if type(M.config.sets) == 'table' then
    for name, list in pairs(M.config.sets) do
      if type(list) == 'table' and #list > 0 then
        names[#names + 1] = name
      end
    end
  end
  table.sort(names, function(a, b)
    if a == 'full' then
      return true
    end
    if b == 'full' then
      return false
    end
    if a == 'minimal' then
      return true
    end
    if b == 'minimal' then
      return false
    end
    return a < b
  end)
  return names
end

--- Resolve the deduplicated list of themes in the given (or currently active) set(s)
---@param set_spec? string|string[]
---@return string[]
function M.active_themes(set_spec)
  local sets = M.config.sets
  local spec = set_spec ~= nil and set_spec or M.config.active_set
  local out = {}
  local seen = {}

  local function push_list(list)
    if type(list) ~= 'table' then
      return
    end
    for _, id in ipairs(list) do
      if type(id) == 'string' and id ~= '' and not seen[id] then
        seen[id] = true
        out[#out + 1] = id
      end
    end
  end

  if type(sets) == 'table' and next(sets) ~= nil then
    if spec == 'all' then
      for _, name in ipairs(M.set_names()) do
        push_list(sets[name])
      end
    elseif type(spec) == 'table' then
      for _, name in ipairs(spec) do
        push_list(sets[name])
      end
    elseif type(spec) == 'string' and sets[spec] then
      push_list(sets[spec])
    else
      -- Fallback to first available set
      local names = M.set_names()
      if names[1] then
        push_list(sets[names[1]])
      end
    end
  end

  if #out == 0 and type(M.config.themes) == 'table' then
    push_list(M.config.themes)
  end

  return out
end

---@param persisted table
---@param key string
---@param chosen string
local function record_last_theme(persisted, key, chosen)
  persisted = type(persisted) == 'table' and persisted or {}
  persisted.last_by_set = type(persisted.last_by_set) == 'table' and persisted.last_by_set or {}
  persisted.last_by_set[key] = chosen
  persisted.last_theme = chosen
  write_persisted_state(persisted)
end

---@param list string[]
---@param exclude? string
---@return string?
local function pick_random_from(list, exclude)
  if #list == 0 then
    return nil
  end
  math.randomseed(uv.hrtime() % 2147483647)
  local candidates = {}
  for _, id in ipairs(list) do
    if id ~= exclude then
      candidates[#candidates + 1] = id
    end
  end
  if #candidates == 0 then
    candidates = list
  end
  return candidates[math.random(1, #candidates)]
end

---@return string
local function pick_initial_theme_id()
  local list = M.active_themes()
  if #list == 0 then
    return M.config.default_theme or 'full/nord_snow'
  end

  local set_key = active_set_key()
  if M.config.mode == 'default' or #list == 1 then
    local def = M.config.default_theme
    if def and vim.tbl_contains(list, def) then
      return def
    end
    return list[1]
  end

  local persisted = read_persisted_state()
  local by_set = type(persisted.last_by_set) == 'table' and persisted.last_by_set or {}
  local last_id = by_set[set_key] or persisted.last_theme

  if M.config.mode == 'sequence' then
    local next_idx = 1
    for i, id in ipairs(list) do
      if id == last_id then
        next_idx = (i % #list) + 1
        break
      end
    end
    local chosen = list[next_idx]
    record_last_theme(persisted, set_key, chosen)
    return chosen
  end

  -- 'random' mode: draw randomly from active_set without repeating the previous startup theme
  local chosen = pick_random_from(list, last_id) or list[1]
  record_last_theme(persisted, set_key, chosen)
  return chosen
end

local SNACKS_HL_MAP = {
  Normal = { 'Normal', 'NormalFloat', 'SnacksDashboardNormal', 'SnacksDashboardTerminal' },
  Header = { 'SnacksDashboardHeader' },
  Icon = { 'SnacksDashboardIcon' },
  Key = { 'SnacksDashboardKey' },
  Desc = { 'SnacksDashboardDesc' },
  Title = { 'SnacksDashboardTitle' },
  Dir = { 'SnacksDashboardDir' },
  File = { 'SnacksDashboardFile' },
  Footer = { 'SnacksDashboardFooter' },
  Special = { 'SnacksDashboardSpecial' },
}

--- Return empty winhighlight: dashboard highlights are applied via a window-private highlight
--- namespace (`nvim_win_set_hl_ns`), preventing `Normal` contamination of lazy-loaded plugins
--- (bufferline, gitsigns, etc.) and `winhighlight` inheritance into floats/splits (fidget, etc.).
---@return string
function M.winhighlight()
  return ''
end

---@param theme BA.dashboard.Theme
---@param overrides? table<string, BA.dashboard.HlSpec>
function M.apply_highlights(theme, overrides)
  if not theme or type(theme.palette) ~= 'table' then
    return
  end
  local low_color = is_low_color_term()
  local function merged_spec(key)
    local base = theme.palette[key]
    local ov = overrides and overrides[key]
    if not ov then
      return base
    end
    if not base then
      return ov
    end
    return vim.tbl_extend('force', base, ov)
  end

  local bg_spec = merged_spec 'Normal' or {}
  local default_bg = bg_spec.bg
  local default_ctermbg = low_color and bg_spec.cterm16_bg or bg_spec.ctermbg

  -- Hide EndOfBuffer (~) cleanly against the dashboard background (window-private ns only)
  local eob_hl = {
    fg = default_bg,
    bg = default_bg,
    ctermfg = default_ctermbg,
    ctermbg = default_ctermbg,
  }
  vim.api.nvim_set_hl(hl_ns, 'BaDashEob', eob_hl)
  vim.api.nvim_set_hl(hl_ns, 'EndOfBuffer', eob_hl)

  for key, group in pairs(HL_MAP) do
    local spec = merged_spec(key)
    if spec then
      local hl = {
        fg = spec.fg,
        bg = spec.bg or default_bg,
        bold = spec.bold,
        italic = spec.italic,
        underline = spec.underline,
        ctermfg = low_color and (spec.cterm16_fg or spec.ctermfg) or spec.ctermfg,
        ctermbg = low_color and (spec.cterm16_bg or default_ctermbg) or (spec.ctermbg or default_ctermbg),
      }
      vim.api.nvim_set_hl(hl_ns, group, hl)
      local mapped = SNACKS_HL_MAP[key]
      if mapped then
        for _, target_group in ipairs(mapped) do
          vim.api.nvim_set_hl(hl_ns, target_group, hl)
        end
      end
    end
  end

  -- Allow themes to define extra surface/shading highlight groups (e.g. Fitolamp, KimonoIndigo -> BaDash*)
  for key, _ in pairs(theme.palette) do
    if not HL_MAP[key] then
      local spec = merged_spec(key)
      if type(spec) == 'table' then
        local hl = {
          fg = spec.fg,
          bg = spec.bg or default_bg,
          bold = spec.bold,
          italic = spec.italic,
          underline = spec.underline,
          ctermfg = low_color and (spec.cterm16_fg or spec.ctermfg) or spec.ctermfg,
          ctermbg = low_color and (spec.cterm16_bg or default_ctermbg) or (spec.ctermbg or default_ctermbg),
        }
        vim.api.nvim_set_hl(hl_ns, 'BaDash' .. key, hl)
      end
    end
  end
end

--- Update window-private dashboard highlights dynamically (e.g. sunset darkening) only if `theme_id` is active
---@param theme_id string
---@param overrides? table<string, BA.dashboard.HlSpec>
function M.update_theme_highlights(theme_id, overrides)
  if not (state.theme and state.theme.id == theme_id) then
    return
  end
  M.apply_highlights(state.theme, overrides)

  -- Mark the entire dashboard window dirty (including top/bottom frames & untouched sky rows)
  -- so frames, menu, and backdrop repaint together in the exact same atomic TUI flush.
  local wins = {}
  if state.dash and state.dash.win and vim.api.nvim_win_is_valid(state.dash.win) then
    wins[state.dash.win] = true
  end
  for win in pairs(state.hl_ns_wins) do
    if vim.api.nvim_win_is_valid(win) then
      wins[win] = true
    end
  end
  if vim.api.nvim__redraw then
    for win in pairs(wins) do
      pcall(vim.api.nvim__redraw, { win = win, valid = false, flush = false })
    end
  else
    pcall(vim.cmd.redraw)
  end
end

---@return BA.dashboard.Theme
function M.current()
  if not state.theme then
    local id = pick_initial_theme_id()
    state.theme_id = id
    local fallback = M.active_themes()[1] or M.config.default_theme or 'full/nord_snow'
    state.theme = load_theme(id) or load_theme(fallback)
    if state.theme then
      M.apply_highlights(state.theme)
    end
  end
  return assert(state.theme, 'ba.dashboard: failed to load default theme')
end

---@param id string
---@return boolean
function M.select(id)
  local theme = load_theme(id)
  if not theme then
    vim.notify(('Dashboard theme not found: %s'):format(id), vim.log.levels.WARN)
    return false
  end
  state.theme_id = id
  state.theme = theme
  state.quote_index = nil
  state.frame_idx = 1
  M.apply_highlights(theme)
  record_last_theme(read_persisted_state(), active_set_key(), id)
  local ok_snacks, snacks = pcall(require, 'snacks')
  if ok_snacks and snacks.dashboard then
    snacks.dashboard.update()
  end
  return true
end

--- Switch the active theme set (e.g. 'full', 'minimal', 'all', or { 'full', 'minimal' })
---@param set_spec string|string[]
---@return boolean
function M.set_active_set(set_spec)
  local list = M.active_themes(set_spec)
  if #list == 0 then
    vim.notify(('Dashboard theme set is empty or unknown: %s'):format(active_set_key(set_spec)), vim.log.levels.WARN)
    return false
  end
  M.config.active_set = set_spec
  local target
  if M.config.mode == 'random' then
    target = pick_random_from(list, state.theme_id) or list[1]
  else
    target = (M.config.default_theme and vim.tbl_contains(list, M.config.default_theme)) and M.config.default_theme or
        list[1]
  end
  return M.select(target)
end

--- Cycle to the next configured theme set (e.g. full -> minimal -> full)
function M.next_set()
  local names = M.set_names()
  if #names <= 1 then
    return
  end
  local cur = type(M.config.active_set) == 'string' and M.config.active_set or names[1]
  local next_idx = 1
  for i, name in ipairs(names) do
    if name == cur then
      next_idx = (i % #names) + 1
      break
    end
  end
  M.set_active_set(names[next_idx])
end

--- Draw a random theme from the active set (avoiding the current theme when possible)
function M.random()
  local list = M.active_themes()
  if #list == 0 then
    return
  end
  local chosen = pick_random_from(list, state.theme_id)
  if chosen then
    M.select(chosen)
  end
end

function M.prev()
  local list = M.active_themes()
  if not list or #list <= 1 then
    local theme = M.current()
    if theme.quotes and #theme.quotes > 1 then
      local cur_q = state.quote_index or 1
      state.quote_index = ((cur_q - 2) % #theme.quotes) + 1
      local ok_snacks, snacks = pcall(require, 'snacks')
      if ok_snacks and snacks.dashboard then
        snacks.dashboard.update()
      end
    end
    return
  end
  local cur = state.theme_id or list[1]
  local prev_idx = #list
  for i, id in ipairs(list) do
    if id == cur then
      prev_idx = ((i - 2) % #list) + 1
      break
    end
  end
  M.select(list[prev_idx])
end

function M.next()
  local list = M.active_themes()
  if not list or #list <= 1 then
    -- Still cycle the quote & re-apply cleanly when only one theme is in the active set
    local theme = M.current()
    if theme.quotes and #theme.quotes > 1 then
      state.quote_index = ((state.quote_index or 1) % #theme.quotes) + 1
      local ok_snacks, snacks = pcall(require, 'snacks')
      if ok_snacks and snacks.dashboard then
        snacks.dashboard.update()
      end
    end
    return
  end
  local cur = state.theme_id or list[1]
  local next_idx = 1
  for i, id in ipairs(list) do
    if id == cur then
      next_idx = (i % #list) + 1
      break
    end
  end
  M.select(list[next_idx])
end

function M.stop_animation()
  if state.timer then
    pcall(function()
      state.timer:stop()
      state.timer:close()
    end)
    state.timer = nil
  end
  state.layer_runtime = nil
  state.anim_extmarks = {}
  state.anim_row_sig = {}
end

---@param dash table
---@return BA.dashboard.WeatherBounds?
local function compute_weather_bounds(dash)
  if not (dash and dash.buf and dash.win and vim.api.nvim_buf_is_valid(dash.buf) and vim.api.nvim_win_is_valid(dash.win)) then
    return nil
  end
  local inner = state.frame_inner
  local bounds = inner and vim.deepcopy(inner)
      or {
        min_row = 0,
        max_row = math.min(vim.api.nvim_win_get_height(dash.win), vim.api.nvim_buf_line_count(dash.buf)) - 1,
        min_col = 0,
        max_col = vim.api.nvim_win_get_width(dash.win) - 1,
      }

  local theme = M.current()
  if state.art_pos and theme.art then
    local start_row = (state.art_pos[1] - 1) + (state.art_pad_top or 0)
    local line = vim.api.nvim_buf_get_lines(dash.buf, start_row, start_row + 1, false)[1]
    local start_col = state.art_start_col
    if not start_col and line then
      local first_non_ws = line:find('%S', math.max(1, state.art_pos[2] + 2))
      if first_non_ws then
        start_col = vim.fn.strdisplaywidth(line:sub(1, first_non_ws - 1))
      end
    end
    local init_lines = (theme.art.layers and type(theme.art.render) == 'function')
        and (function()
          local vals = {}
          for name, layer in pairs(theme.art.layers) do
            vals[name] = layer.states[1]
          end
          return theme.art.render(vals)
        end)()
        or (theme.art.frames and theme.art.frames[1])
    if start_col and init_lines then
      bounds.art_box = {
        top = start_row,
        bottom = start_row + #init_lines - 1,
        left = start_col,
        right = start_col + (theme.art.width or 40) - 1,
      }
    end
  end

  return bounds
end

local function start_weather()
  weather.stop()
  if not M.config.weather or not state.dash then
    return
  end
  local theme = M.current()
  if not theme.weather then
    return
  end
  local bounds = compute_weather_bounds(state.dash)
  if bounds then
    weather.start(state.dash, theme.weather, bounds)
  end
end

local function start_backdrop()
  backdrop.stop()
  if not state.dash then
    return
  end
  local theme = M.current()
  if not theme.backdrop then
    return
  end
  local bounds = compute_weather_bounds(state.dash)
  if bounds then
    backdrop.start(state.dash, theme.backdrop, bounds, M.config.animate)
  end
end

---@return boolean
function M.is_full_canvas()
  local theme = M.current()
  return theme.backdrop ~= nil and theme.art == nil
end

---@param enabled boolean
function M.set_weather(enabled)
  M.config.weather = enabled and true or false
  if M.config.weather then
    start_weather()
  else
    weather.stop()
  end
end

function M.toggle_weather()
  M.set_weather(not M.config.weather)
end

---@param lines BA.dashboard.Segment[][]
---@return snacks.dashboard.Text[]
local function lines_to_snacks_text(lines)
  local out = {}
  for row_idx, segments in ipairs(lines) do
    for _, seg in ipairs(segments) do
      out[#out + 1] = { seg[1], hl = seg.hl }
    end
    if row_idx < #lines then
      out[#out + 1] = { '\n' }
    end
  end
  return out
end

---@param buf integer
---@return { top: integer, bottom: integer, left: integer, right: integer }?
local function measure_content_bounds(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local top, bottom, left, right
  for i, line in ipairs(lines) do
    local first_non_ws = line:find '%S'
    if first_non_ws then
      local row0 = i - 1
      top = top or row0
      bottom = row0
      local leading = line:sub(1, first_non_ws - 1)
      local trimmed = line:gsub('%s+$', '')
      local lcol = vim.fn.strdisplaywidth(leading)
      local rcol = vim.fn.strdisplaywidth(trimmed)
      left = left and math.min(left, lcol) or lcol
      right = right and math.max(right, rcol) or rcol
    end
  end
  if not top then
    return nil
  end
  return { top = top, bottom = bottom, left = left, right = right }
end

---@param segments BA.dashboard.Segment[]
---@return table[]
local function to_virt_text(segments)
  local vt = {}
  for _, seg in ipairs(segments) do
    vt[#vt + 1] = { seg[1], seg.hl or 'BaDashFrame' }
  end
  return vt
end

---@param dash table
local function render_outer_frame(dash)
  state.frame_inner = nil
  if not M.config.frame or not dash or not dash.buf or not dash.win then
    return
  end
  if not (vim.api.nvim_buf_is_valid(dash.buf) and vim.api.nvim_win_is_valid(dash.win)) then
    return
  end

  local theme = M.current()
  local frame = theme.frame
  if not frame or type(frame.render) ~= 'function' then
    return
  end

  vim.api.nvim_buf_clear_namespace(dash.buf, frame_ns, 0, -1)

  local bounds = measure_content_bounds(dash.buf)
  if not bounds then
    return
  end

  local win_w = vim.api.nvim_win_get_width(dash.win)
  local win_h = vim.api.nvim_win_get_height(dash.win)

  -- Probe rail width with a minimal layout call
  local probe = frame.render { width = 20, height = 5, top_label = frame.top_label, bottom_label = frame.bottom_label }
  local rail_w = probe.rail_width or 3

  local frame_top, frame_bottom, frame_left, total_w
  local anchor = frame.anchor or 'window'

  if anchor == 'window' then
    local mx = frame.edge_margin_x ~= nil and frame.edge_margin_x or 2
    local my = frame.edge_margin_y ~= nil and frame.edge_margin_y or 1

    -- Tighten outer margin toward window edges if content sits close to the border
    if my >= bounds.top then
      my = math.max(0, bounds.top - 1)
    end
    frame_top = my
    frame_bottom = win_h - 1 - my
    if frame_bottom <= bounds.bottom then
      frame_bottom = math.min(win_h - 1, bounds.bottom + 1)
    end

    if mx + rail_w >= bounds.left or (win_w - mx - rail_w) <= bounds.right then
      mx = 0
    end
    frame_left = mx
    total_w = win_w - (mx * 2)

    -- Ensure the frame still wraps all content cleanly without overlapping it
    if
        frame_top >= bounds.top
        or frame_bottom <= bounds.bottom
        or (frame_left + rail_w) > bounds.left
        or (frame_left + total_w - rail_w) < bounds.right
    then
      return
    end
  else
    local pad_x = frame.pad_x or 3
    local pad_y = frame.pad_y or 1
    if bounds.top < pad_y + 1 then
      pad_y = math.max(0, bounds.top - 1)
    end
    if bounds.left < pad_x + rail_w then
      pad_x = math.max(1, bounds.left - rail_w)
    end
    frame_top = bounds.top - pad_y - 1
    frame_bottom = bounds.bottom + pad_y + 1
    frame_left = bounds.left - pad_x - rail_w
    local inner_w = (bounds.right - bounds.left) + (pad_x * 2)
    total_w = inner_w + (rail_w * 2)
  end

  local total_h = (frame_bottom - frame_top) + 1

  -- Skip outer frame cleanly if terminal is too small
  if frame_top < 0 or frame_left < 0 or (frame_left + total_w) > win_w or frame_bottom >= win_h or total_h < 3 then
    return
  end

  -- Ensure buffer (and dash.lines, which Snacks uses in CursorMoved/find) has enough rows
  -- for the bottom border without shifting any existing item row indices.
  local line_count = vim.api.nvim_buf_line_count(dash.buf)
  if frame_bottom >= line_count then
    local extra = {}
    for _ = 1, (frame_bottom - line_count + 1) do
      extra[#extra + 1] = ''
    end
    local was_modifiable = vim.bo[dash.buf].modifiable
    vim.bo[dash.buf].modifiable = true
    vim.api.nvim_buf_set_lines(dash.buf, line_count, line_count, false, extra)
    vim.bo[dash.buf].modifiable = was_modifiable
  end
  if type(dash.lines) == 'table' then
    local total_lines = vim.api.nvim_buf_line_count(dash.buf)
    for i = #dash.lines + 1, total_lines do
      dash.lines[i] = ''
    end
  end

  local rendered = frame.render {
    width = total_w,
    height = total_h,
    top_label = frame.top_label,
    bottom_label = frame.bottom_label,
  }

  -- Top & bottom beams
  vim.api.nvim_buf_set_extmark(dash.buf, frame_ns, frame_top, 0, {
    virt_text = to_virt_text(rendered.top),
    virt_text_win_col = frame_left,
    hl_mode = 'replace',
    priority = 120,
  })
  vim.api.nvim_buf_set_extmark(dash.buf, frame_ns, frame_bottom, 0, {
    virt_text = to_virt_text(rendered.bottom),
    virt_text_win_col = frame_left,
    hl_mode = 'replace',
    priority = 120,
  })

  -- Left & right vertical rails
  local right_col = frame_left + total_w - rail_w
  for row = frame_top + 1, frame_bottom - 1 do
    local rel = row - frame_top
    vim.api.nvim_buf_set_extmark(dash.buf, frame_ns, row, 0, {
      virt_text = to_virt_text(rendered.left(rel)),
      virt_text_win_col = frame_left,
      hl_mode = 'replace',
      priority = 120,
    })
    vim.api.nvim_buf_set_extmark(dash.buf, frame_ns, row, 0, {
      virt_text = to_virt_text(rendered.right(rel)),
      virt_text_win_col = right_col,
      hl_mode = 'replace',
      priority = 120,
    })
  end

  state.frame_inner = {
    min_row = frame_top + 1,
    max_row = frame_bottom - 1,
    min_col = frame_left + rail_w,
    max_col = right_col - 1,
  }
end

---@param segments BA.dashboard.Segment[]
---@return string
local function row_signature(segments)
  local parts = {}
  for i, seg in ipairs(segments) do
    parts[i] = (seg.hl or '') .. ':' .. seg[1]
  end
  return table.concat(parts, '\0')
end

---@param art BA.dashboard.ArtSpec
---@return BA.dashboard.Segment[][]?
local function initial_art_lines(art)
  if art.layers and type(art.render) == 'function' then
    local vals = {}
    for name, layer in pairs(art.layers) do
      vals[name] = layer.states[1]
    end
    return art.render(vals)
  end
  if art.frames and art.frames[1] then
    return art.frames[1]
  end
  return nil
end

---@param layer BA.dashboard.AnimLayer
---@param idx integer
---@return integer
local function layer_duration(layer, idx)
  local iv = layer.interval_ms
  if type(iv) == 'table' then
    return math.max(100, iv[((idx - 1) % #iv) + 1] or 1000)
  end
  return math.max(100, iv or 1000)
end

---@param dash table
---@param pos { [1]: integer, [2]: integer }
---@param frame_lines BA.dashboard.Segment[][]
local function draw_art_frame(dash, pos, frame_lines)
  if not (dash and dash.buf and vim.api.nvim_buf_is_valid(dash.buf)) then
    return
  end
  local start_row = (pos[1] - 1) + (state.art_pad_top or 0)
  local start_col = state.art_start_col
  if not start_col then
    local line = vim.api.nvim_buf_get_lines(dash.buf, start_row, start_row + 1, false)[1]
    if not line then
      return
    end
    local first_non_ws = line:find('%S', math.max(1, pos[2] + 2))
    if first_non_ws then
      start_col = vim.fn.strdisplaywidth(line:sub(1, first_non_ws - 1))
    else
      local pane_col = vim.fn.strdisplaywidth(line:sub(1, pos[2] + 1))
      local theme = M.current()
      local art_w = (theme.art and theme.art.width) or 40
      local pane_w = (dash.opts and dash.opts.width) or 60
      start_col = pane_col + math.max(0, math.floor((pane_w - art_w) / 2))
    end
    state.art_start_col = start_col
  end

  local line_count = vim.api.nvim_buf_line_count(dash.buf)
  for i, segments in ipairs(frame_lines) do
    local row = start_row + i - 1
    if row < line_count then
      local sig = row_signature(segments)
      if state.anim_row_sig[row] ~= sig then
        state.anim_row_sig[row] = sig
        state.anim_extmarks[row] = vim.api.nvim_buf_set_extmark(dash.buf, anim_ns, row, 0, {
          id = state.anim_extmarks[row],
          virt_text = to_virt_text(segments),
          virt_text_win_col = start_col,
          hl_mode = 'replace',
          priority = 130,
        })
      end
    end
  end
end

local function start_animation()
  M.stop_animation()
  if not M.config.animate then
    return
  end
  local theme = M.current()
  local art = theme.art
  if not (art and state.dash and state.art_pos) then
    return
  end

  local dash = state.dash
  local pos = state.art_pos

  local function is_alive()
    return dash.buf
        and vim.api.nvim_buf_is_valid(dash.buf)
        and dash.win
        and vim.api.nvim_win_is_valid(dash.win)
        and vim.api.nvim_win_get_buf(dash.win) == dash.buf
  end

  -- Seed row signatures with the initial rendered lines so only mutated rows redraw
  local init_lines = initial_art_lines(art)
  if init_lines then
    local start_row = (pos[1] - 1) + (state.art_pad_top or 0)
    for i, segments in ipairs(init_lines) do
      state.anim_row_sig[start_row + i - 1] = row_signature(segments)
    end
  end

  -- Multi-rate independent layers (event-driven: wakes only when a layer is due)
  if art.layers and type(art.render) == 'function' then
    local now = uv.now()
    local runtime = {}
    local has_animated = false
    for name, layer in pairs(art.layers) do
      if layer.states and #layer.states > 1 then
        has_animated = true
        local first_wait = layer.initial_delay_ms or layer_duration(layer, 1)
        runtime[name] = { idx = 1, due = now + first_wait }
      end
    end
    if not has_animated then
      return
    end
    state.layer_runtime = runtime

    local timer = uv.new_timer()
    if not timer then
      return
    end
    state.timer = timer

    local function schedule_next()
      if not state.timer or not state.layer_runtime then
        return
      end
      local cur = uv.now()
      local next_due = math.huge
      for _, rt in pairs(state.layer_runtime) do
        if rt.due < next_due then
          next_due = rt.due
        end
      end
      local delay = math.max(50, next_due - cur)
      timer:start(
        delay,
        0,
        vim.schedule_wrap(function()
          if not is_alive() or not state.layer_runtime then
            M.stop_animation()
            return
          end
          local t = uv.now()
          local changed = false
          local vals = {}
          for name, layer in pairs(art.layers) do
            local rt = state.layer_runtime[name]
            if rt then
              if t >= rt.due then
                rt.idx = (rt.idx % #layer.states) + 1
                rt.due = t + layer_duration(layer, rt.idx)
                changed = true
              end
              vals[name] = layer.states[rt.idx]
            else
              vals[name] = layer.states[1]
            end
          end
          if changed then
            draw_art_frame(dash, pos, art.render(vals))
          end
          schedule_next()
        end)
      )
    end

    schedule_next()
    return
  end

  -- Simple uniform flipbook fallback
  if not (art.frames and #art.frames > 1) then
    return
  end

  local interval = art.interval_ms or 1200
  state.frame_idx = 1

  local timer = uv.new_timer()
  if not timer then
    return
  end
  state.timer = timer

  timer:start(
    interval,
    interval,
    vim.schedule_wrap(function()
      if not is_alive() then
        M.stop_animation()
        return
      end
      state.frame_idx = (state.frame_idx % #art.frames) + 1
      draw_art_frame(dash, pos, art.frames[state.frame_idx])
    end)
  )
end

---@param dash? table
local function resolve_active_dashboard(dash)
  if dash and dash.buf and vim.api.nvim_buf_is_valid(dash.buf) then
    return dash
  end
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype == 'snacks_dashboard' then
    return { buf = buf, win = vim.api.nvim_get_current_win() }
  end
  return nil
end

--- Header section generator for Snacks.dashboard
function M.header_section()
  return function(dash)
    state.dash = dash
    local theme = M.current()
    M.apply_highlights(theme)

    local lines = {}
    for _, row in ipairs(theme.header) do
      lines[#lines + 1] = row
    end
    if theme.subtitle then
      lines[#lines + 1] = { { '', hl = 'BaDashNormal' } }
      lines[#lines + 1] = theme.subtitle
    end

    return {
      align = 'center',
      padding = 1,
      text = lines_to_snacks_text(lines),
    }
  end
end

--- Pane 2 living ASCII art section generator for Snacks.dashboard
function M.art_section()
  return function(dash)
    state.dash = dash
    local theme = M.current()
    local art = theme.art
    local first_frame = art and initial_art_lines(art) or nil
    if not first_frame then
      return {}
    end
    if vim.api.nvim_win_get_width(dash.win) < M.config.pane2_min_cols then
      state.art_pos = nil
      return {}
    end

    local pad_top = 0
    return {
      pane = 2,
      align = 'center',
      padding = { 1, pad_top },
      text = lines_to_snacks_text(first_frame),
      render = function(d, pos)
        state.dash = d
        state.art_pos = pos
        state.art_pad_top = pad_top
        state.art_start_col = nil
      end,
    }
  end
end

--- Theme quote / flavor line for footer
function M.footer_section()
  return function()
    local theme = M.current()
    local quotes = theme.quotes
    if not quotes or #quotes == 0 then
      return {}
    end
    if not state.quote_index then
      math.randomseed(uv.hrtime() % 2147483647)
      state.quote_index = math.random(1, #quotes)
    end
    local quote = quotes[((state.quote_index - 1) % #quotes) + 1]
    return {
      align = 'center',
      padding = { 0, 1 },
      text = {
        { '~ ',  hl = 'BaDashFrameAccent' },
        { quote, hl = 'BaDashFooter' },
        { ' ~',  hl = 'BaDashFrameAccent' },
      },
    }
  end
end

--- Resolve an icon: Nerd Font when enabled, otherwise theme ASCII icon -> BA.config.icons fallback
---@param name string
---@return string
function M.icon(name)
  if vim.g.have_nerd_font then
    return BA.config.icons.dashboard[name] or '*'
  end
  local theme = M.current()
  if theme.icons and theme.icons[name] then
    return theme.icons[name]
  end
  return BA.config.icons.dashboard[name] or '*'
end

---@return string
function M.startup_icon()
  if vim.g.have_nerd_font then
    return '⚡ '
  end
  local theme = M.current()
  return theme.startup_icon or '* '
end

---@param win integer
local function apply_winhighlight(win)
  if not (win and vim.api.nvim_win_is_valid(win)) then
    return
  end
  if state.saved_fillchars[win] == nil then
    local cur_fc = vim.wo[win].fillchars or ''
    state.saved_fillchars[win] = cur_fc == 'eob: ' and '' or cur_fc
  end
  state.hl_ns_wins[win] = true
  vim.api.nvim_win_set_hl_ns(win, hl_ns)
  vim.wo[win].fillchars = 'eob: '
end

--- True when the current tabpage contains only non-floating snacks_dashboard window(s).
--- (Floating pickers/popups on top of the startup dashboard do not count as normal windows.)
---@return boolean
local function is_only_nonfloating_dashboard()
  local found = false
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(w) then
      local cfg = vim.api.nvim_win_get_config(w)
      if not cfg or (cfg.relative or '') == '' then
        local b = vim.api.nvim_win_get_buf(w)
        if not vim.api.nvim_buf_is_valid(b) or vim.bo[b].filetype ~= 'snacks_dashboard' then
          return false
        end
        found = true
      end
    end
  end
  return found
end

--- Hide global statusline & cmdheight while the startup dashboard occupies the main
--- non-floating window so Frame 1 launches at full terminal height with zero bottom bar
--- and zero post-VeryLazy resize/jump when noice.nvim / lualine.nvim finish loading.
local function sync_chrome_for_dashboard()
  if state.chrome_guard then
    return
  end
  if is_only_nonfloating_dashboard() then
    local cur_ls = vim.o.laststatus
    if cur_ls ~= 0 then
      if state.saved_laststatus == nil then
        state.saved_laststatus = cur_ls
      end
      state.chrome_guard = true
      vim.o.laststatus = 0
      state.chrome_guard = false
    elseif state.saved_laststatus == nil then
      local lualine_ls = vim.g.lualine_laststatus
      if type(lualine_ls) == 'number' and lualine_ls > 0 then
        state.saved_laststatus = lualine_ls
      end
    end

    local cur_ch = vim.o.cmdheight
    if cur_ch ~= 0 then
      if state.saved_cmdheight == nil then
        state.saved_cmdheight = cur_ch
      end
      state.chrome_guard = true
      vim.o.cmdheight = 0
      state.chrome_guard = false
    end
  else
    if state.saved_laststatus ~= nil then
      local target_ls = state.saved_laststatus
      state.saved_laststatus = nil
      if vim.o.laststatus == 0 then
        state.chrome_guard = true
        vim.o.laststatus = target_ls
        state.chrome_guard = false
        pcall(vim.cmd, 'redrawstatus')
      end
    end
    if state.saved_cmdheight ~= nil then
      local target_ch = state.saved_cmdheight
      state.saved_cmdheight = nil
      -- If noice.nvim is loaded, it owns cmdheight = 0 via ext_messages; only restore otherwise.
      if not package.loaded['noice'] and vim.o.cmdheight == 0 then
        state.chrome_guard = true
        vim.o.cmdheight = target_ch
        state.chrome_guard = false
      end
    end
  end
end

---@param win integer
local function restore_winhighlight(win)
  if not win then
    return
  end
  local had_ns = state.hl_ns_wins[win]
  local prev_fc = state.saved_fillchars[win]
  state.hl_ns_wins[win] = nil
  state.saved_fillchars[win] = nil
  if vim.api.nvim_win_is_valid(win) then
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype ~= 'snacks_dashboard' then
      if had_ns then
        pcall(vim.api.nvim_win_set_hl_ns, win, 0)
      end
      -- Only restore fillchars on windows that were actually owned by the dashboard
      if prev_fc ~= nil then
        vim.wo[win].fillchars = prev_fc
      end
    end
  end
end

--- Ensure only snacks_dashboard windows have `hl_ns` attached, and every other window stays on ns 0.
local function sync_all_win_hl_ns()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == 'snacks_dashboard' then
        apply_winhighlight(win)
      elseif state.hl_ns_wins[win] or state.saved_fillchars[win] ~= nil then
        restore_winhighlight(win)
      end
    end
  end
  -- Prune closed window ids
  for win in pairs(state.hl_ns_wins) do
    if not vim.api.nvim_win_is_valid(win) then
      state.hl_ns_wins[win] = nil
      state.saved_fillchars[win] = nil
    end
  end
end

---@param buf integer
local function bind_in_place_keymaps(buf)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then
    return
  end
  local opts = { buffer = buf, nowait = true, silent = true }
  if #M.active_themes() > 1 then
    vim.keymap.set('n', 't', function()
      M.next()
    end, vim.tbl_extend('force', opts, { desc = 'Dashboard: Next Theme' }))
    vim.keymap.set('n', 'T', function()
      M.prev()
    end, vim.tbl_extend('force', opts, { desc = 'Dashboard: Previous Theme' }))
    vim.keymap.set('n', 'R', function()
      M.random()
    end, vim.tbl_extend('force', opts, { desc = 'Dashboard: Random Theme' }))
  end
  if #M.set_names() > 1 then
    vim.keymap.set('n', 'S', function()
      M.next_set()
    end, vim.tbl_extend('force', opts, { desc = 'Dashboard: Switch Set' }))
  end
  vim.keymap.set('n', 'w', function()
    M.toggle_weather()
  end, vim.tbl_extend('force', opts, { desc = 'Dashboard: Toggle Wind' }))
end

---@param opts? table
function M.setup(opts)
  if opts then
    local custom_sets = opts.sets
    M.config = vim.tbl_deep_extend('force', M.config, opts)
    if custom_sets ~= nil then
      M.config.sets = custom_sets
    end
  end

  -- Load initial theme and define BaDash* highlights early
  M.current()

  if state.setup_done then
    return
  end
  state.setup_done = true

  local group = vim.api.nvim_create_augroup('ba_dashboard_theme', { clear = true })

  -- Re-apply BaDash* highlights whenever the global editor colorscheme changes
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = group,
    callback = function()
      if state.theme then
        M.apply_highlights(state.theme)
      end
    end,
  })

  -- Ensure normal buffers, splits, and floats never inherit dashboard highlights
  vim.api.nvim_create_autocmd({ 'BufWinEnter', 'WinEnter', 'TabEnter' }, {
    group = group,
    callback = function()
      sync_all_win_hl_ns()
      sync_chrome_for_dashboard()
    end,
  })
  vim.api.nvim_create_autocmd('WinNew', {
    group = group,
    callback = function()
      -- Never let a newly created split/float inherit the dashboard's window-private hl_ns
      local win = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_is_valid(win) then
        local buf = vim.api.nvim_win_get_buf(win)
        if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= 'snacks_dashboard' then
          pcall(vim.api.nvim_win_set_hl_ns, win, 0)
        end
      end
    end,
  })

  local function enforce_dashboard_chrome(sync_now)
    if state.chrome_guard then
      return
    end
    local function apply()
      if not is_only_nonfloating_dashboard() then
        return
      end
      if vim.o.laststatus == 0 and vim.o.cmdheight == 0 then
        return
      end
      local dash = resolve_active_dashboard(state.dash)
      sync_chrome_for_dashboard()
      if dash and dash.update and dash.win and vim.api.nvim_win_is_valid(dash.win) then
        local new_h = vim.api.nvim_win_get_height(dash.win)
        local rendered_h = dash._size and dash._size.height or nil
        if rendered_h ~= new_h then
          pcall(dash.update, dash)
        end
      end
    end
    if sync_now then
      apply()
    else
      vim.schedule(apply)
    end
  end

  -- Keep statusline/cmdheight hidden if a lazy-loaded plugin (e.g. lualine on VeryLazy)
  -- restores vim.o.laststatus while the startup non-floating dashboard is still active.
  -- Run synchronously on LazyLoad (after plugin setup has completed) so no intermediate
  -- frame with a bottom bar is ever painted; keep deferred fallback for OptionSet/VeryLazy.
  vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = 'LazyLoad',
    callback = function(ev)
      if ev.data == 'noice.nvim' then
        state.saved_cmdheight = nil
      end
      enforce_dashboard_chrome(true)
    end,
  })
  vim.api.nvim_create_autocmd('OptionSet', {
    group = group,
    pattern = 'laststatus',
    callback = function()
      enforce_dashboard_chrome(false)
    end,
  })
  vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = 'VeryLazy',
    callback = function()
      enforce_dashboard_chrome(false)
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = 'SnacksDashboardUpdatePre',
    callback = function()
      -- Attach window-private hl_ns and hide chrome BEFORE Snacks computes self._size & renders Frame 1
      sync_all_win_hl_ns()
      sync_chrome_for_dashboard()
      M.stop_animation()
      backdrop.stop()
      weather.stop()
      state.art_pos = nil
      state.art_start_col = nil
      state.frame_inner = nil
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = 'SnacksDashboardUpdatePost',
    callback = function()
      local dash = resolve_active_dashboard(state.dash)
      if not dash then
        return
      end
      state.dash = dash
      M.apply_highlights(M.current())
      apply_winhighlight(dash.win)
      sync_chrome_for_dashboard()
      bind_in_place_keymaps(dash.buf)
      render_outer_frame(dash)
      start_backdrop()
      start_animation()
      start_weather()
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    group = group,
    pattern = 'SnacksDashboardClosed',
    callback = function()
      M.stop_animation()
      backdrop.stop()
      weather.stop()
      local dash = state.dash
      if dash then
        if dash.buf and vim.api.nvim_buf_is_valid(dash.buf) then
          pcall(vim.api.nvim_buf_clear_namespace, dash.buf, frame_ns, 0, -1)
          pcall(vim.api.nvim_buf_clear_namespace, dash.buf, anim_ns, 0, -1)
        end
        if dash.win then
          local win = dash.win
          vim.schedule(function()
            restore_winhighlight(win)
          end)
        end
      end
      state.dash = nil
      state.art_pos = nil
      state.art_start_col = nil
      state.frame_inner = nil
      vim.schedule(function()
        sync_chrome_for_dashboard()
      end)
    end,
  })
end

return M
