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
    mask_pad_y = 1,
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
      -- Right tall panelka apartment lights & flickering late-night blue CRT TV window
      win_r = {
        interval_ms = { 4800, 5900, 3800, 5200 },
        initial_delay_ms = 3200,
        states = {
          { ['8:2'] = 'warm', ['7:1'] = 'dim', ['6:3'] = 'warm', ['5:2'] = 'tv', ['4:1'] = 'warm', ['3:3'] = 'dim', ['2:2'] = 'warm' },
          { ['8:2'] = 'warm', ['7:3'] = 'warm', ['6:3'] = 'warm', ['5:2'] = 'tv', ['4:1'] = 'dim', ['2:2'] = 'warm' },
          { ['8:2'] = 'dim',  ['7:3'] = 'warm', ['5:2'] = 'tv', ['4:1'] = 'warm', ['3:1'] = 'warm', ['2:2'] = 'warm' },
          { ['8:2'] = 'warm', ['6:3'] = 'warm', ['5:2'] = 'dim', ['4:1'] = 'warm', ['3:3'] = 'dim', ['2:2'] = 'warm' },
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
      -- Cold-air breath / cigarette smoke from the hooded figure by the courtyard bench (~1.7s)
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
      -- Solitary late-night sedan creeping quietly across the snow-packed courtyard road
      car = {
        interval_ms = { 1150, 1150, 1150, 1150, 1150, 1150, 1150, 1150, 1150, 6400 },
        initial_delay_ms = 2800,
        states = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 0 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local street_y = H - 3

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
      local curb_y = street_y - 1

      -- 2. LEFT FLANK: Classic 5-Story Khrushchevka + Tall Background Panelka + Bent Sodium Streetlamp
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
          -- Warm cone of sodium light on the falling snow & sidewalk
          if s.lamp.glow then
            canvas:put(lp_x - 4, lp_top + 2, '/ . \\', 'BaDashArt4')
            canvas:put(lp_x - 5, lp_top + 3, '/  :  \\', 'BaDashFrameGrain')
            canvas:put(lp_x - 4, curb_y,     '~~~', 'BaDashArt3')
          end
        end
      end

      -- 3. RIGHT FLANK: Towering 8-Story Panelka + Bare Winter Tree + Courtyard Bench + Hooded Doomer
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

        -- Courtyard bench, bare winter tree & lone hooded figure smoking in the snowfall
        if p_x - right_start >= 14 then
          local fig_x = right_start + 5
          -- Bent sodium courtyard lamp illuminating the bench
          local lamp_x = right_start + 2
          local lamp_top = curb_y - 8
          canvas:put(lamp_x,     lamp_top,     '--.', 'BaDashArt1', true)
          canvas:put(lamp_x + 2, lamp_top + 1, s.lamp.bulb, 'BaDashArt3', true)
          for y = lamp_top + 1, curb_y - 1 do
            canvas:put(lamp_x, y, '|', 'BaDashArt1', true)
          end
          canvas:put(lamp_x - 1, curb_y, '_|_', 'BaDashDesc', true)

          -- Lone hooded doomer figure standing quietly by the bench, cold breath / smoke rising
          canvas:put(fig_x + 2, curb_y - 7, s.smoke.s1, 'BaDashFooter')
          canvas:put(fig_x + 2, curb_y - 6, s.smoke.s2, 'BaDashArt2')
          canvas:put(fig_x + 2, curb_y - 5, s.smoke.s3, 'BaDashArt2')
          canvas:put(fig_x,     curb_y - 4, '.-.', 'BaDashFrame', true)
          canvas:put(fig_x,     curb_y - 3, '(o)', 'BaDashFooter', true)
          canvas:put(fig_x + 3, curb_y - 3, '*', 'BaDashArt4', true)
          canvas:put(fig_x - 1, curb_y - 2, '/|||\\', 'BaDashFrame', true)
          canvas:put(fig_x,     curb_y - 1, '| |', 'BaDashFrame', true)
          canvas:put(fig_x,     curb_y,     '/ \\', 'BaDashFrameGrain', true)

          -- Snowy wooden dvor bench beside the figure
          local bn_x = fig_x + 6
          if bn_x + 8 < p_x then
            canvas:put(bn_x, curb_y - 2, '_______', 'BaDashDesc', true)
            canvas:put(bn_x, curb_y - 1, '|=====|', 'BaDashArt1', true)
            canvas:put(bn_x, curb_y,     '|     |', 'BaDashFrameGrain', true)
          end
        end
      end

      -- 4. FULL-WIDTH BOTTOM: Snow-Packed Dvor Curb, Slushy Road & Occasional Late-Night Sedan
      canvas:tile_row(street_y, '_.-~~-._  ..  ', 'BaDashDesc', 0)
      if street_y + 1 <= H then
        canvas:tile_row(street_y + 1, '   ---      .      ---     ', 'BaDashFrameGrain', 0)
        -- Solitary late-night car creeping slowly past the dark panel blocks
        local cstep = s.car or 0
        if cstep > 0 then
          local car = ' .--===--.  '
          local body = '[o==___==(*)>'
          local total_travel = W + #body
          local cx = math.floor(((cstep - 1) / 9) * total_travel) - #body + 1
          canvas:put(cx, street_y,     car, 'BaDashArt1', true)
          canvas:put(cx, street_y + 1, body, 'BaDashArt1', true)
          canvas:put(cx + 1, street_y + 1, 'o', 'BaDashArt4', true) -- dim red taillight
          canvas:put(cx + #body - 4, street_y + 1, '(*)>', 'BaDashArt3', true) -- warm headlight beam
        end
      end
      if street_y + 2 <= H then
        canvas:tile_row(street_y + 2, '==  ..  ====  ..  ==  ..  ', 'BaDashFrameGrain', 0)
      end
      if street_y + 3 <= H then
        canvas:tile_row(street_y + 3, '  .   ~    .    ~    .   ~  ', 'BaDashFooter', 0)
      end
    end,
  },
}
