-- Full-Canvas Theme: Spirited Away // Aburaya (Bathhouse, Red Bridge, No-Face & Sea Railway)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal Aburaya lacquer & lantern frame beam of exact display `width`
---@param width integer
---@param label? string
---@return BA.dashboard.Segment[]
local function aburaya_beam(width, label)
  local left_cap = '+{o}=='
  local right_cap = '=={o}+'
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===---*---'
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
      local hl = ch == '*' and 'BaDashArt3' or (ch == '-' and 'BaDashFrameGrain' or 'BaDashFrame')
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
    { '+', hl = 'BaDashFrameAccent' },
    { '{o}', hl = 'BaDashArt4' },
    { '==', hl = 'BaDashFrame' },
  }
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
  out[#out + 1] = { '==', hl = 'BaDashFrame' }
  out[#out + 1] = { '{o}', hl = 'BaDashArt4' }
  out[#out + 1] = { '+', hl = 'BaDashFrameAccent' }
  return out
end

---@type BA.dashboard.Theme
return {
  id = 'spirited_away',
  label = 'SPIRITED AWAY // ABURAYA',

  -- Twilight plum-indigo sky, Aburaya vermilion lacquer, glowing bathhouse gold & flooded sea teal
  palette = {
    Normal       = { fg = '#d8d2de', bg = '#151221', ctermfg = 252, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#b84235',                 ctermfg = 131,                cterm16_fg = 'Red' },
    FrameGrain   = { fg = '#543b52',                 ctermfg = 239,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#f5c25b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#f5c25b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    HeaderAccent = { fg = '#e05a47',                 ctermfg = 167,                cterm16_fg = 'Red' },
    Icon         = { fg = '#f5c25b',                 ctermfg = 221,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#e05a47', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    Desc         = { fg = '#f3ebd8',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#6bc2cf', bold = true,    ctermfg = 80,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#6e6485',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#e6dfec',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#9186a8',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#f5c25b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#9b82b8',                 ctermfg = 140,                cterm16_fg = 'Magenta' },
    Art2         = { fg = '#6bc2cf',                 ctermfg = 80,                 cterm16_fg = 'Cyan' },
    Art3         = { fg = '#f5c25b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#e05a47', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#52a6b8',                 ctermfg = 73,                 cterm16_fg = 'Cyan' },
  },

  -- Ornate bathhouse signboard pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashArt1' } },
  },

  subtitle = {
    { '{o} ', hl = 'BaDashArt4' },
    { 'aburaya bathhouse // sixth station', hl = 'BaDashTitle' },
    { ' {o}', hl = 'BaDashArt4' },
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
    weather  = 'v',
  },

  startup_icon = '* ',

  quotes = {
    'never forget your name in the code',
    'the sixth station awaits across the sea',
    'warm lanterns along the red bridge',
    'boiler room humming below quiet thoughts',
    'paper birds drifting over twilight water',
  },

  -- Ambient togglable weather: drifting white paper birds (shikigami) & warm lantern sparks
  weather = {
    kind = 'wind',
    interval_ms = 330,
    max_particles = 7,
    spawn_chance = 0.30,
    glyphs = { 'v', '~', '*', '.', '-~' },
    hls = { 'BaDashDesc', 'BaDashArt3', 'BaDashArt1', 'BaDashArt2' },
  },

  -- Outer Aburaya vermilion & gold lacquer frame anchored near the window borders
  frame = {
    style = 'aburaya',
    anchor = 'window',
    top_label = 'SPIRITED AWAY // ABURAYA',
    bottom_label = 'sixth station // sea railway',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = aburaya_beam(ctx.width, ctx.top_label),
        bottom = aburaya_beam(ctx.width, ctx.bottom_label),
        left = function(rel)
          local is_lan = (rel % 6) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_lan and 'o' or ':', hl = is_lan and 'BaDashArt3' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_lan = (rel % 6) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_lan and 'o' or ':', hl = is_lan and 'BaDashArt3' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Dragon Sky, Towering Aburaya Bathhouse, No-Face & Hopping Lamp, Flooded Sea Railway
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Iconic glowing Sea Railway train gliding silently across the flooded twilight ocean at the bottom
      sea_train = {
        interval_ms = { 1050, 1050, 1050, 1050, 1050, 1050, 1050, 1050, 1050, 5400 },
        initial_delay_ms = 1300,
        states = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 0 },
      },
      -- Kamaji's bathhouse boiler chimney puffing warm steam curls (~1.65s)
      steam = {
        interval_ms = 1650,
        initial_delay_ms = 1000,
        states = {
          { s1 = '  . ', s2 = ' (  ', s3 = '  ) ' },
          { s1 = ' .  ', s2 = '  ) ', s3 = ' (  ' },
          { s1 = '  ~ ', s2 = ' (  ', s3 = '  ) ' },
          { s1 = '   .', s2 = '  ) ', s3 = ' (  ' },
        },
      },
      -- Graceful white river-spirit dragon gliding high across the twilight sky
      dragon = {
        interval_ms = { 1350, 1350, 1350, 1350, 1350, 1350, 5600 },
        initial_delay_ms = 2200,
        states = { 1, 2, 3, 4, 5, 6, 0 },
      },
      -- Glowing bathhouse windows, No-Face's gold glint, hopping station lamp & soot sprites
      spirit = {
        interval_ms = { 4000, 850, 3200, 850 },
        initial_delay_ms = 2500,
        states = {
          { gold = '*', lamp = '*', win = '[##]', soot_dy = 0 },
          { gold = '+', lamp = '+', win = '[#*]', soot_dy = -1 },
          { gold = '*', lamp = '*', win = '[##]', soot_dy = 0 },
          { gold = 'o', lamp = 'o', win = '[*#]', soot_dy = 0 },
        },
      },
      -- Flooded twilight ocean mirror ripples & shimmering golden lantern reflections (~2.2s)
      water = {
        interval_ms = 2200,
        initial_delay_ms = 1600,
        states = { 0, 3, 6, 3 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local sea_y = H - 3
      local wshift = s.water or 0

      -- 1. TWILIGHT SKY: Hanging Corner Lanterns, Quiet Stars & Gliding White Dragon (rows 1..4)
      if H >= 16 then
        -- Scattered dusk stars across the upper sky
        for x = 6, W - 5, 13 do
          local sy = 1 + ((x * 5) % 3)
          local ch = (x % 2 == 0) and '.' or '*'
          canvas:put(x, sy, ch, ch == '*' and 'BaDashArt3' or 'BaDashFooter')
        end

        -- Draped twilight paper lanterns near upper left & right corners
        canvas:put(5, 1, '|', 'BaDashFrameGrain')
        canvas:put(4, 2, '(o)', 'BaDashArt4')
        canvas:put(W - 5, 1, '|', 'BaDashFrameGrain')
        canvas:put(W - 6, 2, '(o)', 'BaDashArt4')

        -- Graceful white dragon (Haku) gliding across the twilight sky (row 2-3)
        local dstep = s.dragon or 0
        if dstep > 0 and W >= 60 then
          local dx = math.floor((dstep / 7) * (W - 22)) + 6
          canvas:put(dx,     2, '~==~==~==>', 'BaDashDesc', true)
          canvas:put(dx + 2, 3, '~~  ~~', 'BaDashArt2')
        end
      end

      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local pier_y = sea_y - 1

      -- 2. LEFT FLANK: Towering Multi-Tiered Aburaya Bathhouse, Boiler Chimney & Red Bridge
      if left_space >= 18 and H >= 22 then
        local bx = 3
        local by = math.max(7, pier_y - 18)

        -- Kamaji's tall brick boiler chimney & curling steam behind the bathhouse
        local ch_x = bx + 17
        if ch_x + 3 < left_space then
          canvas:put(ch_x,     by - 3, s.steam.s1, 'BaDashFooter')
          canvas:put(ch_x,     by - 2, s.steam.s2, 'BaDashArt1')
          canvas:put(ch_x,     by - 1, s.steam.s3, 'BaDashArt1')
          for y = by, pier_y - 4 do
            canvas:put(ch_x + 1, y, '||', 'BaDashFrameGrain', true)
          end
        end

        -- Aburaya Bathhouse pinnacle & glowing upper tower
        canvas:put(bx + 8, by,      '*', 'BaDashArt3', true)
        canvas:put(bx + 7, by + 1,  '/^\\', 'BaDashArt3', true)
        canvas:put(bx + 5, by + 2,  '/=====\\', 'BaDashArt4', true)
        canvas:put(bx + 4, by + 3,  '/=======\\', 'BaDashArt4', true)
        canvas:put(bx + 6, by + 4,  '|', 'BaDashFrame', true)
        canvas:put(bx + 7, by + 4,  '***', 'BaDashArt3', true)
        canvas:put(bx + 10, by + 4, '|', 'BaDashFrame', true)
        -- Middle grand roof & lit bathhouse balcony
        canvas:put(bx + 3, by + 5,  '/=========\\', 'BaDashArt4', true)
        canvas:put(bx + 2, by + 6,  '/===========\\', 'BaDashArt4', true)
        canvas:put(bx + 3, by + 7,  '| ', 'BaDashFrame', true)
        canvas:put(bx + 5, by + 7,  s.spirit.win, 'BaDashArt3', true)
        canvas:put(bx + 9, by + 7,  ' ', 'BaDashFrame', true)
        canvas:put(bx + 10, by + 7, '[::]', 'BaDashArt3', true)
        canvas:put(bx + 14, by + 7, '|', 'BaDashFrame', true)
        canvas:put(bx + 3, by + 8,  '|-----------|', 'BaDashFrame', true)
        -- Lower sweeping crimson eaves & warm lantern-lit hall
        canvas:put(bx + 1, by + 9,  '/=============\\', 'BaDashArt4', true)
        canvas:put(bx,     by + 10, '/===============\\', 'BaDashArt4', true)
        canvas:put(bx + 1, by + 11, '| ', 'BaDashFrame', true)
        canvas:put(bx + 3, by + 11, '[##] ', 'BaDashArt3', true)
        canvas:put(bx + 8, by + 11, 'o', 'BaDashArt4', true)
        canvas:put(bx + 9, by + 11, ' [##]', 'BaDashArt3', true)
        canvas:put(bx + 14, by + 11, ' |', 'BaDashFrame', true)
        canvas:put(bx + 1, by + 12, '|  _   ___   _  |', 'BaDashFrame', true)
        canvas:put(bx + 1, by + 13, '| |_| |   | |_| |', 'BaDashFrame', true)
        canvas:put(bx + 9, by + 13, '*', 'BaDashArt3', true)
        canvas:put(bx + 1, by + 14, '|_____|___|_____|', 'BaDashFrame', true)
        -- Stone bathhouse foundation pilings above the flooded water
        for y = by + 15, pier_y do
          canvas:put(bx + 1, y, '||   ||   ||   ||', 'BaDashFrameGrain', true)
        end

        -- Iconic Aburaya Red Arched Bridge extending right from the bathhouse toward the menu
        local br_x = bx + 18
        local br_w = left_space - br_x - 1
        if br_w >= 8 then
          local top_rail = string.rep('-', br_w)
          local deck = string.rep('=', br_w)
          canvas:put(br_x, pier_y - 4, top_rail, 'BaDashArt4', true)
          canvas:put(br_x, pier_y - 3, string.rep('| ', math.floor(br_w / 2)), 'BaDashArt4', true)
          canvas:put(br_x, pier_y - 2, deck, 'BaDashFrame', true)
          -- Glowing bridge-post lanterns
          canvas:put(br_x + 1, pier_y - 5, '(o)', 'BaDashArt3', true)
          if br_w >= 12 then
            canvas:put(br_x + br_w - 4, pier_y - 5, '(o)', 'BaDashArt3', true)
          end
          -- Bridge pilings into water
          canvas:put(br_x + 2, pier_y - 1, '||', 'BaDashFrameGrain', true)
          canvas:put(br_x + 2, pier_y,     '||', 'BaDashFrameGrain', true)
          if br_w >= 10 then
            canvas:put(br_x + br_w - 3, pier_y - 1, '||', 'BaDashFrameGrain', true)
            canvas:put(br_x + br_w - 3, pier_y,     '||', 'BaDashFrameGrain', true)
          end
        end
      end

      -- 3. RIGHT FLANK: No-Face (Kaonashi) on the Pier, Hopping Station Lamp, Soot Sprites & Floating Torii
      if right_space >= 18 and H >= 20 then
        -- Wooden Sixth Station pier platform jutting over the twilight sea
        local p_left = right_start + 3
        local p_right = W - 3
        local p_w = p_right - p_left + 1
        canvas:put(p_left, pier_y - 1, string.rep('=', p_w), 'BaDashFrame', true)
        for px = p_left + 2, p_right - 2, 8 do
          canvas:put(px, pier_y, '||', 'BaDashFrameGrain', true)
        end

        -- No-Face (Kaonashi) standing quietly on the pier, offering a tiny glinting gold nugget
        local nf_x = right_start + math.max(5, math.floor(right_space * 0.22))
        local nf_y = pier_y - 9
        canvas:put(nf_x + 1, nf_y,     '.---.', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 1, '/ ', 'BaDashFooter', true)
        canvas:put(nf_x + 2, nf_y + 1, 'o_o', 'BaDashDesc', true)
        canvas:put(nf_x + 5, nf_y + 1, ' \\', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 2, '| ', 'BaDashFooter', true)
        canvas:put(nf_x + 2, nf_y + 2, ' - ', 'BaDashDesc', true)
        canvas:put(nf_x + 5, nf_y + 2, ' |', 'BaDashFooter', true)
        canvas:put(nf_x - 2, nf_y + 3, s.spirit.gold, 'BaDashArt3', true)
        canvas:put(nf_x - 1, nf_y + 3, '-', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 3, '|     |', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 4, '|  :  |', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 5, '|  :  |', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 6, '|     |', 'BaDashFooter', true)
        canvas:put(nf_x,     nf_y + 7, '/_____\\', 'BaDashFooter', true)

        -- Iconic hopping Sixth Station lamp post beside No-Face
        local lp_x = nf_x + 10
        if lp_x + 4 < W - 4 then
          canvas:put(lp_x,     pier_y - 7, '.-.', 'BaDashArt3', true)
          canvas:put(lp_x,     pier_y - 6, '|', 'BaDashFrame', true)
          canvas:put(lp_x + 1, pier_y - 6, s.spirit.lamp, 'BaDashArt3', true)
          canvas:put(lp_x + 2, pier_y - 6, '|', 'BaDashFrame', true)
          canvas:put(lp_x,     pier_y - 5, "'-'", 'BaDashFrame', true)
          canvas:put(lp_x + 1, pier_y - 4, '|', 'BaDashFrame', true)
          canvas:put(lp_x + 1, pier_y - 3, '|', 'BaDashFrame', true)
          canvas:put(lp_x + 1, pier_y - 2, '|', 'BaDashFrame', true)
        end

        -- Tiny bouncing Soot Sprite (Susuwatari) with star candy on the pier
        if nf_x + 7 < W - 5 then
          canvas:put(nf_x + 8, pier_y - 2 + s.spirit.soot_dy, '*', 'BaDashArt3', true)
        end

        -- Distant red water-Torii rising from the twilight sea on the far right
        if right_space >= 30 then
          local tx = W - 12
          local ty = pier_y - 11
          canvas:put(tx,     ty,     '==========', 'BaDashArt4', true)
          canvas:put(tx + 1, ty + 1, '_|______|_', 'BaDashArt4', true)
          canvas:put(tx + 2, ty + 2, '|      |', 'BaDashArt4', true)
          canvas:put(tx + 2, ty + 3, '|      |', 'BaDashArt4', true)
          canvas:put(tx + 2, ty + 4, '|      |', 'BaDashArt4', true)
          canvas:put(tx + 1, ty + 5, '~|~~~~~~|~', 'BaDashArtDim', true)
        end
      end

      -- 4. FULL-WIDTH BOTTOM: Flooded Sea Railway & Glowing Sea Train Mirroring in Twilight Water
      -- Row sea_y: twilight shoreline ripples beneath the bathhouse & pier
      canvas:tile_row(sea_y, '  ~~~   ....   ~~~   ....   ', 'BaDashArtDim', wshift)
      -- Row sea_y + 1: submerged railway track + silently gliding glowing amber Sea Train!
      if sea_y + 1 <= H then
        canvas:tile_row(sea_y + 1, '~~~~=~~~~=~~~~=~~~~=', 'BaDashArt2', wshift + 2)
      end
      if sea_y + 2 <= H then
        canvas:tile_row(sea_y + 2, '    ~~    ::    ~~~    ..    ', 'BaDashArtDim', wshift + 3)
      end
      if sea_y + 3 <= H then
        canvas:tile_row(sea_y + 3, '  .   ~~~    .    ~~    .   ', 'BaDashFrameGrain', wshift + 1)
      end

      local tstep = s.sea_train or 0
      if tstep > 0 and sea_y + 1 <= H then
        local train = '[===][===][===][o]'
        local total_travel = W + #train
        local tx = math.floor(((tstep - 1) / 9) * total_travel) - #train + 1
        canvas:put(tx, sea_y + 1, train, 'BaDashArt4', true)
        -- Glowing amber train windows
        for wx = tx + 1, tx + #train - 5, 5 do
          canvas:put(wx, sea_y + 1, '===', 'BaDashArt3', true)
        end
        canvas:put(tx + #train - 3, sea_y + 1, '[o]', 'BaDashDesc', true)
        -- Shimmering golden train reflection directly beneath it on the water!
        if sea_y + 2 <= H then
          canvas:put(tx + 1, sea_y + 2, '~~~  ~~~  ~~~  ~', 'BaDashArt3', true)
        end
      end
    end,
  },
}
