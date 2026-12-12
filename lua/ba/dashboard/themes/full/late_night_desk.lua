-- Full-Canvas Theme: Cozy Late-Night Study (Photo-Referenced First-Person Perspective & Directional Lighting)
-- Left wall:   Tall floor-length curtained 2-pane rainy window + feathered floodlight + sill plant/candle
--              + wide cast-iron radiator tucked directly under the sill (extending off bottom, occluded by desk corner).
-- Center/Right: Perspective wooden desk with monitor-framed menu, keyboard/mouse, proportional steaming coffee mug,
--              mid-height shaded table lamp (with warm wall halo & desk pool), and floating shelf with standing print & ivy.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a quiet dark room-molding frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function wood_molding(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===~--~==='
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
      local hl = (ch == '=' and 'BaDashFrame') or 'BaDashFrameGrain'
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

--- Frame the central dashboard block inside a close-up foreground monitor + stand & keyboard on the desk
---@param canvas BA.dashboard.Canvas
---@param mask { top: integer, bottom: integer, left: integer, right: integer }
---@param W integer
---@param H integer
---@param desk_y integer
---@param led string
local function draw_monitor_frame(canvas, mask, W, H, desk_y, led)
  local x1 = mask.left - 3
  local x2 = mask.right + 3
  local y1 = mask.top - 1
  local y2 = mask.bottom + 1
  local bw = x2 - x1 + 1
  if x1 < 1 or x2 > W or y1 < 1 or y2 > H or bw < 32 then
    return
  end

  local has_outer = (y1 - 1 >= 1) and (x1 - 1 >= 1) and (x2 + 1 <= W)

  -- Slim dark desktop monitor casing
  if has_outer then
    canvas:put(x1 - 1, y1 - 1, '.' .. string.rep('=', bw) .. '.', 'BaDashFrame', true)
    canvas:put(x1 - 1, y1,     '| .' .. string.rep('-', bw - 4) .. '. |', 'BaDashFrameGrain', true)
    canvas:put(x1 - 1, y1,     '|', 'BaDashFrame', true)
    canvas:put(x2 + 1, y1,     '|', 'BaDashFrame', true)
  else
    canvas:put(x1, y1, '.' .. string.rep('=', bw - 2) .. '.', 'BaDashFrame', true)
  end

  for y = y1 + 1, y2 - 1 do
    if has_outer then
      canvas:put(x1 - 1, y, '|', 'BaDashFrame', true)
      canvas:put(x1 + 1, y, '|', 'BaDashFrameGrain', true)
      canvas:put(x2 - 1, y, '|', 'BaDashFrameGrain', true)
      canvas:put(x2 + 1, y, '|', 'BaDashFrame', true)
    else
      canvas:put(x1, y, '|', 'BaDashFrame', true)
      canvas:put(x2, y, '|', 'BaDashFrame', true)
    end
  end

  -- Bottom bezel with subtle badge & soft sage power LED
  local chin_y = y2
  if has_outer and y2 + 1 <= H - 2 then
    canvas:put(x1 - 1, y2, '| \'' .. string.rep('-', bw - 4) .. '\' |', 'BaDashFrameGrain', true)
    canvas:put(x1 - 1, y2, '|', 'BaDashFrame', true)
    canvas:put(x2 + 1, y2, '|', 'BaDashFrame', true)
    chin_y = y2 + 1
    canvas:put(x1 - 1, chin_y, '\'' .. string.rep('=', bw) .. '\'', 'BaDashFrame', true)
    canvas:put(x1 + 2, chin_y, '[ NVIM-24 ]', 'BaDashFooter', true)
    canvas:put(x2 - 6, chin_y, '[' .. led .. ']', 'BaDashFrame', true)
    canvas:put(x2 - 5, chin_y, led, 'BaDashArt2', true)
  else
    canvas:put(x1, y2, '\'' .. string.rep('=', bw - 2) .. '\'', 'BaDashFrame', true)
    canvas:put(x1 + 3, y2, '[ NVIM-24 ]', 'BaDashFooter', true)
    canvas:put(x2 - 5, y2, '[' .. led .. ']', 'BaDashArt2', true)
  end

  -- Monitor stand resting solidly on the foreground desk
  local mid_x = math.floor((x1 + x2) / 2)
  local stand_y = math.min(H - 2, math.max(chin_y + 1, desk_y + 1))
  for y = chin_y + 1, stand_y - 1 do
    canvas:put(mid_x - 3, y, '||   ||', 'BaDashFrameGrain', true)
  end
  if stand_y <= H and chin_y < stand_y then
    local base_w = math.min(22, bw - 12)
    local bx = mid_x - math.floor(base_w / 2)
    canvas:put(bx, stand_y, '.' .. string.rep('=', base_w - 2) .. '.', 'BaDashFrame', true)
  end

  -- Foreground dark desk mat + ZSA Voyager split ortholinear keyboard (angled thumb clusters + TRRS cable) + mouse
  local kb_y = H - 1
  if kb_y >= stand_y + 1 and bw >= 42 then
    local mat_x = mid_x - 21
    local r1 = '| .-[][][][][]-.----.-[][][][][]-.  .--. |'
    local r2 = '| \'-[][][][][]-.\\  /.-[][][][][]-\'  \'--\' |'
    canvas:put(mat_x,      kb_y,     r1, 'BaDashFrameGrain', true)
    canvas:put(mat_x + 2,  kb_y,     '.-[][][][][]-.', 'BaDashFooter', true)
    canvas:put(mat_x + 20, kb_y,     '.-[][][][][]-.', 'BaDashFooter', true)
    canvas:put(mat_x + 36, kb_y,     '.--.', 'BaDashFooter', true)
    canvas:put(mat_x,      kb_y + 1, r2, 'BaDashFrameGrain', true)
    canvas:put(mat_x + 2,  kb_y + 1, '\'-[][][][][]-.', 'BaDashFrame', true)
    canvas:put(mat_x + 16, kb_y + 1, '\\', 'BaDashHeaderAccent', true)
    canvas:put(mat_x + 19, kb_y + 1, '/', 'BaDashHeaderAccent', true)
    canvas:put(mat_x + 20, kb_y + 1, '.-[][][][][]-\'', 'BaDashFrame', true)
    canvas:put(mat_x + 36, kb_y + 1, '\'--\'', 'BaDashFrame', true)
  end
end

---@type BA.dashboard.Theme
return {
  id = 'late_night_desk',
  label = 'COZY STUDY // RAIN',

  -- Dim neutral dark room; warm amber light ONLY emanates from the desk lamp, sill candle, floodlight & fairy bulbs
  palette = {
    Normal       = { fg = '#d8dee6', bg = '#121317', ctermfg = 253, ctermbg = 233, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#575c68',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    FrameGrain   = { fg = '#31353f',                 ctermfg = 237,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#8b93a6', bold = true,    ctermfg = 103,                cterm16_fg = 'Grey' },
    Header       = { fg = '#e6ebf2', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#86b5c7',                 ctermfg = 110,                cterm16_fg = 'Cyan' },
    Icon         = { fg = '#7cb394',                 ctermfg = 108,                cterm16_fg = 'Green' },
    Key          = { fg = '#e8b96b', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#dde2ea',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#86b5c7', bold = true,    ctermfg = 110,                cterm16_fg = 'Cyan' },
    Dir          = { fg = '#525866',                 ctermfg = 240,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#cfd6e0',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7a8294',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#7cb394', bold = true,    ctermfg = 108,                cterm16_fg = 'Green' },
    Art1         = { fg = '#a3774a',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#6d9c72', bold = true,    ctermfg = 108,                cterm16_fg = 'Green' },
    Art3         = { fg = '#f2be63', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#91524a', bold = true,    ctermfg = 131,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#5c8fb0',                 ctermfg = 74,                 cterm16_fg = 'Cyan' },
  },

  -- Clean CRT terminal pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashTitle' } },
  },

  subtitle = {
    { '~ ', hl = 'BaDashHeaderAccent' },
    { 'warm lamp // rainy window & coffee', hl = 'BaDashFooter' },
    { ' ~', hl = 'BaDashHeaderAccent' },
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
    weather  = '/',
  },

  startup_icon = '* ',

  quotes = {
    'rain taps the glass, warm lamp hums by the mug',
    'curtains drawn, coffee hot, radiator humming softly',
    '01:42 -- quiet room, wet street, clean code',
    'warm tungsten inside, cool rain beyond the sill',
    'a slow night, a full mug, and nowhere else to be',
  },

  -- Ambient togglable weather: subtle dim dust motes drifting lazily in the dark room air
  weather = {
    kind = 'wind',
    interval_ms = 580,
    max_particles = 5,
    spawn_chance = 0.20,
    glyphs = { '.', '.', '.', '.' },
    hls = { 'BaDashFrameGrain', 'BaDashFooter', 'BaDashFrameGrain' },
  },

  -- Quiet dark room molding frame anchored near the window borders
  frame = {
    style = 'cozy_room',
    anchor = 'window',
    top_label = 'COZY STUDY // RAIN',
    bottom_label = 'warm lamp, rain & coffee',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = wood_molding(ctx.width, '+==', '==+', ctx.top_label),
        bottom = wood_molding(ctx.width, '+==', '==+', ctx.bottom_label),
        left = function(rel)
          local ch = (rel % 5 == 0) and '|' or ':'
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = (rel % 5 == 0) and '|' or ':'
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- PHOTO-REFERENCED INTERIOR SCENE:
  --   Left wall:   Tall floor-length curtained 2-pane rainy window + feathered floodlight + wide radiator tucked RIGHT under sill
  --   Center/Right: Perspective wooden desk occluding the lower-right of the radiator/curtain, with monitor, keyboard/mouse,
  --                 true-scale steaming coffee mug, mid-height shaded table lamp (+ warm wall halo), and floating shelf above
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Soft wispy coffee steam rising from the ceramic mug (~1.55s)
      steam = {
        interval_ms = 1550,
        initial_delay_ms = 900,
        states = {
          { s1 = '  (  )   ', s2 = '   )  (  ', s3 = '  (  )   ' },
          { s1 = '   )  (  ', s2 = '  (  )   ', s3 = '   ) (   ' },
          { s1 = '  ( )    ', s2 = '   ) (   ', s3 = '  (  )   ' },
          { s1 = '   ) (   ', s2 = '  ( )    ', s3 = '   )  (  ' },
        },
      },
      -- Raindrops sliding diagonally across the dark night windowpanes (~1.05s)
      win_rain = {
        interval_ms = 1050,
        initial_delay_ms = 750,
        states = { 1, 2, 3, 4 },
      },
      -- Standing outdoor floodlight + warm candle flame & monitor LED
      flood = {
        interval_ms = { 4800, 320, 260, 4200 },
        initial_delay_ms = 2200,
        states = {
          { lamp = '[===]', beam = true,  led = '*', flame = '^' },
          { lamp = '[---]', beam = false, led = '*', flame = '(' },
          { lamp = '[===]', beam = true,  led = '+', flame = ')' },
          { lamp = '[===]', beam = true,  led = '*', flame = '^' },
        },
      },
      -- Subtle twinkle on ceiling fairy lights & radiator warmth (~2.6s)
      warm_glow = {
        interval_ms = 2600,
        initial_delay_ms = 1400,
        states = { 1, 2, 3 },
      },
      -- Late-night apartment lights slowly toggling inside the panelka across the courtyard (~5.4s)
      panelka = {
        interval_ms = 5400,
        initial_delay_ms = 3200,
        states = { 1, 2, 3, 4 },
      },
      -- Rare distant thunderstorm lightning flash outside the rainy window (quick double-flicker every ~14-18s!)
      lightning = {
        interval_ms = { 16500, 140, 100, 170, 14500, 130, 12000 },
        initial_delay_ms = 6000,
        states = {
          { level = 0, bolt = 0 },
          { level = 2, bolt = 1 }, -- bright primary forked bolt + sky flash
          { level = 0, bolt = 0 }, -- split-second dark beat
          { level = 1, bolt = 1 }, -- dimmer after-flash shimmer
          { level = 0, bolt = 0 },
          { level = 2, bolt = 2 }, -- second distinct bolt path
          { level = 0, bolt = 0 },
        },
      },
      -- Sleeping cat curled up on the warm radiator: gentle tail sway & floating zzz (~2.4s)
      cat = {
        interval_ms = 2400,
        initial_delay_ms = 1600,
        states = {
          { z = '  z', face = '-.-', tail = '\\' },
          { z = ' z ', face = '-.-', tail = '|'  },
          { z = '  Z', face = '-w-', tail = '/'  },
          { z = '   ', face = '-.-', tail = '|'  },
        },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      -- Desk back edge sits at ~85% height (behind monitor chin) while window sill sits ~73% height!
      local desk_back = H - 5
      local rphase = s.win_rain or 1
      local gphase = s.warm_glow or 1

      local left_space = mask and (mask.left - 5) or math.floor(W * 0.25)
      local right_start = mask and (mask.right + 6) or math.floor(W * 0.75)
      local right_space = W - right_start + 1
      local has_left_wall = (left_space >= 24) and (H >= 24)

      -- Foreground desk left-back corner starts beside the monitor and slopes diagonally forward-left,
      -- naturally overlapping in front of the right curtain & corner of the radiator (just like the photo!)
      local desk_left = has_left_wall and math.max(left_space + 1, mask.left - 3) or 1

      -- 0. SUBTLE CEILING FAIRY LIGHTS (single delicate sparse strand along rows 1..2)
      if H >= 24 then
        local span = 24
        local x = 2
        local i = 0
        while x + span - 1 <= W - 1 do
          canvas:put(x, 1, '---.', 'BaDashFrameGrain')
          canvas:put(x + 4, 2, '\'---.---.---.---\'', 'BaDashFrameGrain')
          canvas:put(x + 21, 1, '.--', 'BaDashFrameGrain')
          local b1 = ((i + gphase) % 3) ~= 0
          local b2 = ((i + gphase + 1) % 3) ~= 0
          local b3 = ((i + gphase + 2) % 3) ~= 0
          canvas:put(x + 6,  2, b1 and '*' or '.', b1 and 'BaDashArt3' or 'BaDashArt1', true)
          canvas:put(x + 12, 2, b2 and '*' or '.', b2 and 'BaDashArt3' or 'BaDashArt1', true)
          canvas:put(x + 18, 2, b3 and '*' or '.', b3 and 'BaDashArt3' or 'BaDashArt1', true)
          x = x + span
          i = i + 1
        end
      end

      -- 1. LEFT WALL: FULL-HEIGHT WIDE APARTMENT WINDOW (extends cleanly to left edge, upper transom + wide ~1:1 main pane!)
      if has_left_wall then
        -- Window starts high (wy = 4, rod at y = 3 right under fairy lights — zero giant ceiling!)
        -- and spans the left wall up to a clean 2-col gap beside the foreground monitor casing
        local wx = 1
        local ww = left_space - 4 -- 2 cols for straight right curtain + 2 cols clean gap before monitor bezel
        local wy = 4
        local wbot = math.max(wy + 16, desk_back - 6)
        local sill_y = wbot + 1
        local transom_y = wy + 5 -- classic upper transom bar creates a wide, ~1:1 main glass pane below!
        local lt = s.lightning or { level = 0, bolt = 0 }
        local flash_lvl = lt.level or 0
        local win_frame_hl = (flash_lvl == 2) and 'BaDashHeaderAccent' or 'BaDashFrame'

        -- Dark curtain rod mounted high right beneath the ceiling fairy lights (clear of monitor top corner)
        canvas:put(1, wy - 1, string.rep('=', ww + 1) .. 'o', 'BaDashFrame', true)

        -- Wide window outer frame (catches a split-second silvery-blue glint during a lightning flash!)
        canvas:put(wx, wy,   string.rep('-', ww - 1) .. '+', win_frame_hl, true)
        canvas:put(wx, wbot, string.rep('-', ww - 1) .. '+', win_frame_hl, true)
        for y = wy + 1, wbot - 1 do
          canvas:put(wx + ww - 1, y, '|', win_frame_hl, true)
        end

        -- Rare distant thunderstorm lightning bolt & brief sky glow behind the panelka!
        local p_top = wbot - 12
        if flash_lvl > 0 then
          -- Brief pale lightning sky glare across the upper sky pane
          local glare_hl = (flash_lvl == 2) and 'BaDashHeaderAccent' or 'BaDashArtDim'
          for y = wy + 1, math.min(wbot - 2, p_top) do
            for x = wx + 2, wx + ww - 3, 5 do
              if (x + y) % 3 == 0 then
                canvas:put(x, y, flash_lvl == 2 and '.' or "'", glare_hl)
              end
            end
          end
          -- Jagged forked bolt streaking down behind the panelka rooftop
          local bolt_hl = (flash_lvl == 2) and 'BaDashHeader' or 'BaDashHeaderAccent'
          local fork_hl = (flash_lvl == 2) and 'BaDashHeaderAccent' or 'BaDashArtDim'
          local bolt_pts = (lt.bolt == 2) and {
            { dx = 18, ch = '/' }, { dx = 17, ch = '/' }, { dx = 18, ch = '\\' }, { dx = 19, ch = '\\' },
            { dx = 18, ch = '/' }, { dx = 17, ch = '/' }, { dx = 16, ch = '\\' }, { dx = 17, ch = '\\' },
            { dx = 16, ch = '/' }, { dx = 15, ch = '/' }, { dx = 16, ch = '\\' },
          } or {
            { dx = 11, ch = '\\' }, { dx = 12, ch = '\\' }, { dx = 11, ch = '/' }, { dx = 10, ch = '/' },
            { dx = 9,  ch = '\\' }, { dx = 10, ch = '\\' }, { dx = 9,  ch = '/' }, { dx = 8,  ch = '/' },
            { dx = 9,  ch = '\\' }, { dx = 10, ch = '\\' }, { dx = 9,  ch = '/' },
          }
          for idx, pt in ipairs(bolt_pts) do
            local by = wy + idx
            local bx = wx + pt.dx
            if by < p_top and bx > wx and bx < wx + ww - 2 then
              canvas:put(bx, by, pt.ch, bolt_hl, true)
              if flash_lvl == 2 and idx == 6 and bx - 2 > wx then
                canvas:put(bx - 1, by, '/', fork_hl, true)
                if by + 1 < p_top then
                  canvas:put(bx - 2, by + 1, '/', fork_hl, true)
                end
              end
            end
          end
        end

        -- Distant 9-story post-Soviet panelka looming across the rainy courtyard (behind the rain & floodlight!)
        local p_w = 23
        local p_x = wx + 2
        local pphase = s.panelka or 1
        if p_top > transom_y + 2 and p_x + p_w < wx + ww - 2 then
          local roof_hl = (flash_lvl == 2) and 'BaDashHeader'
            or (flash_lvl == 1 and 'BaDashHeaderAccent' or 'BaDashFrame')
          local top_hl = (flash_lvl > 0) and 'BaDashHeaderAccent' or 'BaDashFrameGrain'
          -- Rooftop TV antenna & prefab elevator machine shaft (rimmed in pale lightning light during flash!)
          canvas:put(p_x + 5,  p_top - 2, '_|_', top_hl, true)
          canvas:put(p_x + 12, p_top - 2, '+----+', top_hl, true)
          canvas:put(p_x + 6,  p_top - 1, '|', top_hl, true)
          canvas:put(p_x + 12, p_top - 1, '|    |', top_hl, true)
          -- Flat concrete roof parapet
          canvas:put(p_x, p_top, '.' .. string.rep('-', p_w - 2) .. '.', roof_hl, true)

          -- Prefab panel grid floors (5 window bays per floor + subtle concrete balcony ledges)
          local floors = {
            { dy = 1, kind = 'win' },
            { dy = 2, kind = 'seam' },
            { dy = 3, kind = 'win' },
            { dy = 4, kind = 'win' },
            { dy = 5, kind = 'seam' },
            { dy = 6, kind = 'win' },
            { dy = 7, kind = 'win' },
            { dy = 8, kind = 'seam' },
            { dy = 9, kind = 'win' },
            { dy = 10, kind = 'win' },
          }
          -- Cozy late-night lit apartments: { floor_dy, bay_1..5, hl, glyph, active_phases? }
          local lit_apts = {
            { dy = 1, bay = 2, hl = 'BaDashArt1',   ch = ':', phases = nil },
            { dy = 3, bay = 4, hl = 'BaDashArt3',   ch = '#', phases = { 1, 2, 4 } },
            { dy = 4, bay = 2, hl = 'BaDashArtDim', ch = '#', phases = nil }, -- late-night TV blue glow
            { dy = 6, bay = 1, hl = 'BaDashArt1',   ch = ':', phases = { 1, 3, 4 } },
            { dy = 7, bay = 3, hl = 'BaDashArt1',   ch = '#', phases = { 2, 3 } },
            { dy = 7, bay = 5, hl = 'BaDashArt1',   ch = ':', phases = nil },
            { dy = 9, bay = 4, hl = 'BaDashArt3',   ch = ':', phases = { 1, 2, 3 } },
          }
          for _, fl in ipairs(floors) do
            local fy = p_top + fl.dy
            if fy < wbot then
              if fl.kind == 'seam' then
                canvas:put(p_x, fy, '|-----[=]-----[=]-----|', 'BaDashFrameGrain', true)
              else
                canvas:put(p_x, fy, '| [ ] [ ] [ ] [ ] [ ] |', 'BaDashFrameGrain', true)
              end
            end
          end
          -- Ground floor / dark courtyard entrance
          if p_top + 11 < wbot then
            canvas:put(p_x, p_top + 11, '|=========[ ]=========|', 'BaDashFrameGrain', true)
          end
          -- Light up the occupied late-night panelka apartments
          for _, apt in ipairs(lit_apts) do
            local on = true
            if apt.phases then
              on = false
              for _, ph in ipairs(apt.phases) do
                if ph == pphase then
                  on = true
                  break
                end
              end
            end
            if on then
              local fy = p_top + apt.dy
              local bx = p_x + 2 + (apt.bay - 1) * 4
              if fy < wbot then
                canvas:put(bx, fy, '[' .. apt.ch .. ']', apt.hl, true)
              end
            end
          end
        end

        -- Cool midnight rain streaming on the window glass directly IN FRONT of the distant panelka!
        local rain_hl = (flash_lvl == 2) and 'BaDashHeader'
          or (flash_lvl == 1 and 'BaDashHeaderAccent' or 'BaDashArtDim')
        for y = wy + 1, wbot - 1 do
          for x = wx + 1, wx + ww - 3, 4 do
            local h = (x + y * 3 + rphase) % 5
            if h == 0 then
              canvas:put(x, y, '/', rain_hl)
            elseif h == 2 then
              canvas:put(x + 1, y, "'", flash_lvl == 2 and 'BaDashHeaderAccent' or 'BaDashDir')
            end
          end
        end

        -- Standing outdoor street floodlight casting a generous 3-tier feathered beam across the wide rainy pane!
        local fl_x = wx + ww - 7
        local fl_top = transom_y + 2
        for y = fl_top + 1, wbot - 1 do
          canvas:put(fl_x + 2, y, '|', 'BaDashFrameGrain', true)
        end
        canvas:put(fl_x - 1, fl_top,     s.flood.lamp, 'BaDashArt3', true)
        canvas:put(fl_x + 1, fl_top - 1, '___', 'BaDashFrame', true)

        if s.flood.beam then
          local cone_h = math.min(14, (wbot - 1) - (fl_top + 1))
          for dy = 1, cone_h do
            local cy = fl_top + dy
            local progress = dy / math.max(1, cone_h)
            local c_left = math.max(wx + 2, fl_x - 1 - math.floor(dy * 1.15))
            local c_right = math.min(fl_x + 1, fl_x + 2 - math.floor(dy * 0.16))

            local edge_hl = progress < 0.30 and 'BaDashArt3'
              or (progress < 0.65 and 'BaDashArt1' or 'BaDashFrameGrain')
            local core_hl = progress < 0.35 and 'BaDashArt3'
              or (progress < 0.70 and 'BaDashArt1' or 'BaDashFooter')

            if progress < 0.55 then
              canvas:put(c_left, cy, progress < 0.30 and '/' or ':', edge_hl)
              if c_right > c_left + 1 then
                canvas:put(c_right, cy, progress < 0.30 and '\\' or ':', edge_hl)
              end
            end

            for gx = c_left + 1, c_right - 1 do
              local span = math.max(1, c_right - c_left)
              local edge_dist = math.min(gx - c_left, c_right - gx) / span
              local h = (gx * 3 + cy * 5 + rphase) % 7
              if progress < 0.30 then
                local ch = (h == 0 or h == 3) and ':' or (h == 1 and '/' or '.')
                canvas:put(gx, cy, ch, core_hl)
              elseif progress < 0.65 then
                if edge_dist > 0.15 or h % 2 == 0 then
                  if h == 0 then
                    canvas:put(gx, cy, '/', 'BaDashArt3')
                  elseif h == 2 or h == 4 then
                    canvas:put(gx, cy, '.', core_hl)
                  elseif h == 5 then
                    canvas:put(gx, cy, ':', edge_hl)
                  end
                end
              else
                if edge_dist > 0.20 and (h == 1 or h == 4) then
                  canvas:put(gx, cy, h == 1 and '.' or "'", 'BaDashFrameGrain')
                end
              end
            end
          end
          local p_x = math.max(wx + 3, fl_x - 10)
          local p_w = math.min(10, (wx + ww - 3) - p_x)
          if p_w >= 4 then
            canvas:put(p_x, wbot - 1, string.rep('~', p_w), 'BaDashArt1')
          end
        end

        -- Classic upper horizontal transom bar (keeps the main rainy pane wide & square, never skinny!)
        canvas:put(wx, transom_y, string.rep('-', ww - 1) .. '+', win_frame_hl, true)
        -- Subtle vertical mullion ONLY in the upper transom pane + side latch handle `[` on the right jamb
        local t_mid = wx + math.floor(ww * 0.45)
        for y = wy + 1, transom_y - 1 do
          canvas:put(t_mid, y, '|', win_frame_hl, true)
        end
        canvas:put(t_mid, wy, '+', win_frame_hl, true)
        canvas:put(t_mid, transom_y, '+', win_frame_hl, true)
        local latch_y = transom_y + math.floor((wbot - transom_y) * 0.5)
        canvas:put(wx + ww - 1, latch_y, '[', 'BaDashFooter', true)

        -- Straight floor-length burgundy curtain draping down the right side of the window (left curtain cropped off-screen)
        for y = wy, H do
          canvas:put(wx + ww, y, '||', 'BaDashArt4', true)
        end

        -- Deep wooden window sill + potted leafy plant (left) & glowing jar candle (right)
        canvas:put(wx, sill_y, string.rep('=', ww) .. '=', 'BaDashFrame', true)
        local pl_x = wx + 3
        canvas:put(pl_x,     wbot - 2, '\\|/', 'BaDashArt2', true)
        canvas:put(pl_x - 1, wbot - 1, '~\\|/~', 'BaDashArt2', true)
        canvas:put(pl_x,     wbot,     '\\_/', 'BaDashArt4', true)
        local cd_x = wx + ww - 6
        if cd_x > pl_x + 5 then
          canvas:put(cd_x,     wbot - 2, ' ' .. s.flood.flame .. ' ', 'BaDashArt3', true)
          canvas:put(cd_x,     wbot - 1, '[|]', 'BaDashDesc', true)
          canvas:put(cd_x,     wbot,     '===', 'BaDashArt1', true)
          canvas:put(cd_x - 3, sill_y,   '=========', 'BaDashArt1', true)
          canvas:put(cd_x - 1, sill_y,   '=====', 'BaDashArt3', true)
        end

        -- WIDE CAST-IRON RADIATOR TUCKED UNDER THE WINDOW SILL + COZY SLEEPING CAT CURLED ON TOP!
        local rad_w = ww - 4
        if rad_w % 2 == 0 then
          rad_w = rad_w - 1 -- odd width for exact symmetric `| | | ... | |` cast-iron fins
        end
        local rad_x = wx + 1
        local has_cat = (sill_y + 7 <= H) and (rad_w >= 19)
        local rad_top = has_cat and (sill_y + 4) or (sill_y + 2)
        if rad_top <= H - 2 and rad_w >= 13 then
          -- Rounded radiator top rail + small side valve knob `=o`
          canvas:put(rad_x, rad_top, '.' .. string.rep('=', rad_w - 2) .. '.', 'BaDashFrame', true)
          if rad_x + rad_w + 1 < wx + ww then
            canvas:put(rad_x + rad_w, rad_top + 1, '=o', 'BaDashFooter', true)
          end
          -- Cast-iron vertical radiator fins extending cleanly off the bottom edge
          local ribs = '|' .. string.rep(' |', math.floor((rad_w - 1) / 2))
          for y = rad_top + 1, H do
            canvas:put(rad_x, y, ribs, 'BaDashFrameGrain', true)
            canvas:put(rad_x, y, '|', 'BaDashFrame', true)
            canvas:put(rad_x + rad_w - 1, y, '|', 'BaDashFrame', true)
          end

          if has_cat then
            local cat = s.cat or { z = '  z', face = '-.-', tail = '\\' }
            local cx = rad_x + 4
            -- Faint warm heat rising off the right half of the radiator beside the sleeping cat
            local heat = (gphase % 2 == 0) and '~   ~' or '  ~  '
            if cx + 16 < rad_x + rad_w - 2 then
              canvas:put(cx + 15, rad_top - 1, heat, 'BaDashFrameGrain')
            end
            -- Gentle floating sleep `z` tucked under the window sill
            canvas:put(cx + 5, rad_top - 3, cat.z, 'BaDashFrameGrain')
            -- Curled-up sleeping cat resting snugly on top of the warm radiator
            canvas:put(cx + 1, rad_top - 2, '/\\_/\\  .--.', 'BaDashFooter', true)
            canvas:put(cx,     rad_top - 1, '( ' .. cat.face .. ' )/    \\', 'BaDashFooter', true)
            canvas:put(cx + 2, rad_top - 1, cat.face, 'BaDashDesc', true)
            -- Little tucked paws on the radiator top + tail curving gently over the warm front edge!
            canvas:put(cx + 1, rad_top,     '(")_(")', 'BaDashDesc', true)
            canvas:put(cx + 11, rad_top,    '~\\', 'BaDashFooter', true)
            if rad_top + 1 <= H then
              canvas:put(cx + 13, rad_top + 1, cat.tail, 'BaDashFooter', true)
            end
          else
            local heat = (gphase % 2 == 0) and '~   ~   ~   ~   ~' or '  ~   ~   ~   ~  '
            canvas:put(rad_x + 4, sill_y + 1, heat:sub(1, rad_w - 8), 'BaDashFrameGrain')
          end
        end
      end

      -- 2. BACK-RIGHT WALL: WIDE 3-TIER WALL-MOUNTED WOODEN BOOKSHELF (above the desk lamp & mug, ZERO legs!)
      local bk_bot_edge = nil
      if right_space >= 22 and H >= 24 then
        local wide_bk = (right_space >= 36) and (desk_back >= 28)
        if wide_bk then
          -- Wide 34-col x 15-row (~34u x 30u) hanging 3-tier bookshelf centered cleanly on the upper-right wall
          local bk_w = math.min(34, right_space - 6)
          local bk_x = right_start + math.max(2, math.floor((right_space - bk_w) / 2))
          local bk_bot = math.min(21, desk_back - 13)
          local bk_top = bk_bot - 14
          bk_bot_edge = bk_bot

          if bk_top >= 5 then
            -- Flat hardcover stack & small desk clock resting on top of the wall bookshelf
            canvas:put(bk_x + 9,  bk_top - 2, '.--------.', 'BaDashFrame', true)
            canvas:put(bk_x + 8,  bk_top - 1, '|==========|', 'BaDashArt4', true)
            canvas:put(bk_x + bk_w - 7, bk_top - 2, '.---.', 'BaDashFooter', true)
            canvas:put(bk_x + bk_w - 7, bk_top - 1, '| o |', 'BaDashFrame', true)

            -- Clean wide outer cabinet frame (solid top & bottom shelves, NO legs!)
            canvas:put(bk_x, bk_top, '+' .. string.rep('=', bk_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(bk_x, bk_bot, '+' .. string.rep('=', bk_w - 2) .. '+', 'BaDashFrame', true)
            for y = bk_top + 1, bk_bot - 1 do
              canvas:put(bk_x,          y, '|', 'BaDashFrame', true)
              canvas:put(bk_x + bk_w - 1, y, '|', 'BaDashFrame', true)
            end

            -- Subtle warm upward glow from the table lamp catching the bottom-right underside of the shelf!
            local lit_w = math.min(13, math.floor(bk_w * 0.4))
            canvas:put(bk_x + bk_w - lit_w - 1, bk_bot, string.rep('=', lit_w) .. '+', 'BaDashArt1', true)

            -- 2 interior divider shelves creating 3 wide balanced tiers
            local s1 = bk_top + 4
            local s2 = bk_top + 9
            canvas:put(bk_x, s1, '+' .. string.rep('-', bk_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(bk_x, s2, '+' .. string.rep('-', bk_w - 2) .. '+', 'BaDashFrame', true)

            -- Tier 1 (bk_top + 1 .. s1 - 1): varied novels, reference books & leaning paperbacks
            canvas:put(bk_x + 2,  s1 - 3, '._._.._.._.', 'BaDashFrameGrain', true)
            canvas:put(bk_x + 2,  s1 - 2, '| | || || |', 'BaDashArt4', true)
            canvas:put(bk_x + 2,  s1 - 1, '| | || || |', 'BaDashArt4', true)
            canvas:put(bk_x + 4,  s1 - 2, '| |', 'BaDashFooter', true)
            canvas:put(bk_x + 4,  s1 - 1, '| |', 'BaDashFooter', true)
            canvas:put(bk_x + 9,  s1 - 2, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 9,  s1 - 1, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 14, s1 - 2, '/ /', 'BaDashFrame', true)
            canvas:put(bk_x + 15, s1 - 1, '/ /', 'BaDashFrame', true)
            canvas:put(bk_x + 20, s1 - 2, '| || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 20, s1 - 1, '| || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 23, s1 - 2, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 23, s1 - 1, '| |', 'BaDashArt4', true)

            -- Tier 2 (s1 + 1 .. s2 - 1): framed moon print + horizontal book stack + tall volumes
            canvas:put(bk_x + 2,  s2 - 4, '+-------+', 'BaDashFrame', true)
            canvas:put(bk_x + 2,  s2 - 3, '| . ( * |', 'BaDashFrame', true)
            canvas:put(bk_x + 4,  s2 - 3, '. ( *', 'BaDashDesc', true)
            canvas:put(bk_x + 2,  s2 - 2, '| /\\/\\  |', 'BaDashFrame', true)
            canvas:put(bk_x + 4,  s2 - 2, '/\\/\\', 'BaDashFooter', true)
            canvas:put(bk_x + 2,  s2 - 1, '+-------+', 'BaDashFrame', true)
            -- Horizontal book stack in the middle
            canvas:put(bk_x + 13, s2 - 3, '.------.', 'BaDashFrameGrain', true)
            canvas:put(bk_x + 13, s2 - 2, '|======|', 'BaDashArt2', true)
            canvas:put(bk_x + 12, s2 - 1, '|========|', 'BaDashArt4', true)
            -- Tall upright volumes on the right
            canvas:put(bk_x + 23, s2 - 3, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 23, s2 - 2, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 23, s2 - 1, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 26, s2 - 3, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 26, s2 - 2, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 26, s2 - 1, '| |', 'BaDashArtDim', true)

            -- Tier 3 (s2 + 1 .. bk_bot - 1): vinyl records, ceramic trinket box & lamp-lit leaning books
            canvas:put(bk_x + 2,  bk_bot - 3, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 2,  bk_bot - 2, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 2,  bk_bot - 1, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 5,  bk_bot - 3, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 5,  bk_bot - 2, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 5,  bk_bot - 1, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 16, bk_bot - 2, '.---.', 'BaDashFooter', true)
            canvas:put(bk_x + 16, bk_bot - 1, '|===|', 'BaDashFrame', true)
            canvas:put(bk_x + 23, bk_bot - 2, '/ / /', 'BaDashArt1', true)
            canvas:put(bk_x + 24, bk_bot - 1, '/ / /', 'BaDashArt1', true)

            -- Trailing potted ivy perched on the top-left corner, cascading gently over the left side
            canvas:put(bk_x + 2, bk_top - 2, '\\|/', 'BaDashArt2', true)
            canvas:put(bk_x + 2, bk_top - 1, '\\_/', 'BaDashArt4', true)
            canvas:put(bk_x,     bk_top,     '/', 'BaDashArt2', true)
            canvas:put(bk_x - 1, bk_top + 1, '~|', 'BaDashArt2', true)
            canvas:put(bk_x - 1, bk_top + 2, '\\~', 'BaDashArt2', true)
            canvas:put(bk_x - 1, bk_top + 3, 'v', 'BaDashArt2', true)
          end
        else
          -- Compact floating wooden shelf fallback for narrower terminals
          local sh_w = math.min(20, right_space - 4)
          local sh_x = right_start + math.max(1, math.floor((right_space - sh_w) / 2))
          local sh_y = 11
          if sh_w >= 14 and desk_back - sh_y >= 14 then
            canvas:put(sh_x, sh_y, string.rep('=', sh_w), 'BaDashFrame', true)
            canvas:put(sh_x + 2, sh_y + 1, '|\\', 'BaDashFrameGrain', true)
            canvas:put(sh_x + sh_w - 4, sh_y + 1, '/|', 'BaDashFrameGrain', true)
            canvas:put(sh_x + 1, sh_y - 2, '\\|/', 'BaDashArt2', true)
            canvas:put(sh_x + 1, sh_y - 1, '\\_/', 'BaDashArt4', true)
            canvas:put(sh_x + 6, sh_y - 2, '| || |', 'BaDashArt4', true)
            canvas:put(sh_x + 6, sh_y - 1, '| || |', 'BaDashArt4', true)
          end
        end
      end

      -- 3. 3D-PERSPECTIVE FOREGROUND WOODEN DESK (angles down-left in front of the right curtain & radiator corner!)
      -- Clip desk surface behind the monitor casing on rows <= monitor chin so nothing leaks inside the bezel!
      local mon_l = mask and (mask.left - 4) or nil
      local mon_r = mask and (mask.right + 4) or nil
      local mon_bot = mask and (mask.bottom + 2) or 0
      ---@param y integer
      ---@param x1 integer
      ---@param x2 integer
      ---@param pat string
      ---@param hl string
      local function desk_span(y, x1, x2, pat, hl)
        if x2 < x1 then return end
        local function draw_seg(a, b)
          if b < a then return end
          local len = b - a + 1
          local fill = string.rep(pat, math.ceil(len / #pat) + 1):sub(1, len)
          canvas:put(a, y, fill, hl, true)
        end
        if mon_l and mon_r and y <= mon_bot then
          draw_seg(x1, math.min(x2, mon_l - 1))
          draw_seg(math.max(x1, mon_r + 1), x2)
        else
          draw_seg(x1, x2)
        end
      end

      if has_left_wall then
        if not (mon_l and desk_left >= mon_l and desk_left <= mon_r and desk_back <= mon_bot) then
          canvas:put(desk_left, desk_back, '.', 'BaDashFrame', true)
        end
        desk_span(desk_back, desk_left + 1, W, '=', 'BaDashFrame')
        for dy = 1, H - desk_back do
          local y = desk_back + dy
          local lx = math.max(1, desk_left - dy * 2)
          if not (mon_l and lx >= mon_l and lx <= mon_r and y <= mon_bot) then
            canvas:put(lx, y, '/', 'BaDashFrame', true)
          end
          local pat = (dy % 2 == 1) and '---===---===---===---===---===' or '   ~       .       ~       .  '
          desk_span(y, lx + 1, W, pat, 'BaDashFrameGrain')
        end
      else
        desk_span(desk_back, 1, W, '=', 'BaDashFrame')
        for dy = 1, H - desk_back do
          local y = desk_back + dy
          local pat = (dy % 2 == 1) and '---===---===---===---===---===' or '   ~       .       ~       .  '
          desk_span(y, 1, W, pat, 'BaDashFrameGrain')
        end
      end

      -- 4. FOREGROUND RIGHT DESK OBJECTS (PHOTO-ACCURATE SCALE & PLACEMENT):
      --    4a. Mid-height fabric-shaded table lamp with soft radial wall halo, pull-chain & warm tabletop sheen
      --    4b. True-proportion ceramic coffee mug (11x5 body + 3-col handle) slightly forward of the lamp, beside mouse
      if right_space >= 20 and H >= 22 then
        local wide_fg = (right_space >= 32) and (H >= 28)

        -- 4a. SHADED TABLE LAMP (sits at realistic mid-lower height beside the monitor, base at desk_back + 2)
        local lamp_x = wide_fg and (W - 8) or (W - 6)
        local lamp_base_y = math.min(H - 2, desk_back + 2)
        local lamp_y = wide_fg and (lamp_base_y - 12) or (lamp_base_y - 10)
        if lamp_x - 6 >= right_start + 6 then
          local shade_h = wide_fg and 5 or 4
          local shade_bot = lamp_y + shade_h - 1

          -- Soft localized warm wall halo radiating around the lamp shade (stays cleanly below the wall bookshelf!)
          local halo_min_y = bk_bot_edge and (bk_bot_edge + 1) or 4
          for hy = math.max(halo_min_y, lamp_y - 2), shade_bot + 5 do
            if hy >= 4 and hy < desk_back then
              local dy = hy - (lamp_y + 2)
              local rad = (wide_fg and 10 or 7) - math.floor(math.abs(dy) * 0.7)
              if rad >= 4 then
                for hx = math.max(right_start + 2, lamp_x - rad), math.min(W - 1, lamp_x + rad) do
                  local dist = math.abs(hx - lamp_x) + math.abs(dy) * 1.4
                  if dist > 4.5 and ((hx * 3 + hy * 5 + gphase) % 7 == 0) then
                    local hl = dist < 8.5 and 'BaDashArt1' or 'BaDashFrameGrain'
                    canvas:put(hx, hy, dist < 7.5 and '.' or "'", hl)
                  end
                end
              end
            end
          end

          -- Glowing trapezoidal linen lampshade
          if wide_fg then
            canvas:put(lamp_x - 4, lamp_y,     '.-------.', 'BaDashArt1', true)
            canvas:put(lamp_x - 5, lamp_y + 1, '/:::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 2, '|:::::::::|', 'BaDashArt3', true)
            canvas:put(lamp_x - 6, lamp_y + 3, '/:::::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 6, lamp_y + 4, '\'===========\'', 'BaDashArt1', true)
          else
            canvas:put(lamp_x - 3, lamp_y,     '.-----.', 'BaDashArt1', true)
            canvas:put(lamp_x - 4, lamp_y + 1, '/:::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 2, '/:::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 3, '\'=========\'', 'BaDashArt1', true)
          end

          -- Warm downward light pool spilling smoothly onto the wooden tabletop right beneath the lamp
          local pool_l = math.max(right_start, lamp_x - 15)
          local pool_r = math.min(W, lamp_x + 6)
          if pool_r > pool_l then
            canvas:put(pool_l, desk_back, string.rep('=', pool_r - pool_l + 1), 'BaDashArt1', true)
            local hot_l = math.max(pool_l, lamp_x - 6)
            local hot_r = math.min(pool_r, lamp_x + 4)
            canvas:put(hot_l, desk_back, string.rep('=', hot_r - hot_l + 1), 'BaDashArt3', true)
            for ty = desk_back + 1, math.min(H, lamp_base_y + 1) do
              local span_l = math.max(right_start + 1, lamp_x - 9)
              local span_r = math.min(W - 1, lamp_x + 6)
              canvas:put(span_l, ty, string.rep(' ', span_r - span_l + 1), 'BaDashNormal', true)
              for gx = span_l, span_r do
                if (gx + ty) % 3 == 0 then
                  local near = math.abs(gx - lamp_x) <= 5
                  canvas:put(gx, ty, near and '.' or '~', near and 'BaDashArt1' or 'BaDashFrameGrain', true)
                end
              end
            end
          end

          -- Slim dark metal lamp stem + delicate pull-chain `:` + flat weighted round base on desk
          for y = shade_bot + 1, lamp_base_y - 1 do
            canvas:put(lamp_x, y, '|', 'BaDashFrame', true)
          end
          if shade_bot + 3 < lamp_base_y then
            canvas:put(lamp_x + 2, shade_bot + 1, ':', 'BaDashArt1', true)
            canvas:put(lamp_x + 2, shade_bot + 2, 'o', 'BaDashArt3', true)
          end
          canvas:put(lamp_x - 3, lamp_base_y, '.====.', 'BaDashFrame', true)
          canvas:put(lamp_x - 2, lamp_base_y, '====', 'BaDashArt1', true)
        end

        -- 4b. TRUE-SCALE FOREGROUND CERAMIC COFFEE MUG (11-col body x 5 rows = ~1:1 real mug, forward of lamp!)
        local mx = right_start + (wide_fg and 4 or 1)
        local mug_bot = H - 1 -- Leaves 1 clean row of foreground desk edge below the mug, matching the photo!
        local my = mug_bot - 5
        -- Subtle wispy steam rising gently above the coffee
        canvas:put(mx + 1, my - 3, s.steam.s1, 'BaDashFrameGrain', true)
        canvas:put(mx + 1, my - 2, s.steam.s2, 'BaDashFooter', true)
        canvas:put(mx + 1, my - 1, s.steam.s3, 'BaDashDesc', true)

        -- Clean 11-col ceramic body + 3-col curved handle (5 rows tall + rim shadow = true mug!)
        -- Shadow side in muted terracotta/stone (Art4); right wall & handle catch warm amber rim-light from the lamp!
        canvas:put(mx + 1, my,     '.-------.', 'BaDashDesc', true)
        canvas:put(mx,     my + 1, '/ ~~~~~~~ \\', 'BaDashDesc', true)
        canvas:put(mx + 2, my + 1, '~~~~~~~', 'BaDashArt1', true)
        canvas:put(mx,     my + 2, '|\'-------\'|_', 'BaDashArt4', true)
        canvas:put(mx + 1, my + 2, '\'-------\'', 'BaDashDesc', true)
        canvas:put(mx + 10, my + 2, '|_', 'BaDashArt1', true)
        canvas:put(mx,     my + 3, '|         | \\', 'BaDashArt4', true)
        canvas:put(mx + 10, my + 3, '| \\', 'BaDashArt3', true)
        canvas:put(mx,     my + 4, '|         |_/', 'BaDashArt4', true)
        canvas:put(mx + 10, my + 4, '|_/', 'BaDashArt1', true)
        canvas:put(mx + 1, mug_bot, '\\_______/', 'BaDashArt4', true)
        canvas:put(mx + 7, mug_bot, '__/', 'BaDashArt1', true)

        -- Subtle closed notebook & pen resting flat in the bottom-right foreground corner of the desk (if space!)
        if wide_fg and W - (mx + 16) >= 14 and H >= 34 then
          local nx = W - 12
          canvas:put(nx,     H - 1, '.---------.', 'BaDashFrame', true)
          canvas:put(nx - 1, H,     '/=========/', 'BaDashArt1', true)
        end
      end

      -- 5. CENTRAL FOREGROUND MONITOR + STAND + KEYBOARD & MOUSE
      if mask then
        draw_monitor_frame(canvas, mask, W, H, desk_back, s.flood.led)
      end
    end,
  },
}
