-- Full-Canvas Theme: Nachi Falls // Seiganto-ji (Towering Waterfall, Vermilion Pagoda & Sakuras)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal Kumano ridge & waterfall-mist frame beam of exact display `width`
---@param width integer
---@param cap string
---@param pattern string
---@param label? string
---@return BA.dashboard.Segment[]
local function nachi_beam(width, cap, pattern, label)
  local inner = width - (#cap * 2)
  if inner < 2 then
    return { { cap .. cap, hl = 'BaDashFrame' } }
  end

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
      local hl = ch == '*' and 'BaDashArt3' or (ch == '~' and 'BaDashArtDim' or 'BaDashFrame')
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

  local out = { { cap, hl = 'BaDashFrameAccent' } }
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
  out[#out + 1] = { cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Draw a lush Kumano cedar pine anchored at base center (cx, base_y)
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param base_y integer
---@param tall? boolean
local function draw_cedar(canvas, cx, base_y, tall)
  if tall then
    canvas:put(cx,     base_y - 5, '^', 'BaDashArt2', true)
    canvas:put(cx - 1, base_y - 4, '/|\\', 'BaDashArt2', true)
    canvas:put(cx - 2, base_y - 3, '/|||\\', 'BaDashArt2', true)
    canvas:put(cx - 3, base_y - 2, '/|||||\\', 'BaDashArt2', true)
    canvas:put(cx - 2, base_y - 1, '/||||\\', 'BaDashArt2', true)
    canvas:put(cx,     base_y,     '|', 'BaDashFrame', true)
  else
    canvas:put(cx,     base_y - 3, '^', 'BaDashArt2', true)
    canvas:put(cx - 1, base_y - 2, '/|\\', 'BaDashArt2', true)
    canvas:put(cx - 2, base_y - 1, '/|||\\', 'BaDashArt2', true)
    canvas:put(cx,     base_y,     '|', 'BaDashFrame', true)
  end
end

---@type BA.dashboard.Theme
return {
  id = 'nachi_falls',
  label = 'NACHI // KUMANO KODO',

  -- Wakayama mountain dawn: deep cedar-slate valley, roaring waterfall aqua-white, vermilion pagoda & sakura pink
  palette = {
    Normal       = { fg = '#d8e3e6', bg = '#111b21', ctermfg = 253, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#4c7378',                 ctermfg = 66,                 cterm16_fg = 'Cyan' },
    FrameGrain   = { fg = '#2f494f',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#f0c05a', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#e8f6fa', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#f5a9bc',                 ctermfg = 218,                cterm16_fg = 'Magenta' },
    Icon         = { fg = '#f5a9bc',                 ctermfg = 218,                cterm16_fg = 'Magenta' },
    Key          = { fg = '#e05344', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    Desc         = { fg = '#f0f7fa',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#6cc5d4', bold = true,    ctermfg = 80,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#5c757d',                 ctermfg = 66,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#e0ecef',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7c969e',                 ctermfg = 109,                cterm16_fg = 'Grey' },
    Special      = { fg = '#f0c05a', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#5e767d',                 ctermfg = 66,                 cterm16_fg = 'Grey' },
    Art2         = { fg = '#6ca365',                 ctermfg = 71,                 cterm16_fg = 'Green' },
    Art3         = { fg = '#f5a9bc', bold = true,    ctermfg = 218,                cterm16_fg = 'Magenta' },
    Art4         = { fg = '#e05344', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#6cc5d4', bold = true,    ctermfg = 80,                 cterm16_fg = 'Cyan' },
  },

  -- Majestic Kumano pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashTitle' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashArt4' } },
  },

  subtitle = {
    { '~*~ ', hl = 'BaDashArt3' },
    { 'nachi falls // seiganto-ji', hl = 'BaDashTitle' },
    { ' ~*~', hl = 'BaDashArt3' },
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

  startup_icon = '* ',

  quotes = {
    '133 meters of quiet thunder through cedar mist',
    'vermilion eaves, white cascade, pink petals',
    'walk the kumano kodo with a clear mind',
    'water carves stone, patience shapes code',
    'morning mist rises over seiganto-ji',
  },

  -- Ambient togglable weather: drifting pink sakura petals & fine waterfall mist
  weather = {
    kind = 'leaves',
    interval_ms = 390,
    max_particles = 10,
    spawn_chance = 0.32,
    glyphs = { ',', "'", '*', '`', '.', '~' },
    hls = { 'BaDashArt3', 'BaDashDesc', 'BaDashArtDim', 'BaDashArt4' },
  },

  -- Outer Kumano ridge & waterfall-mist frame anchored near the window borders
  frame = {
    style = 'nachi',
    anchor = 'window',
    top_label = 'NACHI // KUMANO KODO',
    bottom_label = 'nachi no taki // 133m',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', ':', '*', '|' }
      return {
        rail_width = 3,
        top = nachi_beam(ctx.width, '/^\\', '==~~~*~~', ctx.top_label),
        bottom = nachi_beam(ctx.width, '\\_/', '==~~~*~~', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = ch == '*' and 'BaDashArt3' or (ch == ':' and 'BaDashArtDim' or 'BaDashFrame')
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = ch == '*' and 'BaDashArt3' or (ch == ':' and 'BaDashArtDim' or 'BaDashFrame')
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Seiganto-ji Vermilion Pagoda & Sakuras (Left) + Towering 133m Nachi Waterfall (Right) + River
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Towering Nachi waterfall vertical water strands continuously plunging (~800ms)
      falls = {
        interval_ms = 800,
        initial_delay_ms = 600,
        states = { 1, 2, 3, 4 },
      },
      -- Billowing waterfall mist & spray cloud churning softly at the distant plunge pool (~1.5s)
      spray = {
        interval_ms = 1500,
        initial_delay_ms = 900,
        states = {
          { hi = ' .~~. ', mid = '( ~~ ~ )', lo = ' ~~ ~~ ' },
          { hi = ' ~..~ ', mid = '( ~ ~~ )', lo = ' ~ ~~~ ' },
          { hi = ' .~.~ ', mid = '( ~~~  )', lo = ' ~~ ~  ' },
          { hi = ' ~  ~ ', mid = '(  ~~~ )', lo = '  ~ ~~ ' },
        },
      },
      -- Mountain river carrying floating pink sakura petals across the full bottom (~1.9s)
      river = {
        interval_ms = 1900,
        initial_delay_ms = 1200,
        states = { 0, 3, 6, 9, 12, 15 },
      },
      -- High Kumano mountain dawn mist drifting across upper ridges (~2.8s)
      clouds = {
        interval_ms = 2800,
        initial_delay_ms = 1700,
        states = { 0, 3, 6, 3 },
      },
      -- Seiganto-ji pagoda sanctuary glow & sakura breeze glint
      shrine = {
        interval_ms = { 4100, 900, 3300, 850 },
        initial_delay_ms = 2300,
        states = {
          { altar = '*', lantern = '(o)' },
          { altar = '+', lantern = '(*)' },
          { altar = '*', lantern = '(o)' },
          { altar = 'o', lantern = '(+)' },
        },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local river_y = H - 3
      local fphase = s.falls or 1
      local rshift = s.river or 0
      local cshift = s.clouds or 0

      -- 1. UPPER KUMANO DAWN SKY: Overhanging Sakuras, Mountain Mist & Rising Sun (rows 1..4)
      if H >= 16 then
        -- Drifting dawn mountain mist
        canvas:tile_row(1, '    ~~~     ..       ~~~~     ', 'BaDashFooter', cshift)
        canvas:tile_row(2, '  ~~    ...     ~~~      ..   ', 'BaDashFrameGrain', cshift + 4)

        -- Overhanging pink sakura bough framing the upper-left corner
        canvas:put(2, 1, '~~~**~*@*~~**~*~~**', 'BaDashArt3')
        canvas:put(2, 2, '  *~~*  **~~*  *   ', 'BaDashDesc')
        canvas:put(4, 3, ',   *     ,   *', 'BaDashArt3')

        -- Soft morning sun peeking over the Kumano hills
        if W >= 85 then
          local sx = math.floor(W * 0.29)
          canvas:put(sx + 1, 1, '.-.', 'BaDashFrameAccent', true)
          canvas:put(sx,     2, '(   )', 'BaDashFrameAccent', true)
          canvas:put(sx + 1, 3, "'-'", 'BaDashFrameAccent', true)
        end

        -- Distant Kumano mountain peaks across upper-right horizon
        if W >= 85 then
          local cr_x = math.max(50, W - 26)
          canvas:put(cr_x + 2, 1, '/\\      /\\      /\\', 'BaDashArt1')
          canvas:put(cr_x + 1, 2, '/  \\    /  \\    /  \\', 'BaDashArt1')
          canvas:put(cr_x,     3, '/    \\__/    \\__/    \\', 'BaDashArt2')
        end
      end

      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local bank_y = river_y - 1

      -- 1b. BROAD, TOWERING KUMANO MOUNTAIN RANGE SPANNING THE ENTIRE CANVAS WIDTH
      local wf_cx = right_start + math.max(13, math.floor(right_space * 0.56))
      wf_cx = math.min(wf_cx, W - 11)
      local ridge_ys = {}
      if H >= 20 then
        local base_ridge = math.max(8, bank_y - 23)
        for x = 1, W do
          -- Broad, tall undulating ridgeline with a natural saddle dipping at the waterfall gorge
          local wave = math.sin(x * 0.065) * 2.8 + math.cos(x * 0.035 + 1.1) * 2.0
          local dist_wf = math.abs(x - wf_cx)
          local saddle = dist_wf < 10 and (3.2 * (1 - dist_wf / 10)) or 0
          local ry = math.max(5, math.min(bank_y - 8, math.floor(base_ridge + wave + saddle + 0.5)))
          ridge_ys[x] = ry
        end

        -- Soft drifting mountain clouds hovering gently along the tall ridgeline
        for x = 2, W - 1 do
          local ry = ridge_ys[x]
          local pat = '   ~~~    ..     .-~~-.     '
          local ch = pat:sub(((x + cshift) % #pat) + 1, ((x + cshift) % #pat) + 1)
          if ch ~= ' ' and ry - 2 >= 4 then
            canvas:put(x, ry - 2, ch, 'BaDashFooter')
          end
        end

        -- Draw the continuous tall mountain crest + broad forested mountainside down to the valley
        for x = 1, W do
          local ry = ridge_ys[x]
          local prev_ry = ridge_ys[math.max(1, x - 1)]
          local next_ry = ridge_ys[math.min(W, x + 1)]
          local crest_ch = '_'
          if next_ry < ry then
            crest_ch = '/'
          elseif prev_ry < ry then
            crest_ch = '\\'
          elseif prev_ry > ry and next_ry > ry then
            crest_ch = '^'
          elseif (x % 3) == 0 then
            crest_ch = '~'
          end
          canvas:put(x, ry, crest_ch, 'BaDashArt1', true)

          -- Two subtle secondary contour lines below the crest for layered mountain depth
          local mid_y1 = ry + 5
          local mid_y2 = ry + 11
          if mid_y1 < bank_y then
            canvas:put(x, mid_y1, ((x % 5) == 0) and '~' or '-', 'BaDashFrameGrain')
          end
          if mid_y2 < bank_y then
            canvas:put(x, mid_y2, ((x % 6) == 0) and '~' or '-', 'BaDashFrameGrain')
          end

          -- Broad wooded cedar-forest texture across the whole mountainside
          for y = ry + 1, bank_y - 1 do
            if y ~= mid_y1 and y ~= mid_y2 then
              local h = (x * 13 + y * 19) % 11
              if h == 0 then
                canvas:put(x, y, '^', 'BaDashArt2')
              elseif h == 4 then
                canvas:put(x, y, ':', 'BaDashFrameGrain')
              elseif h == 8 and y > ry + 3 then
                canvas:put(x, y, '.', 'BaDashFrameGrain')
              end
            end
          end
        end
      end

      -- 2. LEFT FLANK: Grand Foreground 3-Story Vermilion Seiganto-ji Pagoda + Sakuras & Cedars
      if left_space >= 24 and H >= 22 then
        local px = math.max(5, math.floor((left_space - 23) * 0.44))
        local py = math.max(5, bank_y - 23)

        -- Flanking Kumano cedar pines behind the foreground pagoda
        draw_cedar(canvas, math.max(4, px - 2), bank_y, true)
        if px + 24 <= left_space - 2 then
          draw_cedar(canvas, px + 23, bank_y, true)
        end

        -- Grand foreground 3-story vermilion Seiganto-ji Pagoda (24 rows tall!)
        -- Tall golden sorin finial spire
        canvas:put(px + 11, py,      '+', 'BaDashFrameAccent', true)
        canvas:put(px + 11, py + 1,  '|', 'BaDashFrameAccent', true)
        canvas:put(px + 11, py + 2,  '|', 'BaDashFrameAccent', true)
        canvas:put(px + 10, py + 3,  '/^\\', 'BaDashFrameAccent', true)
        -- 3rd story (upper tier)
        canvas:put(px + 7,  py + 4,  '/=======\\', 'BaDashArt4', true)
        canvas:put(px + 6,  py + 5,  '/=========\\', 'BaDashArt4', true)
        canvas:put(px + 5,  py + 6,  '/===========\\', 'BaDashArt4', true)
        canvas:put(px + 7,  py + 7,  '|  :::  |', 'BaDashDesc', true)
        canvas:put(px + 7,  py + 8,  '|  _ _  |', 'BaDashDesc', true)
        canvas:put(px + 7,  py + 9,  '|-------|', 'BaDashArt4', true)
        -- 2nd story (middle tier)
        canvas:put(px + 4,  py + 10, '/=============\\', 'BaDashArt4', true)
        canvas:put(px + 3,  py + 11, '/===============\\', 'BaDashArt4', true)
        canvas:put(px + 2,  py + 12, '/=================\\', 'BaDashArt4', true)
        canvas:put(px + 4,  py + 13, '|  _   *   _  |', 'BaDashDesc', true)
        canvas:put(px + 11, py + 13, s.shrine.altar, 'BaDashFrameAccent', true)
        canvas:put(px + 4,  py + 14, '| |_| |_| |_| |', 'BaDashDesc', true)
        canvas:put(px + 4,  py + 15, '|-------------|', 'BaDashArt4', true)
        -- 1st story (grand ground sanctuary)
        canvas:put(px + 2,  py + 16, '/=================\\', 'BaDashArt4', true)
        canvas:put(px + 1,  py + 17, '/===================\\', 'BaDashArt4', true)
        canvas:put(px,      py + 18, '/=====================\\', 'BaDashArt4', true)
        canvas:put(px + 2,  py + 19, '|  _   _____   _  |', 'BaDashDesc', true)
        canvas:put(px + 2,  py + 20, '| |_| |     | |_| |', 'BaDashDesc', true)
        canvas:put(px + 11, py + 20, s.shrine.altar, 'BaDashFrameAccent', true)
        canvas:put(px + 2,  py + 21, '|_____|_____|_____|', 'BaDashArt4', true)
        -- Stone temple veranda & pilgrimage steps
        canvas:put(px + 1,  py + 22, '/===================\\', 'BaDashArt1', true)
        canvas:put(px,      py + 23, '=======================', 'BaDashArt1', true)

        -- Lush pink sakura clouds framing both shoulders of the grand pagoda
        canvas:put(math.max(2, px - 6), py + 13, '.--***-.', 'BaDashArt3', true)
        canvas:put(math.max(2, px - 7), py + 14, '(*  *  *)', 'BaDashDesc', true)
        canvas:put(math.max(2, px - 6), py + 15, "'--***-'", 'BaDashArt3', true)

        if px + 26 <= left_space then
          local sx = px + 19
          canvas:put(sx,     py + 11, '.-***-.', 'BaDashArt3', true)
          canvas:put(sx - 1, py + 12, '(* * *)', 'BaDashDesc', true)
          canvas:put(sx,     py + 13, "'-***-'", 'BaDashArt3', true)
        end

        -- Warm temple lantern post along the pilgrimage steps
        local lx = math.min(left_space - 4, px + 25)
        if lx > px + 22 then
          canvas:put(lx,     bank_y - 4, s.shrine.lantern, 'BaDashFrameAccent', true)
          canvas:put(lx + 1, bank_y - 3, '|', 'BaDashArt1', true)
          canvas:put(lx + 1, bank_y - 2, '|', 'BaDashArt1', true)
          canvas:put(lx + 1, bank_y - 1, '|', 'BaDashArt1', true)
          canvas:put(lx,     bank_y,     '_|_', 'BaDashArt1', true)
        end
      end

      -- 3. RIGHT FLANK: Slender Nachi Waterfall Plunging Down the Broad Kumano Mountainside + Foreground Sakuras & Torii
      if right_space >= 22 and H >= 22 then
        local wf_top = (ridge_ys[wf_cx] or math.max(12, bank_y - 16)) + 1
        local wf_bot = bank_y - 2

        -- Slender cascading white-aqua Nachi waterfall carved cleanly down the forested mountain face
        local fall_patterns = {
          { '|::|', '||:|', '|:.:', ':||:' },
          { ':||:', '|::|', '||:|', '|:.:' },
          { '|:.:', ':||:', '|::|', '||:|' },
          { '||:|', '|:.:', ':||:', '|::|' },
        }
        local rows_pat = fall_patterns[fphase]
        for y = wf_top, wf_bot do
          local dy = y - wf_top
          -- Subtle rocky cliff edge directly bordering the falling water
          canvas:put(wf_cx - 3, y, (y % 2 == 0) and '|' or ':', 'BaDashArt1', true)
          canvas:put(wf_cx + 2, y, (y % 2 == 0) and '|' or ':', 'BaDashArt1', true)
          local pat = rows_pat[(dy % #rows_pat) + 1]
          local hl = ((y + fphase) % 2 == 0) and 'BaDashDesc' or 'BaDashArtDim'
          canvas:put(wf_cx - 2, y, pat, hl, true)
        end

        -- Soft waterfall mist cloud rising from the ravine plunge pool
        canvas:put(wf_cx - 3, bank_y - 2, s.spray.hi, 'BaDashDesc', true)
        canvas:put(wf_cx - 4, bank_y - 1, s.spray.mid, 'BaDashArtDim', true)
        canvas:put(wf_cx - 4, bank_y,     s.spray.lo, 'BaDashDesc', true)

        -- Blooming pink sakura branch & vermilion Hiro-jinja Torii gate in the closer right foreground
        if wf_cx - right_start >= 11 then
          local bsx = right_start + 2
          canvas:put(bsx,     bank_y - 10, '.--***--.', 'BaDashArt3', true)
          canvas:put(bsx - 1, bank_y - 9,  '(*  ***  *)', 'BaDashDesc', true)
          canvas:put(bsx,     bank_y - 8,  "'--*---*-'", 'BaDashArt3', true)
          canvas:put(bsx + 2, bank_y - 7,  '\\|', 'BaDashArt1', true)
          canvas:put(bsx + 3, bank_y - 6,  '|', 'BaDashArt1', true)
          canvas:put(bsx,     bank_y - 4,  '========', 'BaDashArt4', true)
          canvas:put(bsx + 1, bank_y - 3,  '_|____|_', 'BaDashArt4', true)
          canvas:put(bsx + 2, bank_y - 2,  '|    |', 'BaDashArt4', true)
          canvas:put(bsx + 2, bank_y - 1,  '|    |', 'BaDashArt4', true)
          canvas:put(bsx + 1, bank_y,      '_|    |_', 'BaDashArt1', true)
        end
      end

      -- 4. FULL-WIDTH BOTTOM: Nachi Mountain River & Emerald Pool with Drifting Sakura Petals
      canvas:tile_row(river_y, '  ~~~  *  ~~~~  ,,  ~~~  ..   ', 'BaDashArtDim', rshift)
      for x = 1, W do
        local pat = '  ~~~  *  ~~~~  ,,  ~~~  ..   '
        local ch = pat:sub(((x - 1 + rshift) % #pat) + 1, ((x - 1 + rshift) % #pat) + 1)
        if ch == '*' or ch == ',' then
          canvas:put(x, river_y, ch, 'BaDashArt3')
        end
      end
      if river_y + 1 <= H then
        local pat = '   ~~~~   ::   *   ~~~   ,    '
        for x = 1, W do
          local ch = pat:sub(((x - 1 + rshift + 4) % #pat) + 1, ((x - 1 + rshift + 4) % #pat) + 1)
          if ch ~= ' ' then
            local hl = (ch == '*' or ch == ',') and 'BaDashArt3' or (ch == ':' and 'BaDashDesc' or 'BaDashArtDim')
            canvas:put(x, river_y + 1, ch, hl)
          end
        end
      end
      if river_y + 2 <= H then
        canvas:tile_row(river_y + 2, '  .,..,,,.  ~~~~  .,..,,,.    ', 'BaDashArt2', 0)
      end
      if river_y + 3 <= H then
        canvas:tile_row(river_y + 3, '    .    ~~~     .     ~~     ', 'BaDashFrameGrain', rshift + 2)
      end
    end,
  },
}
