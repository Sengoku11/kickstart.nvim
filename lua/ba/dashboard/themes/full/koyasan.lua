-- Full-Canvas Theme: Koyasan // Okunoin (Ancient Cedar Sanctuary, Stone Lanterns & Pagoda Mist)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal temple timber & moss frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function sanctuary_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===---.---'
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
      local hl = ch == '.' and 'BaDashArt2' or (ch == '-' and 'BaDashFrameGrain' or 'BaDashFrame')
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

--- Draw a towering ancient Sugi cedar tree trunk with mossy foliage boughs
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param top_y integer
---@param base_y integer
---@param wide? boolean
local function draw_giant_cedar(canvas, cx, top_y, base_y, wide)
  -- Upper cedar canopy tiers
  canvas:put(cx, top_y, '^', 'BaDashArt2', true)
  canvas:put(cx - 2, top_y + 1, '/|||\\', 'BaDashArt2', true)
  canvas:put(cx - 3, top_y + 2, '/|||||\\', 'BaDashArt2', true)
  canvas:put(cx - 4, top_y + 3, '/|||||||\\', 'BaDashArt2', true)
  if wide then
    canvas:put(cx - 5, top_y + 4, '/|||||||||\\', 'BaDashArt2', true)
    canvas:put(cx - 4, top_y + 5, '/|||/ \\|||\\', 'BaDashArt2', true)
  end

  -- Massive straight ancient cedar trunk descending to moss floor
  local trunk_top = top_y + (wide and 6 or 4)
  for y = trunk_top, base_y - 1 do
    if wide then
      local bark = (y % 3 == 0) and '|::|' or '| ||'
      canvas:put(cx - 2, y, bark, 'BaDashFrame', true)
    else
      local bark = (y % 3 == 0) and '|:' or '||'
      canvas:put(cx - 1, y, bark, 'BaDashFrame', true)
    end
    -- Occasional mossy bough tufts along the trunk
    if y % 6 == 0 and y < base_y - 3 then
      canvas:put(cx - (wide and 4 or 3), y, '~,', 'BaDashArt2')
      canvas:put(cx + (wide and 3 or 2), y, ',~', 'BaDashArt2')
    end
  end
  -- Flared mossy roots
  if wide then
    canvas:put(cx - 3, base_y, '/|::|\\', 'BaDashFrame', true)
  else
    canvas:put(cx - 2, base_y, '/||\\', 'BaDashFrame', true)
  end
end

--- Draw a glowing Okunoin stone lantern (ishidoro) anchored at base center (cx, base_y)
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param base_y integer
---@param flame string
local function draw_stone_lantern(canvas, cx, base_y, flame)
  canvas:put(cx - 1, base_y - 5, '/^\\', 'BaDashArt1', true)
  canvas:put(cx - 3, base_y - 4, '_/===\\_', 'BaDashArt1', true)
  canvas:put(cx - 2, base_y - 3, '| ', 'BaDashArt1', true)
  canvas:put(cx,     base_y - 3, flame, 'BaDashArt3', true)
  canvas:put(cx + 1, base_y - 3, ' |', 'BaDashArt1', true)
  canvas:put(cx - 2, base_y - 2, "'---'", 'BaDashArt1', true)
  canvas:put(cx - 1, base_y - 1, '| |', 'BaDashArt1', true)
  canvas:put(cx - 3, base_y,     '_/___\\_', 'BaDashArt1', true)
end

---@type BA.dashboard.Theme
return {
  id = 'koyasan',
  label = 'KOYASAN // OKUNOIN',

  -- Deep cedar-forest sanctuary palette (Everforest moss, aged cedar, granite, vermilion & candle gold)
  palette = {
    Normal       = { fg = '#c4ccb8', bg = '#141b17', ctermfg = 250, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#8a603e',                 ctermfg = 94,                 cterm16_fg = 'DarkYellow' },
    FrameGrain   = { fg = '#465949',                 ctermfg = 239,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#e0ae4a', bold = true,    ctermfg = 179,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#d96b38', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    HeaderAccent = { fg = '#e0ae4a',                 ctermfg = 179,                cterm16_fg = 'Yellow' },
    Icon         = { fg = '#88a85b',                 ctermfg = 107,                cterm16_fg = 'Green' },
    Key          = { fg = '#d96b38', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    Desc         = { fg = '#e8e2d0',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#6ea89b', bold = true,    ctermfg = 72,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#5c6e62',                 ctermfg = 242,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#d6d2c2',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7a8c7e',                 ctermfg = 108,                cterm16_fg = 'Grey' },
    Special      = { fg = '#e0ae4a', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#7d8f82',                 ctermfg = 102,                cterm16_fg = 'Grey' },
    Art2         = { fg = '#7c9e4e',                 ctermfg = 107,                cterm16_fg = 'Green' },
    Art3         = { fg = '#f0ba4d', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#cf5532', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#6ea89b',                 ctermfg = 72,                 cterm16_fg = 'Cyan' },
  },

  -- Carved woodblock-serif pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { '._    _. ._____   .___.  ._   _. .---. ._     _.', hl = 'BaDashHeader' } },
    { { '| \\  | | |  ___| / .-. \\ | | | |   |   | \\   / |', hl = 'BaDashHeader' } },
    { { '|  \\ | | |  _|   | | | | \\ \\ / /   |   |  \\_/  |', hl = 'BaDashHeaderAccent' } },
    { { '| | \\| | | |___  \\ \'-\' /  \\ V /    |   | |\\_/| |', hl = 'BaDashHeaderAccent' } },
    { { '\'_\'  \'_\' \'_____\'  \'---\'    \'-\'   \'---\' \'_\'   \'_\'', hl = 'BaDashArt2' } },
  },

  subtitle = {
    { ':: ', hl = 'BaDashArt3' },
    { 'koyasan // okunoin cedar sanctuary', hl = 'BaDashTitle' },
    { ' ::', hl = 'BaDashArt3' },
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
    weather  = ',',
  },

  startup_icon = '* ',

  quotes = {
    'ancient cedars remember quiet craft',
    'stone lanterns outlast the fog',
    'walk slow along the mossy path',
    'incense rises, noise fades',
    'still temple, focused mind',
  },

  -- Ambient togglable weather: gentle drifting cedar & maple leaves in the forest mist
  weather = {
    kind = 'leaves',
    interval_ms = 460,
    max_particles = 7,
    spawn_chance = 0.24,
    glyphs = { ',', '`', "'", ';', '~', 'v' },
    hls = { 'BaDashArt2', 'BaDashArt3', 'BaDashArt4', 'BaDashArtDim' },
  },

  -- Outer temple timber & moss frame anchored near the window borders
  frame = {
    style = 'sanctuary',
    anchor = 'window',
    top_label = 'KOYASAN // OKUNOIN',
    bottom_label = 'mt. koya // cedar path',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', ':', ',', '|' }
      return {
        rail_width = 3,
        top = sanctuary_beam(ctx.width, '/=[+]=', '=[+]=\\', ctx.top_label),
        bottom = sanctuary_beam(ctx.width, '\\=[+]=', '=[+]=/', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = ch == ',' and 'BaDashArt2' or (ch == '|' and 'BaDashFrame' or 'BaDashFrameGrain')
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = ch == ',' and 'BaDashArt2' or (ch == '|' and 'BaDashFrame' or 'BaDashFrameGrain')
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Ancient Sugi Cedar Forest, Stone Lanterns, Konpon Daito Pagoda & Moss Path
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Rolling mountain sanctuary mist across upper canopy & path (~2.8s)
      mist = {
        interval_ms = 2800,
        initial_delay_ms = 1500,
        states = { 0, 3, 6, 9, 6, 3 },
      },
      -- Left Okunoin stone lantern candle glow (warm steady with gentle flicker)
      lantern_l = {
        interval_ms = { 3900, 950, 3100, 900 },
        initial_delay_ms = 1900,
        states = { '*', '+', '*', 'o' },
      },
      -- Right stone lantern candle glow (independent phase)
      lantern_r = {
        interval_ms = { 4400, 1000, 2900, 850 },
        initial_delay_ms = 2800,
        states = { '*', 'o', '*', '+' },
      },
      -- Thin temple incense smoke curling lazily beside the pagoda steps (~1.75s)
      incense = {
        interval_ms = 1750,
        initial_delay_ms = 1100,
        states = {
          { s1 = ' . ', s2 = '(  ', s3 = ' ) ' },
          { s1 = '  .', s2 = ' ) ', s3 = '(  ' },
          { s1 = ' ~ ', s2 = '(  ', s3 = ' ) ' },
          { s1 = '.  ', s2 = ' ) ', s3 = ' ( ' },
        },
      },
      -- Quiet forest twilight glints among the mossy cedar roots
      glints = {
        interval_ms = { 4800, 900, 3700, 850 },
        initial_delay_ms = 3400,
        states = {
          { a = '.', b = '*', c = ' ' },
          { a = '*', b = '.', c = '.' },
          { a = ' ', b = '+', c = '*' },
          { a = '.', b = ' ', c = '+' },
        },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local ground_y = H - 3
      local mist_shift = s.mist or 0

      -- 1. Upper cedar mist & tranquil twilight sky (top rows above menu)
      local sky_rows = math.min(4, math.max(2, (mask and mask.top or 5) - 1))
      if sky_rows >= 2 then
        canvas:tile_row(1, '    .       ~  ~~~     .          ', 'BaDashFooter', mist_shift)
        canvas:tile_row(2, '  ~~~~   ...       ~~~~~~   ..    ', 'BaDashArtDim', mist_shift + 4)
        if sky_rows >= 3 then
          canvas:tile_row(3, '      ~~~    .  ..     ~~~    .   ', 'BaDashFrameGrain', mist_shift + 2)
        end
      end

      -- Subtle twilight moon above left cedar canopy
      if W >= 80 and H >= 18 then
        local mx = math.max(12, math.floor(W * 0.16))
        canvas:stamp(mx, 2, { ' .-. ', '(   )', " '-' " }, 'BaDashArt3')
      end

      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local floor_y = ground_y - 1

      -- 2. LEFT FLANK: Ancient Giant Sugi Cedars + Glowing Okunoin Stone Lantern + Moss Cairns
      if left_space >= 16 and H >= 20 then
        -- Towering ancient cedar right near the left edge
        local cedar1_top = math.max(3, floor_y - 28)
        draw_giant_cedar(canvas, 6, cedar1_top, floor_y, true)

        -- Second giant cedar deeper in the grove
        if left_space >= 28 then
          local c2_x = math.floor(left_space * 0.48)
          local cedar2_top = math.max(5, floor_y - 24)
          draw_giant_cedar(canvas, c2_x, cedar2_top, floor_y, false)
        end

        -- Third slender cedar closer to the path
        if left_space >= 36 then
          local c3_x = left_space - 12
          local cedar3_top = math.max(7, floor_y - 20)
          draw_giant_cedar(canvas, c3_x, cedar3_top, floor_y, false)
        end

        -- Drifting mid-forest mist ribbons threading between the cedar trunks
        local mist_y = math.max(10, math.floor(floor_y * 0.56))
        for x = 2, left_space - 2 do
          local pat = '  ~~~~   ..   ~~~    '
          local ch = pat:sub(((x + mist_shift) % #pat) + 1, ((x + mist_shift) % #pat) + 1)
          if ch ~= ' ' then
            canvas:put(x, mist_y, ch, 'BaDashArtDim')
          end
        end

        -- Glowing Okunoin stone lantern (ishidoro) bordering the mossy path
        local lan_x = math.max(11, left_space - 6)
        draw_stone_lantern(canvas, lan_x, floor_y, s.lantern_l)

        -- Small weathered moss stone cairn beside the left cedar
        if left_space >= 24 then
          local jx = math.max(12, math.floor(left_space * 0.34))
          canvas:put(jx,     floor_y - 2, '.-.', 'BaDashArt1', true)
          canvas:put(jx - 1, floor_y - 1, '(===)', 'BaDashArt1', true)
          canvas:put(jx - 1, floor_y,     ',,,,.', 'BaDashArt2', true)
        end

        -- Subtle forest spirit glints
        canvas:put(math.max(4, math.floor(left_space * 0.28)), floor_y - 9, s.glints.a, 'BaDashArt3')
        canvas:put(math.max(8, left_space - 9), floor_y - 13, s.glints.b, 'BaDashArt3')
      end

      -- 3. RIGHT FLANK: Vermilion Konpon Daito Pagoda Spire + Incense Burner + Stone Lantern + Cedars
      if right_space >= 18 and H >= 20 then
        -- Ancient giant cedar framing the far right edge
        local far_cx = W - 5
        draw_giant_cedar(canvas, far_cx, math.max(3, floor_y - 28), floor_y, true)

        -- Background cedar behind the pagoda
        if right_space >= 32 then
          draw_giant_cedar(canvas, right_start + math.floor(right_space * 0.30), math.max(6, floor_y - 22), floor_y, false)
        end

        -- Mid-forest mist veil behind the pagoda
        local mist_y = math.max(10, math.floor(floor_y * 0.54))
        for x = right_start + 1, W - 2 do
          local pat = '   ~~~  ...  ~~~~    '
          local ch = pat:sub(((x + mist_shift + 5) % #pat) + 1, ((x + mist_shift + 5) % #pat) + 1)
          if ch ~= ' ' then
            canvas:put(x, mist_y, ch, 'BaDashArtDim')
          end
        end

        -- Iconic Koyasan vermilion multi-tiered pagoda (Konpon Daito)
        if right_space >= 28 then
          local px = right_start + math.max(13, math.floor((right_space - 19) * 0.52))
          -- Keep clear of the far-right giant cedar
          px = math.min(px, far_cx - 23)
          local py = floor_y - 16
          -- Golden finial spire (sorin)
          canvas:put(px + 9, py,     '+', 'BaDashArt3', true)
          canvas:put(px + 9, py + 1, '|', 'BaDashArt3', true)
          canvas:put(px + 8, py + 2, '/^\\', 'BaDashArt3', true)
          -- Upper vermilion eaves
          canvas:put(px + 6, py + 3, '/=====\\', 'BaDashArt4', true)
          canvas:put(px + 5, py + 4, '/=======\\', 'BaDashArt4', true)
          canvas:put(px + 7, py + 5, '|:::|', 'BaDashDesc', true)
          -- Middle vermilion eaves
          canvas:put(px + 4, py + 6, '/=========\\', 'BaDashArt4', true)
          canvas:put(px + 3, py + 7, '/===========\\', 'BaDashArt4', true)
          canvas:put(px + 6, py + 8, '|  _  |', 'BaDashFrame', true)
          canvas:put(px + 6, py + 9, '| |*| |', 'BaDashArt3', true)
          -- Lower grand sanctuary eaves
          canvas:put(px + 2, py + 10, '/=============\\', 'BaDashArt4', true)
          canvas:put(px + 1, py + 11, '/===============\\', 'BaDashArt4', true)
          -- Sanctuary hall walls & centered warm altar doorway
          canvas:put(px + 3, py + 12, '|  _   ___  |', 'BaDashFrame', true)
          canvas:put(px + 3, py + 13, '| |_| |   | |', 'BaDashFrame', true)
          canvas:put(px + 11, py + 13, s.lantern_r, 'BaDashArt3', true)
          canvas:put(px + 3, py + 14, '|_____|___|_|', 'BaDashFrame', true)
          -- Stone temple plinth
          canvas:put(px + 1, py + 15, '/===============\\', 'BaDashArt1', true)
          canvas:put(px,     py + 16, '===================', 'BaDashArt1', true)

          -- Bronze temple incense burner (jokoro) with rising wisps to the left of pagoda steps
          if px - (right_start + 8) >= 4 then
            local ix = px - 4
            canvas:put(ix, floor_y - 5, s.incense.s1, 'BaDashArtDim')
            canvas:put(ix, floor_y - 4, s.incense.s2, 'BaDashArtDim')
            canvas:put(ix, floor_y - 3, s.incense.s3, 'BaDashArtDim')
            canvas:put(ix, floor_y - 2, '\\_/', 'BaDashFrameAccent', true)
            canvas:put(ix, floor_y - 1, ' | ', 'BaDashArt1', true)
            canvas:put(ix, floor_y,     '===', 'BaDashArt1', true)
          end
        end

        -- Matching glowing Okunoin stone lantern near the inner edge of the right flank
        draw_stone_lantern(canvas, right_start + 4, floor_y, s.lantern_r)

        -- Subtle forest spirit glint
        canvas:put(right_start + math.floor(right_space * 0.65), floor_y - 19, s.glints.c, 'BaDashArt3')
      end

      -- 4. FULL-WIDTH BOTTOM: Mossy Okunoin Flagstone Path & Ground Mist
      canvas:tile_row(ground_y, '.,..,,,.[====]..,,,..,[===].,.', 'BaDashArt2', 0)
      -- Highlight stone flagstones in granite over the moss line
      for x = 1, W do
        local pat = '.,..,,,.[====]..,,,..,[===].,.'
        local ch = pat:sub(((x - 1) % #pat) + 1, ((x - 1) % #pat) + 1)
        if ch == '[' or ch == '=' or ch == ']' then
          canvas:put(x, ground_y, ch, 'BaDashArt1', true)
        end
      end
      if ground_y + 1 <= H then
        canvas:tile_row(ground_y + 1, '  [======]   ....   [======]  ', 'BaDashArt1', 0)
      end
      if ground_y + 2 <= H then
        canvas:tile_row(ground_y + 2, '   ~~~   .,.,   ~~~~    .,.   ', 'BaDashArtDim', mist_shift)
      end
      if ground_y + 3 <= H then
        canvas:tile_row(ground_y + 3, ' .   ..    ~~~    ..   .   ~~ ', 'BaDashFrameGrain', mist_shift + 2)
      end
    end,
  },
}
