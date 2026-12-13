-- Full-Canvas Theme: Doomer Winter (Khrushchevkas, Panelka Lights & 03:17 Snowy Dvor)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal prefab concrete-panel seam frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function panel_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===+===---'
  ---@param n integer
  ---@param offset integer
  ---@return BA.dashboard.Segment[]
  local function fill(n, offset)
    local segs = {}
    local buf = {}
    local cur_hl = nil
    for i = 1, n do
      local idx = ((i - 1 + offset) % #pattern) + 1
      local ch = pattern:sub(idx, idx)
      local hl = ch == '+' and 'BaDashFrameAccent' or (ch == '-' and 'BaDashFrameGrain' or 'BaDashFrame')
      if hl ~= cur_hl then
        if #buf > 0 then
          segs[#segs + 1] = { table.concat(buf), hl = cur_hl }
          buf = {}
        end
        cur_hl = hl
      end
      buf[#buf + 1] = ch
    end
    if #buf > 0 then
      segs[#segs + 1] = { table.concat(buf), hl = cur_hl }
    end
    return segs
  end

  local out = { { left_cap, hl = 'BaDashFrameAccent' } }
  if label and #label > 0 and #label + 4 <= inner then
    local plaque = '[ ' .. label .. ' ]'
    local rem = inner - #plaque
    local left_n = math.floor(rem / 2)
    local right_n = rem - left_n
    vim.list_extend(out, fill(left_n, 0))
    out[#out + 1] = { plaque, hl = 'BaDashFrameAccent' }
    vim.list_extend(out, fill(right_n, left_n))
  else
    vim.list_extend(out, fill(inner, 0))
  end
  out[#out + 1] = { right_cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Draw a Soviet concrete prefab building (khrushchevka or tall panelka) with lit/dark apartment windows
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param bottom_y integer
---@param cols integer number of window columns (each cell is 4 chars wide)
---@param floors integer number of floors (each floor is 2 rows tall)
---@param lit_map table<string, 'warm'|'tv'|'dim'> keyed by "floor:col"
---@param opts? { antenna?: boolean, elevator_box?: boolean, entrance_col?: integer, entrance_lamp?: string }
local function draw_panelka(canvas, x, bottom_y, cols, floors, lit_map, opts)
  opts = opts or {}
  local w = cols * 4 + 1
  local h = floors * 2 + 1
  local top_y = bottom_y - h + 1

  -- Rooftop TV antenna / elevator machine room
  if opts.elevator_box and w >= 11 then
    local ex = x + math.floor((w - 7) / 2)
    canvas:put(ex, top_y - 2, '+-----+', 'BaDashFrameGrain', true)
    canvas:put(ex, top_y - 1, '| === |', 'BaDashFrameGrain', true)
  end
  if opts.antenna then
    local ax = x + 3
    canvas:put(ax - 1, top_y - 3, '-+-', 'BaDashFrameGrain')
    canvas:put(ax,     top_y - 2, '|', 'BaDashFrameGrain')
    canvas:put(ax - 1, top_y - 1, '/|\\', 'BaDashFrameGrain')
  end

  -- Snow-covered flat concrete roof slab
  canvas:put(x, top_y, string.rep('=', w), 'BaDashDesc', true)

  -- Prefab panel stories (top floor = floors, ground floor = 1)
  for f = floors, 1, -1 do
    local row_w = top_y + (floors - f) * 2 + 1
    local row_s = row_w + 1

    -- Window row
    canvas:put(x, row_w, '|', 'BaDashArt1', true)
    for c = 1, cols do
      local cx = x + (c - 1) * 4 + 1
      local is_door = (f == 1 and opts.entrance_col == c)
      if is_door then
        canvas:put(cx, row_w, ' ' .. (opts.entrance_lamp or '*') .. ' |', 'BaDashArt4', true)
        canvas:put(cx + 3, row_w, '|', 'BaDashArt1', true)
      else
        local state = lit_map[f .. ':' .. c]
        if state == 'warm' then
          canvas:put(cx, row_w, '[#]', 'BaDashArt3', true)
        elseif state == 'dim' then
          canvas:put(cx, row_w, '[:]', 'BaDashArt4', true)
        elseif state == 'tv' then
          canvas:put(cx, row_w, '[~]', 'BaDashArtDim', true)
        elseif state == 'violet' then
          canvas:put(cx, row_w, '[#]', 'BaDashFitolamp', true)
        else
          canvas:put(cx, row_w, '[ ]', 'BaDashFrameGrain', true)
        end
        canvas:put(cx + 3, row_w, '|', 'BaDashArt1', true)
      end
    end

  -- Concrete horizontal seam / ground entrance doorway
    if f == 1 then
      canvas:put(x, row_s, '+' .. string.rep('-', w - 2) .. '+', 'BaDashArt1', true)
      if opts.entrance_col then
        local dx = x + (opts.entrance_col - 1) * 4 + 1
        canvas:put(dx, row_s, '|_|', 'BaDashFrame', true)
      end
    else
      local seam = '+' .. string.rep('---+', cols)
      canvas:put(x, row_s, seam, 'BaDashFrameGrain', true)
    end
  end
end

--- Build the Soviet 03:17 night-bus arrival, boarding, departure & commuter loop timeline.
--- Cycles through three atmospheric vignettes (~72-78s between buses, calm ~4.2 cols/s walks):
---   Cycle 1: While Guy A smokes at the stop, Guy B walks from the LEFT khrushchevka and arrives
---            just after Bus 1 takes Guy A; Guy B freezes/flaps arms while a neighbor visits the kiosk.
---   Cycle 2: Bus 2 takes Guy B -> quiet empty stop -> Guy C walks from the RIGHT panelka & smokes.
---   Cycle 3: While Guy C smokes, Guy D walks from the LEFT khrushchevka to the [24h] kiosk, buys
---            & lights a cigarette, and walks smoking across the courtyard just after Bus 3 leaves.
---@return { states: table[], intervals: integer[] }
local function build_bus_timeline()
  local states = {}
  local intervals = {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end

  local approach_p = {
    0.00, 0.06, 0.13, 0.20, 0.27, 0.34, 0.41, 0.48, 0.55, 0.62, 0.69, 0.76,
    0.82, 0.87, 0.91, 0.95, 0.98, 1.00,
  }
  local approach_ms = {
    180, 180, 180, 180, 180, 180, 180, 180, 180, 180, 180, 180,
    200, 230, 270, 320, 380, 460,
  }
  local depart_p = { 0.04, 0.10, 0.18, 0.28, 0.39, 0.51, 0.63, 0.76, 0.89, 1.00 }
  local depart_ms = { 400, 310, 240, 200, 180, 180, 180, 180, 180, 180 }

  -- =========================================================================
  -- CYCLE 1: Guy A waits -> Guy B calmly walks from LEFT building -> misses bus
  -- =========================================================================

  -- 1a. Initial quiet wait at the bus stop (Guy A smoking)
  push({ phase = 'wait', guy = 'smoking' }, 14000)

  -- 1b. Guy B steps out of the left khrushchevka and walks calmly (~3.8 cols/s) toward the stop
  local pre_n = 20
  for i = 1, pre_n do
    local wt = ((i - 1) / pre_n) * 0.40 -- 0.00 -> 0.38
    push({
      phase = 'wait',
      guy = 'smoking',
      walker = { from = 'left', t = wt, stride = (i % 2 == 1) },
    }, 480)
  end

  -- 1c. Bus approaches from the left, overtaking Guy B on the snowy road while he keeps walking steadily
  for i = 1, #approach_p do
    local wt = 0.40 + ((i - 1) / (#approach_p - 1)) * 0.16 -- 0.40 -> 0.56 (~3.8 cols/s)
    push({
      phase = 'approach',
      p = approach_p[i],
      guy = 'smoking',
      wheel = (i % 2 == 1) and '(@)' or '(o)',
      brake = (i >= 14),
      doors_open = false,
      boarded = false,
      exhaust = (i % 3 == 0),
      walker = { from = 'left', t = wt, stride = (math.floor((i - 1) / 3) % 2 == 0) },
    }, approach_ms[i])
  end

  -- 1d. Bus halts at the stop, doors open, Guy A boards & disappears while Guy B walks steadily past center
  push({
    phase = 'stopped', p = 1.0, guy = 'waiting_close', wheel = '(@)',
    brake = true, doors_open = false, boarded = false, exhaust = true,
    walker = { from = 'left', t = 0.58, stride = true },
  }, 500)
  push({
    phase = 'stopped', p = 1.0, guy = 'boarding', wheel = '(@)',
    brake = true, doors_open = true, boarded = false, exhaust = false,
    walker = { from = 'left', t = 0.61, stride = false },
  }, 900)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = true, doors_open = true, boarded = true, exhaust = false,
    walker = { from = 'left', t = 0.64, stride = true },
  }, 650)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = false, doors_open = false, boarded = true, exhaust = true,
    walker = { from = 'left', t = 0.67, stride = false },
  }, 550)

  -- 1e. Bus pulls away with Guy A aboard while Guy B continues walking calmly toward the stop
  for i = 1, #depart_p do
    local wt = 0.69 + ((i - 1) / (#depart_p - 1)) * 0.08 -- 0.69 -> 0.77 (~3.5 cols/s)
    push({
      phase = 'depart',
      p = depart_p[i],
      guy = 'gone',
      wheel = (i % 2 == 1) and '(o)' or '(@)',
      brake = false,
      doors_open = false,
      boarded = true,
      exhaust = (i <= 4 or i % 2 == 0),
      walker = { from = 'left', t = wt, stride = (math.floor((i - 1) / 3) % 2 == 0) },
    }, depart_ms[i])
  end

  -- 1f. Guy B finishes his calm walk to the now-empty stop (non-smoker: freezes & warms hands!)
  local post_n = 13
  for i = 1, post_n do
    local wt = 0.79 + ((i - 1) / (post_n - 1)) * 0.21 -- 0.79 -> 1.00 (~3.5 cols/s)
    push({
      phase = 'empty',
      guy = 'gone',
      walker = { from = 'left', t = wt, stride = (i % 2 == 1) },
    }, 480)
  end
  push({ phase = 'wait', guy = 'waiting_close', persona = 'cold' }, 800)

  -- 1g. Long quiet night wait (Guy B freezing at the stop: flaps arms & blows cold breath steam)
  -- Meanwhile, a neighbor from the left khrushchevka strolls calmly to the [24h] kiosk and back home.
  push({ phase = 'wait', guy = 'cold', persona = 'cold' }, 12000)

  local walk_n = 22
  for i = 1, walk_n do
    local t = (i - 1) / (walk_n - 1)
    push({
      phase = 'wait',
      guy = 'cold',
      persona = 'cold',
      kiosk_man = { t = t, pose = (math.floor((i - 1) / 2) % 2 == 0) and 'step_a' or 'step_b' },
    }, 390)
  end
  push({ phase = 'wait', guy = 'cold', persona = 'cold', kiosk_man = { t = 1.00, pose = 'stand' } }, 900)
  push({ phase = 'wait', guy = 'cold', persona = 'cold', kiosk_man = { t = 1.00, pose = 'buy'   } }, 1400)
  push({ phase = 'wait', guy = 'cold', persona = 'cold', kiosk_man = { t = 1.00, pose = 'stand' } }, 900)
  for i = 1, walk_n do
    local t = 1.0 - (i / walk_n)
    push({
      phase = 'wait',
      guy = 'cold',
      persona = 'cold',
      kiosk_man = { t = t, pose = (math.floor((i - 1) / 2) % 2 == 0) and 'step_a' or 'step_b' },
    }, 390)
  end

  push({ phase = 'wait', guy = 'cold', persona = 'cold' }, 20000)

  -- =========================================================================
  -- CYCLE 2: Bus takes Guy B -> quiet empty stop -> Guy C walks from RIGHT building
  -- =========================================================================

  -- 2a. Bus 2 approaches and brakes to the stop
  for i = 1, #approach_p do
    push({
      phase = 'approach',
      p = approach_p[i],
      guy = 'cold',
      persona = 'cold',
      wheel = (i % 2 == 1) and '(@)' or '(o)',
      brake = (i >= 14),
      doors_open = false,
      boarded = false,
      exhaust = (i % 3 == 0),
    }, approach_ms[i])
  end

  -- 2b. Bus 2 stops, Guy B boards & disappears
  push({
    phase = 'stopped', p = 1.0, guy = 'waiting_close', wheel = '(@)',
    brake = true, doors_open = false, boarded = false, exhaust = true,
  }, 500)
  push({
    phase = 'stopped', p = 1.0, guy = 'boarding', wheel = '(@)',
    brake = true, doors_open = true, boarded = false, exhaust = false,
  }, 900)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = true, doors_open = true, boarded = true, exhaust = false,
  }, 650)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = false, doors_open = false, boarded = true, exhaust = true,
  }, 550)

  -- 2c. Bus 2 departs off the right edge
  for i = 1, #depart_p do
    push({
      phase = 'depart',
      p = depart_p[i],
      guy = 'gone',
      wheel = (i % 2 == 1) and '(o)' or '(@)',
      brake = false,
      doors_open = false,
      boarded = true,
      exhaust = (i <= 4 or i % 2 == 0),
    }, depart_ms[i])
  end

  -- 2d. Eerie empty snowy bus stop under the flickering sodium lamp
  push({ phase = 'empty', guy = 'gone' }, 8000)

  -- 2e. Guy C steps out of the right panelka pod'ezd and walks calmly to the stop, then lights up
  local right_n = 18
  for i = 1, right_n do
    local t = (i - 1) / (right_n - 1)
    push({
      phase = 'empty',
      guy = 'gone',
      walker = { from = 'right', t = t, stride = (i % 2 == 1) },
    }, 460)
  end
  push({ phase = 'wait', guy = 'waiting_close' }, 800)

  -- 2f. Quiet winter wait while Guy C smokes before Cycle 3 begins
  push({ phase = 'wait', guy = 'smoking' }, 32000)

  -- =========================================================================
  -- CYCLE 3: Left man walks to [24h] kiosk -> buys & lights a cigarette ->
  --          walks smoking to the bus stop, arriving just after Bus 3 leaves
  -- =========================================================================

  -- 3a. Guy D walks calmly from the left khrushchevka to the [24h] kiosk
  for i = 1, walk_n do
    local t = (i - 1) / (walk_n - 1)
    push({
      phase = 'wait',
      guy = 'smoking',
      walker = { from = 'left_to_kiosk', t = t, stride = (math.floor((i - 1) / 2) % 2 == 0) },
    }, 390)
  end

  -- 3b. Stops at the [24h] kiosk, buys cigarettes, and lights one up
  push({ phase = 'wait', guy = 'smoking', walker = { from = 'kiosk', t = 0, pose = 'stand' } }, 800)
  push({ phase = 'wait', guy = 'smoking', walker = { from = 'kiosk', t = 0, pose = 'buy'   } }, 1400)
  push({ phase = 'wait', guy = 'smoking', walker = { from = 'kiosk', t = 0, pose = 'light', smoking = true } }, 1000)

  -- 3c. Guy D walks calmly from the kiosk toward the bus stop while smoking
  local k2s_pre = 7
  for i = 1, k2s_pre do
    local wt = ((i - 1) / k2s_pre) * 0.22 -- 0.00 -> 0.19 (~4.1 cols/s)
    push({
      phase = 'wait',
      guy = 'smoking',
      walker = { from = 'kiosk_to_stop', t = wt, stride = (i % 2 == 1), smoking = true },
    }, 480)
  end

  -- 3d. Bus 3 approaches from the left, overtaking smoking Guy D on the snowy road
  for i = 1, #approach_p do
    local wt = 0.22 + ((i - 1) / (#approach_p - 1)) * 0.28 -- 0.22 -> 0.50 (~4.4 cols/s)
    push({
      phase = 'approach',
      p = approach_p[i],
      guy = 'smoking',
      wheel = (i % 2 == 1) and '(@)' or '(o)',
      brake = (i >= 14),
      doors_open = false,
      boarded = false,
      exhaust = (i % 3 == 0),
      walker = { from = 'kiosk_to_stop', t = wt, stride = (math.floor((i - 1) / 3) % 2 == 0), smoking = true },
    }, approach_ms[i])
  end

  -- 3e. Bus 3 stops, Guy C boards & disappears while Guy D keeps strolling smoking past center
  push({
    phase = 'stopped', p = 1.0, guy = 'waiting_close', wheel = '(@)',
    brake = true, doors_open = false, boarded = false, exhaust = true,
    walker = { from = 'kiosk_to_stop', t = 0.53, stride = true, smoking = true },
  }, 500)
  push({
    phase = 'stopped', p = 1.0, guy = 'boarding', wheel = '(@)',
    brake = true, doors_open = true, boarded = false, exhaust = false,
    walker = { from = 'kiosk_to_stop', t = 0.58, stride = false, smoking = true },
  }, 900)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = true, doors_open = true, boarded = true, exhaust = false,
    walker = { from = 'kiosk_to_stop', t = 0.63, stride = true, smoking = true },
  }, 650)
  push({
    phase = 'stopped', p = 1.0, guy = 'gone', wheel = '(@)',
    brake = false, doors_open = false, boarded = true, exhaust = true,
    walker = { from = 'kiosk_to_stop', t = 0.67, stride = false, smoking = true },
  }, 550)

  -- 3f. Bus 3 departs with Guy C aboard while smoking Guy D nears the empty bus stop
  for i = 1, #depart_p do
    local wt = 0.70 + ((i - 1) / (#depart_p - 1)) * 0.13 -- 0.70 -> 0.83 (~3.7 cols/s)
    push({
      phase = 'depart',
      p = depart_p[i],
      guy = 'gone',
      wheel = (i % 2 == 1) and '(o)' or '(@)',
      brake = false,
      doors_open = false,
      boarded = true,
      exhaust = (i <= 4 or i % 2 == 0),
      walker = { from = 'kiosk_to_stop', t = wt, stride = (math.floor((i - 1) / 3) % 2 == 0), smoking = true },
    }, depart_ms[i])
  end

  -- 3g. Guy D finishes his calm smoking walk to the empty stop and settles under the lamp (loops into 1a!)
  local k2s_post = 6
  for i = 1, k2s_post do
    local wt = 0.85 + ((i - 1) / (k2s_post - 1)) * 0.15 -- 0.85 -> 1.00 (~3.6 cols/s)
    push({
      phase = 'empty',
      guy = 'gone',
      walker = { from = 'kiosk_to_stop', t = wt, stride = (i % 2 == 1), smoking = true },
    }, 480)
  end

  -- Calm night wait while Guy D smokes at the stop before looping seamlessly into Cycle 1 (1a adds 14s)
  push({ phase = 'wait', guy = 'smoking' }, 38000)

  return { states = states, intervals = intervals }
end

local BUS_TIMELINE = build_bus_timeline()

--- Draw the 4-row boxy Soviet winter night bus (LiAZ/PAZ style) at (bx, top_y)
---@param canvas BA.dashboard.Canvas
---@param bx integer left x of bus (width = 30, plus headlight beam on the right)
---@param top_y integer roof row (spans top_y .. top_y + 3)
---@param bs table bus layer state
local function draw_soviet_bus(canvas, bx, top_y, bs)
  local wheel = bs.wheel or '(@)'
  local doors_open = bs.doors_open
  local brake = bs.brake
  local boarded = bs.boarded

  -- Row 0: Snow-dusted flat bus roof
  canvas:put(bx + 1, top_y, '.==========================.', 'BaDashDesc', true)
  canvas:put(bx + 1, top_y, '.', 'BaDashArt1', true)
  canvas:put(bx + 28, top_y, '.', 'BaDashArt1', true)

  -- Row 1: Warm lit cabin windows, folding door, route sign [03] & angled windshield
  local door_top = doors_open and ' : ' or '==='
  canvas:put(bx,      top_y + 1, '|               |   | [03] |\\ ', 'BaDashArt1', true)
  canvas:put(bx + 1,  top_y + 1, '[#][#][#][#][#]', 'BaDashArt3', true)
  if boarded then
    -- Subtle seated dark silhouette of the boarded passenger in window #3
    canvas:put(bx + 7, top_y + 1, '[', 'BaDashArt3', true)
    canvas:put(bx + 8, top_y + 1, 'o', 'BaDashFrame', true)
    canvas:put(bx + 9, top_y + 1, ']', 'BaDashArt3', true)
  end
  canvas:put(bx + 17, top_y + 1, door_top, doors_open and 'BaDashArt3' or 'BaDashArt2', true)
  canvas:put(bx + 22, top_y + 1, '[03]', 'BaDashArt3', true)
  canvas:put(bx + 28, top_y + 1, '\\', 'BaDashArt2', true)

  -- Row 2: Body side panel, rear taillight/brake light, door lower half & bright headlight
  local door_bot = doors_open and ' . ' or '==='
  canvas:put(bx,      top_y + 2, '|===============|===|======|  ', 'BaDashArt1', true)
  if brake then
    canvas:put(bx + 1, top_y + 2, '[*]', 'BaDashArt4', true)
  else
    canvas:put(bx + 1, top_y + 2, 'o', 'BaDashArt4', true)
  end
  canvas:put(bx + 17, top_y + 2, door_bot, doors_open and 'BaDashArt3' or 'BaDashFrame', true)
  canvas:put(bx + 27, top_y + 2, '(*)', 'BaDashArt3', true)

  -- Warm headlight cone sweeping ahead over the snowy road
  local beam = bs.phase == 'stopped' and '==>' or '====>'
  canvas:put(bx + 30, top_y + 2, beam, 'BaDashArt3', false)
  canvas:put(bx + 30, top_y + 3, bs.phase == 'stopped' and '..' or '...~', 'BaDashArt4', false)

  -- Guy framed stepping up into the glowing open doorway right before disappearing inside
  if bs.guy == 'boarding' and doors_open then
    canvas:put(bx + 18, top_y + 1, 'o', 'BaDashFooter', true)
    canvas:put(bx + 17, top_y + 2, '/|\\', 'BaDashFrame', true)
  end

  -- Faint cold-winter diesel exhaust puff behind rear tailpipe
  if bs.exhaust then
    canvas:put(bx - 3, top_y + 2, '~.', 'BaDashFooter', false)
    canvas:put(bx - 4, top_y + 1, '.', 'BaDashFrameGrain', false)
  end

  -- Row 3: Undercarriage & rolling tires on the snowy road
  canvas:put(bx,      top_y + 3, "'--   ----------------   ----'", 'BaDashFrameGrain', true)
  canvas:put(bx + 3,  top_y + 3, wheel, 'BaDashArt2', true)
  canvas:put(bx + 22, top_y + 3, wheel, 'BaDashArt2', true)
end

---@type BA.dashboard.Theme
return {
  id = 'doomer_winter',
  label = 'DVOR // -18C',

  -- Overcast dark-winter concrete palette, warm lonely kitchen lights & flickering sodium lamps
  palette = {
    Normal       = { fg = '#b8c0c9', bg = '#12141a', ctermfg = 250, ctermbg = 233, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#525c6b',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    FrameGrain   = { fg = '#363c46',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#e6b450', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#cfd6de', bold = true,    ctermfg = 252,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#808b99',                 ctermfg = 102,                cterm16_fg = 'Grey' },
    Icon         = { fg = '#e6b450',                 ctermfg = 215,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#c97040', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    Desc         = { fg = '#d6dde6',                 ctermfg = 253,                cterm16_fg = 'White' },
    Title        = { fg = '#6ca2ba', bold = true,    ctermfg = 74,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#5a6270',                 ctermfg = 241,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#c5cdd6',                 ctermfg = 251,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#6e7785',                 ctermfg = 243,                cterm16_fg = 'Grey' },
    Special      = { fg = '#e6b450', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#66707d',                 ctermfg = 243,                cterm16_fg = 'Grey' },
    Art2         = { fg = '#8da4b8',                 ctermfg = 109,                cterm16_fg = 'Cyan' },
    Art3         = { fg = '#e6b450', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#c97040', bold = true,    ctermfg = 166,                cterm16_fg = 'DarkYellow' },
    ArtDim       = { fg = '#6ca2ba',                 ctermfg = 74,                 cterm16_fg = 'Cyan' },
    Fitolamp     = { fg = '#df52f0', bold = true,    ctermfg = 171,                cterm16_fg = 'Magenta' },
  },

  -- Stark brutalist concrete-block pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____  _____  _   _  _____  __   __     ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____||  _  || | | ||_   _||  \\ /  |    ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | || | | |  | |  |   v   |    ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |\\ \\_/ / _| |_ | |\\_/| |    ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____||_____| \\___/ |_____||_|   |_|    ', hl = 'BaDashArt3' } },
  },

  subtitle = {
    { '--- ', hl = 'BaDashFrameGrain' },
    { 'panelki // 03:17 // -18C', hl = 'BaDashTitle' },
    { ' ---', hl = 'BaDashFrameGrain' },
  },

  -- Pure-ASCII icons for old terminals (when have_nerd_font == false)
  icons = {
    find     = '>',
    new_file = '+',
    grep     = '/',
    projects = '#',
    recent   = '@',
    config   = '*',
    restore  = '~',
    lazy     = 'z',
    quit     = 'x',
    theme    = '%',
    weather  = '*',
  },

  startup_icon = '. ',

  quotes = {
    '03:17 -- only kitchen windows and neovim awake',
    'cold concrete, warm amber terminal',
    'snow falls quietly over the panel blocks',
    'cigarettes, post-punk, and clean diffs',
    'somewhere a blue tv flickers at -18C',
  },

  -- Ambient togglable weather: quiet dark-winter snowfall over the courtyard
  weather = {
    kind = 'snow',
    interval_ms = 440,
    max_particles = 15,
    spawn_chance = 0.36,
    glyphs = { '.', '*', '+', ',' },
    hls = { 'BaDashDesc', 'BaDashFooter', 'BaDashArt2' },
  },

  -- Outer prefab concrete panel frame anchored near the window borders
  frame = {
    style = 'panelka',
    anchor = 'window',
    top_label = 'PANELKA // 03:17',
    bottom_label = '-18C // winter dvor',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = panel_beam(ctx.width, '[+]=', '=[+]', ctx.top_label),
        bottom = panel_beam(ctx.width, '[+]=', '=[+]', ctx.bottom_label),
        left = function(rel)
          local is_seam = (rel % 5) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_seam and '+' or ':', hl = is_seam and 'BaDashFrameAccent' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_seam = (rel % 5) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_seam and '+' or ':', hl = is_seam and 'BaDashFrameAccent' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Overcast Power Lines, Khrushchevkas & 9-Story Panelkas, Flickering Streetlamp & Snowy Dvor
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 0,
    layers = {
      -- Sleepless neighbors: left khrushchevka apartment lights toggling slowly
      win_l = {
        interval_ms = { 5400, 4600, 6200, 4100 },
        initial_delay_ms = 2400,
        states = {
          { ['5:2'] = 'warm', ['4:1'] = 'dim', ['4:4'] = 'warm', ['3:3'] = 'tv', ['2:1'] = 'warm', ['2:4'] = 'dim' },
          { ['5:2'] = 'warm', ['4:1'] = 'dim', ['4:4'] = 'warm', ['3:3'] = 'tv', ['3:1'] = 'warm', ['2:4'] = 'dim' },
          { ['5:2'] = 'dim',  ['4:4'] = 'warm', ['3:3'] = 'tv', ['3:1'] = 'warm', ['2:2'] = 'warm' },
          { ['5:2'] = 'warm', ['4:1'] = 'warm', ['3:3'] = 'tv', ['2:1'] = 'warm', ['2:4'] = 'dim' },
        },
      },
      -- Right tall panelka apartment lights, flickering blue CRT TV & iconic violet fitolampa window
      win_r = {
        interval_ms = { 4800, 5900, 3800, 5200 },
        initial_delay_ms = 3200,
        states = {
          { ['8:2'] = 'warm', ['7:1'] = 'dim',  ['6:3'] = 'warm', ['5:2'] = 'tv',  ['4:1'] = 'warm', ['4:3'] = 'violet', ['3:3'] = 'dim',  ['2:2'] = 'warm' },
          { ['8:2'] = 'warm', ['7:3'] = 'warm', ['6:3'] = 'warm', ['5:2'] = 'tv',  ['4:1'] = 'dim',  ['4:3'] = 'violet', ['2:2'] = 'warm' },
          { ['8:2'] = 'dim',  ['7:3'] = 'warm', ['5:2'] = 'tv',   ['4:1'] = 'warm', ['4:3'] = 'violet', ['3:1'] = 'warm', ['2:2'] = 'warm' },
          { ['8:2'] = 'warm', ['6:3'] = 'warm', ['5:2'] = 'dim',  ['4:1'] = 'warm', ['4:3'] = 'violet', ['3:3'] = 'dim',  ['2:2'] = 'warm' },
        },
      },
      -- Old courtyard sodium streetlamp with realistic cold-winter bulb hum & rare brief blink
      lamp = {
        interval_ms = { 5100, 320, 220, 320, 5600 },
        initial_delay_ms = 2100,
        states = {
          { bulb = '(*)', glow = true,  door = '*' },
          { bulb = '( )', glow = false, door = '*' },
          { bulb = '(*)', glow = true,  door = '+' },
          { bulb = '(+)', glow = true,  door = '*' },
          { bulb = '(*)', glow = true,  door = '*' },
        },
      },
      -- Cold-air breath / cigarette smoke from the smoking commuter (~1.7s)
      smoke = {
        interval_ms = 1700,
        initial_delay_ms = 1100,
        states = {
          { s1 = ' . ', s2 = '(  ', s3 = ' ) ' },
          { s1 = '  .', s2 = ' ) ', s3 = '(  ' },
          { s1 = ' ~ ', s2 = '(  ', s3 = ' ) ' },
          { s1 = '.  ', s2 = ' ) ', s3 = ' ( ' },
        },
      },
      -- Non-smoking commuter warming up in -18C: mostly hunched still, occasional breath puff & arm flap
      cold_idle = {
        interval_ms = { 5500, 950, 800, 6800, 420, 420, 420, 420, 1000, 800 },
        initial_delay_ms = 2400,
        states = {
          { arms = ' /|\\ ', b0 = nil,  b1 = nil,  b2 = nil  }, -- hunched quiet wait
          { arms = ' /|\\ ', b0 = '~~', b1 = ' .', b2 = nil  }, -- exhale cold breath steam
          { arms = ' /|\\ ', b0 = nil,  b1 = '~ ', b2 = ' .' }, -- breath drifts up & fades
          { arms = ' /|\\ ', b0 = nil,  b1 = nil,  b2 = nil  }, -- long quiet wait
          { arms = '\\_|_/', b0 = nil,  b1 = nil,  b2 = nil  }, -- flap arms wide
          { arms = ' >|< ', b0 = nil,  b1 = nil,  b2 = nil  }, -- hug arms across chest
          { arms = '\\_|_/', b0 = nil,  b1 = nil,  b2 = nil  }, -- flap arms wide again
          { arms = ' >|< ', b0 = nil,  b1 = nil,  b2 = nil  }, -- cup hands to warm up
          { arms = ' >|< ', b0 = '~.', b1 = ' ~', b2 = nil  }, -- blow warm steam onto hands
          { arms = ' /|\\ ', b0 = nil,  b1 = ' .', b2 = '~ ' }, -- steam dissipates, settle
        },
      },
      -- Sleepy 03:17 kiosk shopkeeper: mostly still & calm (~2 min loop, no squirrel twitching)
      shopkeeper = {
        interval_ms = {
          15000,                   -- quiet still sit
          4200, 3600, 4600,        -- unhurried phone scrolling (soft blue glow)
          16000,                   -- quiet still sit
          2200, 2800, 1400,        -- slow sip of hot tea
          17000,                   -- quiet still sit
          8500,                    -- occasionally leans slightly right (once, not ping-pong)
          13000,                   -- quiet still sit
          4500, 6500, 4000, 900,   -- gradually nods off on the counter, then wakes up
          15000,                   -- quiet still sit
          8500,                    -- occasionally leans slightly left (once, much later)
        },
        initial_delay_ms = 9000,
        states = {
          { mode = 'idle',  dx = 0  },
          { mode = 'phone', bright = false },
          { mode = 'phone', bright = true  },
          { mode = 'phone', bright = false },
          { mode = 'idle',  dx = 0  },
          { mode = 'tea1' },
          { mode = 'tea2' },
          { mode = 'tea3' },
          { mode = 'idle',  dx = 0  },
          { mode = 'idle',  dx = 1  },
          { mode = 'idle',  dx = 0  },
          { mode = 'nap1' },
          { mode = 'nap2' },
          { mode = 'nap1' },
          { mode = 'wake' },
          { mode = 'idle',  dx = 0  },
          { mode = 'idle',  dx = -1 },
        },
      },
      -- Soviet 03:17 night bus arriving at the stop, guy boarding & disappearing, bus departing
      bus = {
        interval_ms = BUS_TIMELINE.intervals,
        initial_delay_ms = BUS_TIMELINE.intervals[1],
        states = BUS_TIMELINE.states,
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local curb_y = H - 2
      local road_y = H - 1

      -- 1. HEAVY OVERCAST WINTER SKY & SAGGING COURTYARD POWER LINES (rows 1..3)
      if H >= 16 then
        canvas:tile_row(1, '   ~~~       ---        ~~~   ', 'BaDashFrameGrain', 0)
        -- Sagging power lines stretching across the cold courtyard sky
        canvas:tile_row(2, '\\___________/     ', 'BaDashFrameGrain', 0)
        -- Faint hazy winter moon behind clouds on the upper right
        if W >= 90 then
          local mx = math.min(W - 12, math.floor(W * 0.84))
          canvas:put(mx,     1, '.-.', 'BaDashFooter')
          canvas:put(mx - 1, 2, '(   )', 'BaDashFooter')
          canvas:put(mx,     3, "'-'", 'BaDashFrameGrain')
        end
      end

      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local bs = s.bus or BUS_TIMELINE.states[1]

      -- 2. LEFT FLANK: Classic 5-Story Khrushchevka + Tall Background Panelka + Bent Sodium Streetlamp
      local kh_door_x = nil
      local kiosk_counter_x = nil
      if left_space >= 20 and H >= 22 then
        -- Distant darker 8-story panelka silhouette beside the foreground khrushchevka
        local kh_cols = left_space >= 28 and 4 or 3
        local kh_w = kh_cols * 4 + 1
        local kh_x = 3
        if left_space >= 36 then
          local bg_floors = math.min(8, math.floor((curb_y - 7) / 2))
          if bg_floors >= 5 then
            draw_panelka(canvas, 2, curb_y, 3, bg_floors, {
              ['7:2'] = 'dim',
              ['6:1'] = 'warm',
              ['5:3'] = 'warm',
              ['4:2'] = 'tv',
              ['2:3'] = 'warm',
            }, { elevator_box = true, entrance_col = 2, entrance_lamp = s.lamp.door })
            kh_x = 16
          end
        end

        -- Foreground 5-story Khrushchevka with glowing kitchen windows & pod'ezd entrance bulb
        draw_panelka(canvas, kh_x, curb_y, kh_cols, 5, s.win_l, {
          antenna = true,
          entrance_col = 2,
          entrance_lamp = s.lamp.door,
        })
        kh_door_x = kh_x + 5

        -- Bent courtyard sodium streetlamp standing near the sidewalk edge
        local lp_x = left_space - 4
        if lp_x > kh_x + kh_w + 1 then
          local lp_top = curb_y - 9
          canvas:put(lp_x - 2, lp_top,     '.--', 'BaDashArt1', true)
          canvas:put(lp_x - 3, lp_top + 1, s.lamp.bulb, 'BaDashArt3', true)
          for y = lp_top + 1, curb_y - 1 do
            canvas:put(lp_x, y, '|', 'BaDashArt1', true)
          end
          canvas:put(lp_x - 1, curb_y, '_|_', 'BaDashDesc', true)
          if s.lamp.glow then
            canvas:put(lp_x - 4, lp_top + 2, '/ . \\', 'BaDashArt4')
            canvas:put(lp_x - 4, curb_y,     '~~~', 'BaDashArt3')
          end
        end
      end

      -- 2B. CENTER COURTYARD (LEFT UNDER MENU): Open 24/7 Post-Soviet Street Kiosk (Larek)
      do
        local m_left = mask and mask.left or math.floor(W * 0.28)
        local m_right = mask and mask.right or math.floor(W * 0.72)
        local m_bottom = mask and mask.bottom or (curb_y - 6)
        local under_rows = curb_y - m_bottom
        local kw = 19
        if m_right - m_left >= kw + 4 and under_rows >= 3 then
          local kx = m_left + 2

          -- Check if a customer is currently at (or just reaching) the kiosk counter
          local serving = (bs.kiosk_man and (bs.kiosk_man.t or 0) >= 0.85)
            or (bs.walker and (bs.walker.from == 'kiosk'
              or (bs.walker.from == 'left_to_kiosk' and (bs.walker.t or 0) >= 0.85)))
          local sk = s.shopkeeper or { mode = 'idle', dx = 0 }

          if under_rows >= 5 then
            kiosk_counter_x = kx + 4
            -- Full 5-row x 19-col glowing [ 24h ] kiosk with a 2-row glass window
            -- Row 0 (curb_y - 4): Snow-dusted roof overhang + bright [ 24h ] sign
            canvas:put(kx,      curb_y - 4, '.=====[ 24h ]=====' .. '.', 'BaDashDesc', true)
            canvas:put(kx,      curb_y - 4, '.', 'BaDashArt1', true)
            canvas:put(kx + 1,  curb_y - 4, '=====', 'BaDashArt4', true)
            canvas:put(kx + 6,  curb_y - 4, '[ 24h ]', 'BaDashArt3', true)
            canvas:put(kx + 13, curb_y - 4, '=====', 'BaDashArt4', true)
            canvas:put(kx + 18, curb_y - 4, '.', 'BaDashArt1', true)

            -- Rows 1..2 (curb_y - 3 .. curb_y - 2): 2-row brightly lit glass showcase & counter window
            canvas:put(kx,      curb_y - 3, '|[:]           [:]|', 'BaDashArt1', true)
            canvas:put(kx + 1,  curb_y - 3, '[:]', 'BaDashArt3', true)
            canvas:put(kx + 15, curb_y - 3, '[:]', 'BaDashArt3', true)
            canvas:put(kx,      curb_y - 2, '|[:]           [:]|', 'BaDashArt1', true)
            canvas:put(kx + 1,  curb_y - 2, '[:]', 'BaDashArt4', true)
            canvas:put(kx + 15, curb_y - 2, '[:]', 'BaDashArt4', true)

            -- Row 3 (curb_y - 1): Counter ledge & pass-through hatch [___]
            canvas:put(kx,      curb_y - 1, '|======[___]======|', 'BaDashArt1', true)
            canvas:put(kx + 7,  curb_y - 1, '[___]', 'BaDashDesc', true)

            -- Row 4 (curb_y): Solid lower kiosk panels resting on the sidewalk
            canvas:put(kx,      curb_y,     '|________|________|', 'BaDashFrameGrain', true)
            canvas:put(kx,      curb_y,     '|', 'BaDashArt1', true)
            canvas:put(kx + 18, curb_y,     '|', 'BaDashArt1', true)

            -- Draw the 2-row shopkeeper inside the warm lit window (bare head, no outdoor hood)
            local r_top = curb_y - 3
            local r_bot = curb_y - 2
            if serving then
              -- Alert & leaning slightly right across the counter facing the customer at kx + 4..6
              canvas:put(kx + 10, r_top, 'o',    'BaDashFooter', true)
              canvas:put(kx + 8,  r_bot, '-|\\_', 'BaDashFrame', true)
            else
              local m = sk.mode or 'idle'
              if m == 'phone' then
                local ph_hl = sk.bright and 'BaDashTitle' or 'BaDashArtDim'
                canvas:put(kx + 9, r_top, 'o',    'BaDashFooter', true)
                canvas:put(kx + 7, r_bot, '/  \\', 'BaDashFrame', true)
                canvas:put(kx + 8, r_bot, '[]',   ph_hl, true)
              elseif m == 'tea1' then
                canvas:put(kx + 9, r_top, 'o',     'BaDashFooter', true)
                canvas:put(kx + 7, r_bot, ' /|\\_', 'BaDashFrame', true)
                canvas:put(kx + 7, r_bot, 'u',     'BaDashDesc', true)
              elseif m == 'tea2' then
                canvas:put(kx + 8, r_top, '~',     'BaDashArt2', true)
                canvas:put(kx + 9, r_top, 'o',     'BaDashFooter', true)
                canvas:put(kx + 7, r_bot, ' /|\\_', 'BaDashFrame', true)
                canvas:put(kx + 7, r_bot, 'u',     'BaDashDesc', true)
              elseif m == 'tea3' then
                canvas:put(kx + 7, r_top, '.',     'BaDashFooter', true)
                canvas:put(kx + 9, r_top, 'o',     'BaDashFooter', true)
                canvas:put(kx + 7, r_bot, '_/|\\_', 'BaDashFrame', true)
              elseif m == 'nap1' then
                canvas:put(kx + 11, r_top, 'z',     'BaDashFooter', true)
                canvas:put(kx + 7,  r_bot, '__o__', 'BaDashFrame', true)
                canvas:put(kx + 9,  r_bot, 'o',     'BaDashFooter', true)
              elseif m == 'nap2' then
                canvas:put(kx + 12, r_top, 'Z',     'BaDashFooter', true)
                canvas:put(kx + 7,  r_bot, '__o__', 'BaDashFrame', true)
                canvas:put(kx + 9,  r_bot, 'o',     'BaDashFooter', true)
              elseif m == 'wake' then
                canvas:put(kx + 9, r_top, 'O',     'BaDashDesc', true)
                canvas:put(kx + 7, r_bot, '_/|\\_', 'BaDashFrame', true)
              else
                local dx = sk.dx or 0
                canvas:put(kx + 9 + dx, r_top, 'o',     'BaDashFooter', true)
                canvas:put(kx + 7 + dx, r_bot, '_/|\\_', 'BaDashFrame', true)
              end
            end
          else
            -- Compact 3-row kiosk for shorter terminals (156x44): customer stands cleanly to the left
            kiosk_counter_x = kx - 3
            canvas:put(kx,      curb_y - 2, '.===[ 24h ]===.', 'BaDashDesc', true)
            canvas:put(kx + 4,  curb_y - 2, '[ 24h ]', 'BaDashArt3', true)
            canvas:put(kx,      curb_y - 1, '|[:]   o   [:]|', 'BaDashArt1', true)
            canvas:put(kx + 1,  curb_y - 1, '[:]', 'BaDashArt3', true)
            canvas:put(kx + 11, curb_y - 1, '[:]', 'BaDashArt3', true)
            if serving then
              canvas:put(kx + 7, curb_y - 1, 'o', 'BaDashFooter', true)
            elseif sk.mode == 'nap1' or sk.mode == 'nap2' then
              canvas:put(kx + 6, curb_y - 1, '_o_', 'BaDashFrame', true)
              canvas:put(kx + 7, curb_y - 1, 'o', 'BaDashFooter', true)
            elseif sk.mode == 'phone' then
              canvas:put(kx + 6, curb_y - 1, 'o', 'BaDashFooter', true)
              canvas:put(kx + 7, curb_y - 1, '[]', sk.bright and 'BaDashTitle' or 'BaDashArtDim', true)
            else
              canvas:put(kx + 7, curb_y - 1, 'o', 'BaDashFooter', true)
            end
            canvas:put(kx,      curb_y,     '|____[___]____|', 'BaDashFrameGrain', true)
            canvas:put(kx,      curb_y,     '|', 'BaDashArt1', true)
            canvas:put(kx + 5,  curb_y,     '[___]', 'BaDashDesc', true)
            canvas:put(kx + 14, curb_y,     '|', 'BaDashArt1', true)
          end
        end
      end

      -- 3. RIGHT FLANK: Towering 8-Story Panelka + Soviet [A] Bus Stop Shelter + Hooded Doomer
      local stop_fig_x = nil
      local panelka_door_x = nil
      if right_space >= 20 and H >= 22 then
        -- Towering Soviet 8-story panel house (brezhnevka) anchoring the far right
        local p_cols = right_space >= 32 and 4 or 3
        local p_w = p_cols * 4 + 1
        local p_x = W - p_w - 2
        local p_floors = math.min(8, math.max(5, math.floor((curb_y - 6) / 2)))
        draw_panelka(canvas, p_x, curb_y, p_cols, p_floors, s.win_r, {
          elevator_box = true,
          antenna = true,
          entrance_col = 2,
          entrance_lamp = s.lamp.door,
        })
        panelka_door_x = p_x + 5

        -- Sodium streetlamp, Soviet [A] bus stop shelter & waiting commuter
        local stop_gap = p_x - right_start
        if stop_gap >= 14 then
          local lamp_x = right_start + 1
          local lamp_top = curb_y - 8
          canvas:put(lamp_x,     lamp_top,     '--.', 'BaDashArt1', true)
          canvas:put(lamp_x + 2, lamp_top + 1, s.lamp.bulb, 'BaDashArt3', true)
          for y = lamp_top + 1, curb_y - 1 do
            canvas:put(lamp_x, y, '|', 'BaDashArt1', true)
          end
          canvas:put(lamp_x - 1, curb_y, '_|_', 'BaDashDesc', true)
          if s.lamp.glow then
            canvas:put(lamp_x + 1, lamp_top + 2, '/ . \\', 'BaDashArt4')
          end

          stop_fig_x = right_start + 5
          local sh_x = stop_fig_x + 4
          local sh_inner = (stop_gap >= 24) and 9 or 7
          if sh_x + sh_inner + 2 < p_x then
            -- Classic Soviet [A] bus stop sign & snowy shelter with wooden bench
            canvas:put(sh_x,     curb_y - 6, '[A]', 'BaDashArt3', true)
            canvas:put(sh_x + 1, curb_y - 5, '|', 'BaDashArt1', true)
            canvas:put(sh_x + 1, curb_y - 4, '.' .. string.rep('=', sh_inner) .. '.', 'BaDashDesc', true)
            canvas:put(sh_x + 1, curb_y - 3, '|' .. string.rep('-', sh_inner) .. '|', 'BaDashArt1', true)
            canvas:put(sh_x + 1, curb_y - 2, '|' .. string.rep(' ', sh_inner) .. '|', 'BaDashArt1', true)
            canvas:put(sh_x + 1, curb_y - 1, '|' .. string.rep(' ', sh_inner) .. '|', 'BaDashArt1', true)
            canvas:put(sh_x,     curb_y,     '_|' .. string.rep(' ', sh_inner) .. '|_', 'BaDashFrameGrain', true)
            -- Snowy wooden bench tucked inside the shelter
            local bx_in = sh_x + 3
            local bw_in = sh_inner - 2
            canvas:put(bx_in, curb_y - 2, string.rep('_', bw_in), 'BaDashDesc', true)
            canvas:put(bx_in, curb_y - 1, '|' .. string.rep('=', bw_in - 2) .. '|', 'BaDashArt1', true)
            canvas:put(bx_in, curb_y,     '|' .. string.rep(' ', bw_in - 2) .. '|', 'BaDashFrameGrain', true)
          end

          -- Draw the lone hooded doomer standing at the bus stop
          if bs.guy == 'smoking' or bs.guy == 'waiting_close' then
            if bs.guy == 'smoking' then
              canvas:put(stop_fig_x + 2, curb_y - 5, s.smoke.s1, 'BaDashFooter')
              canvas:put(stop_fig_x + 2, curb_y - 4, s.smoke.s2, 'BaDashArt2')
              canvas:put(stop_fig_x + 2, curb_y - 3, s.smoke.s3, 'BaDashArt2')
              canvas:put(stop_fig_x + 3, curb_y - 2, '*', 'BaDashArt4', true) -- glowing cigarette ember
            end
            canvas:put(stop_fig_x, curb_y - 2, '(o)', 'BaDashFooter', true)
            canvas:put(stop_fig_x, curb_y - 1, '/|\\', 'BaDashFrame', true)
            canvas:put(stop_fig_x, curb_y,     '/ \\', 'BaDashFrameGrain', true)
          elseif bs.guy == 'cold' then
            local ci = s.cold_idle or { arms = ' /|\\ ' }
            if ci.b2 then
              canvas:put(stop_fig_x + 3, curb_y - 4, ci.b2, 'BaDashFooter')
            end
            if ci.b1 then
              canvas:put(stop_fig_x + 3, curb_y - 3, ci.b1, 'BaDashArt2')
            end
            if ci.b0 then
              canvas:put(stop_fig_x + 3, curb_y - 2, ci.b0, 'BaDashDesc')
            end
            canvas:put(stop_fig_x,     curb_y - 2, '(o)',   'BaDashFooter', true)
            canvas:put(stop_fig_x - 1, curb_y - 1, ci.arms, 'BaDashFrame', true)
            canvas:put(stop_fig_x,     curb_y,     '/ \\',  'BaDashFrameGrain', true)
          end
        end
      end

      -- Draw an incoming commuter walking along the sidewalk (straight from left khrushchevka,
      -- via the [24h] kiosk buying & lighting a cigarette, or from the right panelka pod'ezd).
      -- Drawn before the bus so the bus passes in front on the road.
      if bs.walker and stop_fig_x then
        local w = bs.walker
        local left_x = kh_door_x or 4
        local mid_kiosk_x = kiosk_counter_x or math.floor((left_x + stop_fig_x) * 0.42)
        local wx = nil
        if w.from == 'left' then
          wx = math.floor(left_x + (stop_fig_x - left_x) * (w.t or 1.0) + 0.5)
        elseif w.from == 'right' and panelka_door_x then
          wx = math.floor(panelka_door_x + (stop_fig_x - panelka_door_x) * (w.t or 1.0) + 0.5)
        elseif w.from == 'left_to_kiosk' then
          wx = math.floor(left_x + (mid_kiosk_x - left_x) * (w.t or 1.0) + 0.5)
        elseif w.from == 'kiosk' then
          wx = mid_kiosk_x
        elseif w.from == 'kiosk_to_stop' then
          wx = math.floor(mid_kiosk_x + (stop_fig_x - mid_kiosk_x) * (w.t or 1.0) + 0.5)
        end
        if wx then
          local torso = (w.pose == 'buy') and '/|-' or '/|\\'
          local legs = (w.pose == 'stand' or w.pose == 'buy' or w.pose == 'light') and '/ \\'
            or (w.stride and '/ \\' or ' | ')
          if w.smoking then
            if w.from ~= 'kiosk' then
              canvas:put(wx + 2, curb_y - 4, s.smoke.s2, 'BaDashFooter')
              canvas:put(wx + 2, curb_y - 3, s.smoke.s3, 'BaDashArt2')
            end
            canvas:put(wx + 3, curb_y - 2, '*', 'BaDashArt4', true) -- glowing cigarette ember!
          end
          canvas:put(wx, curb_y - 2, '(o)', 'BaDashFooter', true)
          canvas:put(wx, curb_y - 1, torso, 'BaDashFrame', true)
          canvas:put(wx, curb_y,     legs,  'BaDashFrameGrain', true)
        end
      end

      -- Draw the neighbor walking from the left khrushchevka to the [24h] kiosk and back home
      if bs.kiosk_man and kh_door_x and kiosk_counter_x then
        local kt = bs.kiosk_man.t or 0
        local kx_man = math.floor(kh_door_x + (kiosk_counter_x - kh_door_x) * kt + 0.5)
        local pose = bs.kiosk_man.pose
        local torso = (pose == 'buy') and '/|-' or '/|\\'
        local legs = (pose == 'step_b') and ' | ' or '/ \\'
        canvas:put(kx_man, curb_y - 2, '(o)', 'BaDashFooter', true)
        canvas:put(kx_man, curb_y - 1, torso, 'BaDashFrame', true)
        canvas:put(kx_man, curb_y,     legs,  'BaDashFrameGrain', true)
      end

      -- 4. FULL-WIDTH BOTTOM: Snow-Packed Road Surface & Animated Soviet 03:17 Night Bus
      canvas:tile_row(road_y, '_.-~~-._  ..  ---  ..  ', 'BaDashDesc', 0)
      if H >= road_y + 1 then
        canvas:tile_row(H, '==  ..  ====  ..  ==  ..  ', 'BaDashFrameGrain', 0)
      end

      -- Draw the Soviet night bus rolling in, stopping for boarding, and departing
      if bs.phase == 'approach' or bs.phase == 'stopped' or bs.phase == 'depart' then
        local bus_w = 30
        local bus_top = curb_y - 2 -- spans curb_y - 2 .. curb_y + 1 (tires on road_y, foreground slush on H)
        -- Align the bus's folding door (offset +18) directly with the waiting guy at the stop
        local stop_bus_x = stop_fig_x and (stop_fig_x - 17) or math.floor(W * 0.62)
        local start_x = -bus_w - 4
        local end_x = W + 4
        local bx
        if bs.phase == 'approach' then
          bx = math.floor(start_x + (stop_bus_x - start_x) * (bs.p or 0) + 0.5)
        elseif bs.phase == 'stopped' then
          bx = stop_bus_x
        else
          bx = math.floor(stop_bus_x + (end_x - stop_bus_x) * (bs.p or 0) + 0.5)
        end
        draw_soviet_bus(canvas, bx, bus_top, bs)
      end
    end,
  },
}
