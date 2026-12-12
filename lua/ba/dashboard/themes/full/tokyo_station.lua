-- Full-Canvas Theme: Tokyo // Yamanote Station (Full-Width Midnight Overpass & Rainy Neon Alley)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal metro gantry frame beam of exact display `width`
---@param width integer
---@param label? string
---@return BA.dashboard.Segment[]
local function metro_beam(width, label)
  local left_cap = '[=][o]=='
  local right_cap = '==[o][=]'
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '+==='
  ---@param n integer
  ---@param offset integer
  ---@return BA.dashboard.Segment[]
  local function track_fill(n, offset)
    local segs = {}
    local buf = {}
    local cur_hl = nil
    for i = 1, n do
      local idx = ((i - 1 + offset) % #pattern) + 1
      local ch = pattern:sub(idx, idx)
      local hl = ch == '+' and 'BaDashFrameAccent' or 'BaDashFrame'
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

  local out = {
    { '[=]', hl = 'BaDashFrame' },
    { '[o]', hl = 'BaDashArt2' },
    { '==', hl = 'BaDashFrame' },
  }

  if label and #label > 0 and #label + 4 <= inner then
    local plaque = '[ ' .. label .. ' ]'
    local rem = inner - #plaque
    local left_n = math.floor(rem / 2)
    local right_n = rem - left_n
    vim.list_extend(out, track_fill(left_n, 0))
    out[#out + 1] = { plaque, hl = 'BaDashFrameAccent' }
    vim.list_extend(out, track_fill(right_n, left_n))
  else
    vim.list_extend(out, track_fill(inner, 0))
  end

  out[#out + 1] = { '==', hl = 'BaDashFrame' }
  out[#out + 1] = { '[o]', hl = 'BaDashArt2' }
  out[#out + 1] = { '[=]', hl = 'BaDashFrame' }
  return out
end

--- Draw a tall Tokyo skyscraper body with lit windows
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param top_y integer
---@param bottom_y integer
---@param w integer
---@param win_hl string
local function draw_tower(canvas, x, top_y, bottom_y, w, win_hl)
  if w < 5 or bottom_y - top_y < 3 then
    return
  end
  local top_cap = '.' .. string.rep('-', w - 2) .. '.'
  canvas:put(x, top_y, top_cap, 'BaDashArt1', true)
  for y = top_y + 1, bottom_y do
    if (y - top_y) % 4 == 0 then
      canvas:put(x, y, '|' .. string.rep('-', w - 2) .. '|', 'BaDashArt1', true)
    else
      canvas:put(x, y, '|' .. string.rep(' ', w - 2) .. '|', 'BaDashArt1', true)
      for wx = x + 2, x + w - 3, 3 do
        local h = (wx * 7 + y * 13) % 5
        if h == 0 then
          canvas:put(wx, y, '::', win_hl, true)
        elseif h == 2 then
          canvas:put(wx, y, '..', 'BaDashDesc', true)
        elseif h == 4 then
          canvas:put(wx, y, ':', 'BaDashArt4', true)
        end
      end
    end
  end
end

---@type BA.dashboard.Theme
return {
  id = 'tokyo_station_full',
  label = 'TOKYO // YAMANOTE FULL',

  -- Electric violet & Yamanote mint-jade midnight neon palette (with 256/16-color fallbacks)
  palette = {
    Normal       = { fg = '#a9b1d6', bg = '#111321', ctermfg = 146, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#4b477a',                 ctermfg = 61,                 cterm16_fg = 'Blue' },
    FrameGrain   = { fg = '#2d2f4d',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#5de4c7', bold = true,    ctermfg = 86,                 cterm16_fg = 'Cyan' },
    Header       = { fg = '#5de4c7', bold = true,    ctermfg = 86,                 cterm16_fg = 'Cyan' },
    HeaderAccent = { fg = '#bb9af7',                 ctermfg = 141,                cterm16_fg = 'Magenta' },
    Icon         = { fg = '#5de4c7',                 ctermfg = 86,                 cterm16_fg = 'Cyan' },
    Key          = { fg = '#ff9e64', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#d5dcf7',                 ctermfg = 253,                cterm16_fg = 'White' },
    Title        = { fg = '#bb9af7', bold = true,    ctermfg = 141,                cterm16_fg = 'Magenta' },
    Dir          = { fg = '#585f89',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#c4cbf0',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#757da6',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#5de4c7', bold = true,    ctermfg = 86,                 cterm16_fg = 'Cyan' },
    Art1         = { fg = '#525c8a',                 ctermfg = 61,                 cterm16_fg = 'Blue' },
    Art2         = { fg = '#5de4c7', bold = true,    ctermfg = 86,                 cterm16_fg = 'Cyan' },
    Art3         = { fg = '#f7768e', bold = true,    ctermfg = 204,                cterm16_fg = 'Magenta' },
    Art4         = { fg = '#ff9e64', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    ArtDim       = { fg = '#7aa2f7',                 ctermfg = 111,                cterm16_fg = 'Blue' },
  },

  -- Subway LED-tube pure-ASCII NEOVIM banner (all lines exact 50 cols)
  header = {
    { { '+--+ +-+ +-----+ +------+ +-+  +-+ +---+ +-+   +-+', hl = 'BaDashHeader' } },
    { { '| \\ \\| | | +---+ | +--+ | | |  | |  | |  |  \\ /  |', hl = 'BaDashHeader' } },
    { { '| |\\ \\ | | +--+  | |  | | | \\  / |  | |  | | v | |', hl = 'BaDashHeaderAccent' } },
    { { '| | \\  | | +---+ | +--+ |  \\ \\/ /   | |  | |   | |', hl = 'BaDashHeaderAccent' } },
    { { '+-+  +-+ +-----+ +------+   +--+   +---+ +-+   +-+', hl = 'BaDashKey' } },
  },

  subtitle = {
    { '[o] ', hl = 'BaDashArt2' },
    { 'yamanote line // shibuya 00:47', hl = 'BaDashTitle' },
    { ' [o]', hl = 'BaDashArt2' },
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

  startup_icon = '> ',

  quotes = {
    'last train hums over wet steel',
    'green line glowing in midnight rain',
    'warm coffee from a corner machine',
    'next stop: clean refactor',
    'steady rails through neon fog',
  },

  -- Ambient togglable weather: crisp diagonal Tokyo midnight rain across the whole canvas
  weather = {
    kind = 'rain',
    interval_ms = 225,
    max_particles = 13,
    spawn_chance = 0.42,
    glyphs = { '/', '/', "'", ',' },
    hls = { 'BaDashArtDim', 'BaDashArt2', 'BaDashDir' },
  },

  -- Outer metro gantry frame anchored near the window borders
  frame = {
    style = 'metro',
    anchor = 'window',
    top_label = 'TOKYO // YAMANOTE',
    bottom_label = 'shibuya 00:47',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = metro_beam(ctx.width, ctx.top_label),
        bottom = metro_beam(ctx.width, ctx.bottom_label),
        left = function(rel)
          local is_sig = (rel % 6) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_sig and 'o' or ':', hl = is_sig and 'BaDashArt2' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_sig = (rel % 6) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_sig and 'o' or ':', hl = is_sig and 'BaDashArt2' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Full-width Yamanote viaduct, flanking neon alleys & wet avenue
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Midnight Yamanote train sweeping smoothly across the ENTIRE width of the screen,
      -- then leaving quiet empty tracks for ~5.4s before the next train arrives
      train = {
        interval_ms = { 900, 900, 900, 900, 900, 900, 900, 900, 900, 5400 },
        initial_delay_ms = 1200,
        states = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 0 },
      },
      -- Alternating viaduct railway crossing signals (~1.8s)
      signals = {
        interval_ms = 1800,
        initial_delay_ms = 900,
        states = { '(*)( )', '( )(*)' },
      },
      -- Blinking rooftop radio tower warning beacons (~2.3s on, 0.75s dim)
      beacon = {
        interval_ms = { 2300, 750 },
        initial_delay_ms = 1500,
        states = { '*', '.' },
      },
      -- Glowing arcade, vending machine, ramen steam & cyber billboard hum
      neon = {
        interval_ms = { 4400, 600, 3400, 700 },
        initial_delay_ms = 2300,
        states = {
          { vend = '[o][o]', cyber = '* CYBER', arc = 'ARC ', steam = '( )' },
          { vend = '[*][o]', cyber = '  CYBER', arc = 'ARC ', steam = ') (' },
          { vend = '[o][o]', cyber = '* CYBER', arc = 'AR* ', steam = '( )' },
          { vend = '[o][*]', cyber = '+ CYBER', arc = 'ARC ', steam = ' )(' },
        },
      },
      -- Rain-slicked avenue neon puddle shimmer (~2.0s)
      puddles = {
        interval_ms = 2000,
        initial_delay_ms = 1600,
        states = { 0, 3, 6, 3 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local ground_y = H - 3

      -- 1. FULL-WIDTH ELEVATED YAMANOTE VIADUCT ACROSS THE TOP SKY (rows 1..3, unbroken edge-to-edge)
      if H >= 16 then
        -- Row 1: catenary poles + gliding full-width Yamanote train (28 chars long)
        canvas:tile_row(1, '------------------+', 'BaDashFrameGrain', 0)
        local train_str = '[===][===][===][===][===][o]'
        local step = s.train or 0
        if step > 0 then
          local total_travel = W + #train_str
          local pos_x = math.floor(((step - 1) / 9) * total_travel) - #train_str + 1
          canvas:put(pos_x, 1, train_str, 'BaDashArt2', true)
          canvas:put(pos_x + #train_str - 3, 1, '[o]', 'BaDashDesc', true)
        end
        -- Row 2: continuous steel rail bed + centered station signboard + flanking crossing signals
        canvas:tile_row(2, '=', 'BaDashArt1', 0)
        local sign = '[  YAMANOTE LINE  ]'
        if W >= #sign + 24 then
          local sx = math.floor((W - #sign) / 2) + 1
          canvas:put(sx, 2, sign, 'BaDashArt2', true)
          canvas:put(math.max(4, math.floor(W * 0.14)), 2, s.signals, 'BaDashArt4', true)
          canvas:put(math.min(W - 9, math.floor(W * 0.82)), 2, s.signals, 'BaDashArt4', true)
        end
        -- Row 3: unbroken full-width steel bridge truss
        canvas:tile_row(3, '/\\', 'BaDashFrameGrain', 0)
      end

      -- 2. FLANKING CONCRETE OVERPASS PILLARS & TOKYO NEON ALLEYS (left & right of centered menu)
      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local street_y = ground_y - 1

      -- Left flank: towering neon skyscrapers + vertical [N][E][O] sign + [ARCADE] & [RAMEN]
      if left_space >= 16 and H >= 22 then
        -- Inner viaduct support pillar near menu cutout
        local lp_x = left_space - 3
        for y = 4, street_y do
          canvas:put(lp_x, y, '||', 'BaDashArt1', true)
        end

        -- Background high-rise tower with blinking rooftop radio beacon
        local t1_top = math.max(8, street_y - 20)
        local t1_w = math.min(9, math.max(6, math.floor(left_space * 0.24)))
        draw_tower(canvas, 3, t1_top, street_y, t1_w, 'BaDashArtDim')
        canvas:put(3 + math.floor(t1_w / 2), t1_top - 2, s.beacon, 'BaDashArt3', true)
        canvas:put(3 + math.floor(t1_w / 2), t1_top - 1, '|', 'BaDashArt1', true)

        -- Mid skyscraper with glowing vertical [N][E][O] neon tower sign
        if left_space >= 28 then
          local t2_x = 3 + t1_w + 2
          local t2_top = math.max(10, street_y - 16)
          draw_tower(canvas, t2_x, t2_top, street_y, 9, 'BaDashArt2')
          -- Vertical [N][E][O] neon box mounted on the tower
          local nx = t2_x + 1
          local ny = t2_top + 2
          canvas:put(nx, ny,     '.-----.', 'BaDashArt2', true)
          canvas:put(nx, ny + 1, '| [N] |', 'BaDashArt3', true)
          canvas:put(nx, ny + 2, '| [E] |', 'BaDashArt2', true)
          canvas:put(nx, ny + 3, '| [O] |', 'BaDashArt3', true)
          canvas:put(nx, ny + 4, '|-----|', 'BaDashArt2', true)
          canvas:put(nx, ny + 5, '| 24H |', 'BaDashArt4', true)
          canvas:put(nx, ny + 6, "'-----'", 'BaDashArt2', true)

          -- Street-level glowing [ARCADE] doorway
          local ax = t2_x + 11
          if ax + 8 < lp_x then
            canvas:put(ax, street_y - 5, '.------.', 'BaDashArt3', true)
            canvas:put(ax, street_y - 4, '| ' .. s.neon.arc .. ' |', 'BaDashArt3', true)
            canvas:put(ax, street_y - 3, '| ADE  |', 'BaDashHeaderAccent', true)
            canvas:put(ax, street_y - 2, '|  ::  |', 'BaDashArt2', true)
            canvas:put(ax, street_y - 1, '| |  | |', 'BaDashArt1', true)
            canvas:put(ax, street_y,     '+------+', 'BaDashArt3', true)
          end
        end

        -- Warm street-level [RAMEN] stall with rising steam right beside the left tower
        if left_space >= 22 then
          local rx = math.max(3, math.floor(left_space * 0.12))
          canvas:put(rx + 3, street_y - 6, s.neon.steam, 'BaDashArtDim')
          canvas:put(rx, street_y - 5, '+---------+', 'BaDashArt4', true)
          canvas:put(rx, street_y - 4, '| [RAMEN] |', 'BaDashArt4', true)
          canvas:put(rx, street_y - 3, '| ------- |', 'BaDashArt1', true)
          canvas:put(rx, street_y - 2, '| | | | | |', 'BaDashArt4', true)
          canvas:put(rx, street_y - 1, '|   [_]   |', 'BaDashDesc', true)
          canvas:put(rx, street_y,     '+---------+', 'BaDashArt1', true)
        end
      end

      -- Right flank: viaduct pillar + Shinjuku skyline + * CYBER marquee + 24H vending machine + umbrella commuter
      if right_space >= 16 and H >= 22 then
        -- Inner viaduct support pillar near menu cutout
        local rp_x = right_start + 2
        for y = 4, street_y do
          canvas:put(rp_x, y, '||', 'BaDashArt1', true)
        end

        -- Far-right tall skyscraper with blinking rooftop beacon
        local rt_w = math.min(10, math.max(6, math.floor(right_space * 0.24)))
        local rt_x = W - rt_w - 2
        local rt_top = math.max(8, street_y - 21)
        draw_tower(canvas, rt_x, rt_top, street_y, rt_w, 'BaDashArt2')
        canvas:put(rt_x + math.floor(rt_w / 2), rt_top - 2, s.beacon, 'BaDashArt3', true)
        canvas:put(rt_x + math.floor(rt_w / 2), rt_top - 1, '|', 'BaDashArt1', true)

        -- Mid skyscraper & glowing * CYBER marquee
        if right_space >= 28 then
          local mt_x = rp_x + 5
          local mt_w = math.max(9, rt_x - mt_x - 3)
          local mt_top = math.max(10, street_y - 17)
          draw_tower(canvas, mt_x, mt_top, street_y - 6, math.min(13, mt_w), 'BaDashHeaderAccent')

          -- Glowing * CYBER neon sign above street level
          local cx = mt_x + 1
          local cy = street_y - 10
          canvas:put(cx, cy,     '+---------+', 'BaDashArt3', true)
          canvas:put(cx, cy + 1, '| ' .. s.neon.cyber .. ' |', 'BaDashArt3', true)
          canvas:put(cx, cy + 2, '+---------+', 'BaDashArt3', true)

          -- Street-level glowing mint-jade 24H Vending Machine
          local vx = rp_x + 5
          canvas:put(vx, street_y - 4, '+-------+', 'BaDashArt2', true)
          canvas:put(vx, street_y - 3, '| ' .. s.neon.vend .. '|', 'BaDashArt4', true)
          canvas:put(vx, street_y - 2, '| [o][o]|', 'BaDashArt2', true)
          canvas:put(vx, street_y - 1, '| [===] |', 'BaDashDesc', true)
          canvas:put(vx, street_y,     '+-------+', 'BaDashArt2', true)

          -- Commuter standing quietly under a rainy umbrella beside the vending machine
          local ux = vx + 12
          if ux + 7 < rt_x + 2 then
            canvas:put(ux + 1, street_y - 4, '.-^-.', 'BaDashDesc', true)
            canvas:put(ux,     street_y - 3, '/_____\\', 'BaDashDesc', true)
            canvas:put(ux + 3, street_y - 2, '|', 'BaDashArt1', true)
            canvas:put(ux + 2, street_y - 1, '/|\\', 'BaDashArt1', true)
            canvas:put(ux + 2, street_y,     '/ \\', 'BaDashArt1', true)
          end
        end
      end

      -- 3. FULL-WIDTH RAIN-SLICKED SHIBUYA AVENUE & SHIMMERING NEON PUDDLES (bottom rows)
      canvas:tile_row(ground_y, '=', 'BaDashFrameGrain', 0)
      local pshift = s.puddles or 0
      if ground_y + 1 <= H then
        -- Alternating neon stripe reflections across the wet avenue
        for x = 1, W do
          local pat = '  ===  ~~~ :::: ~~~  ===  ~~~  ::  ~  '
          local idx = ((x - 1 + pshift) % #pat) + 1
          local ch = pat:sub(idx, idx)
          if ch ~= ' ' then
            local band = math.floor(((x - 1) / 14)) % 4
            local hl = band == 0 and 'BaDashArt3'
              or band == 1 and 'BaDashArt2'
              or band == 2 and 'BaDashHeaderAccent'
              or 'BaDashArt4'
            canvas:put(x, ground_y + 1, ch, hl)
          end
        end
      end
      if ground_y + 2 <= H then
        for x = 1, W do
          local pat = '  ---   ~~  ::   ~~  ---   ~~  ::  ~~ '
          local idx = ((x - 1 + pshift + 2) % #pat) + 1
          local ch = pat:sub(idx, idx)
          if ch ~= ' ' then
            local band = math.floor(((x - 1) / 14)) % 4
            local hl = band == 0 and 'BaDashArt3'
              or band == 1 and 'BaDashArt2'
              or band == 2 and 'BaDashArtDim'
              or 'BaDashArt4'
            canvas:put(x, ground_y + 2, ch, hl)
          end
        end
      end
      if ground_y + 3 <= H then
        canvas:tile_row(ground_y + 3, '   .    ~   ..   ~    .    ~   ..   . ', 'BaDashArtDim', pshift + 1)
      end
    end,
  },
}
