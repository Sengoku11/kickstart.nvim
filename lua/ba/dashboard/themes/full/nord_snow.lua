-- Full-Canvas Theme: Nordic Winter Night (Aurora, Snowy Peaks, Cozy Cabin & Fjord)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal snow-draped Nordic frame beam of exact display `width`
---@param width integer
---@param cap string
---@param pattern string
---@param label? string
---@return BA.dashboard.Segment[]
local function frost_beam(width, left_cap, right_cap, pattern, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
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
      local hl = (ch == '*' or ch == '~') and 'BaDashDesc' or 'BaDashFrame'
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

--- Draw a snow-capped alpine mountain triangle with its peak at (peak_x, peak_y)
---@param canvas BA.dashboard.Canvas
---@param peak_x integer
---@param peak_y integer
---@param height integer
---@param cap_rows integer
local function draw_peak(canvas, peak_x, peak_y, height, cap_rows)
  for dy = 0, height - 1 do
    local y = peak_y + dy
    local left_x = peak_x - dy
    local right_x = peak_x + dy + 1
    local is_cap = dy < cap_rows
    local edge_hl = is_cap and 'BaDashDesc' or 'BaDashArt1'
    local fill_hl = is_cap and 'BaDashArtDim' or 'BaDashFrameGrain'

    canvas:put(left_x, y, '/', edge_hl)
    canvas:put(right_x, y, '\\', edge_hl)

    -- Interior snow/ridge texture
    if dy >= 1 then
      local inner_w = (right_x - left_x) - 1
      if is_cap then
        local snow = string.rep('^', inner_w)
        canvas:put(left_x + 1, y, snow, 'BaDashDesc')
      elseif dy == cap_rows then
        local ridge = string.rep('~', inner_w)
        canvas:put(left_x + 1, y, ridge, 'BaDashArtDim')
      else
        -- Subtle diagonal ridge facets inside dark mountain face
        for ix = left_x + 2, right_x - 2, 4 do
          canvas:put(ix, y, (ix + dy) % 2 == 0 and '.' or ':', fill_hl)
        end
      end
    end
  end
end

--- Draw a snow-dusted Nordic pine tree anchored at base center (cx, base_y)
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param base_y integer
---@param size 'sm'|'md'|'lg'
local function draw_pine(canvas, cx, base_y, size)
  if size == 'lg' then
    canvas:put(cx, base_y - 4, '^', 'BaDashDesc')
    canvas:put(cx - 1, base_y - 3, '/|\\', 'BaDashArt2')
    canvas:put(cx - 2, base_y - 2, '/|||\\', 'BaDashArt2')
    canvas:put(cx - 3, base_y - 1, '/|||||\\', 'BaDashArt2')
    canvas:put(cx - 1, base_y, '_|_', 'BaDashFrame')
  elseif size == 'md' then
    canvas:put(cx, base_y - 3, '^', 'BaDashDesc')
    canvas:put(cx - 1, base_y - 2, '/|\\', 'BaDashArt2')
    canvas:put(cx - 2, base_y - 1, '/|||\\', 'BaDashArt2')
    canvas:put(cx, base_y, '|', 'BaDashFrame')
  else
    canvas:put(cx, base_y - 2, '^', 'BaDashDesc')
    canvas:put(cx - 1, base_y - 1, '/|\\', 'BaDashArt2')
    canvas:put(cx, base_y, '|', 'BaDashFrame')
  end
end

---@type BA.dashboard.Theme
return {
  id = 'nord_snow',
  label = 'NORD // AURORA',

  -- Nord arctic night palette with glowing emerald/cyan aurora & warm cabin hearth amber
  palette = {
    Normal       = { fg = '#d8dee9', bg = '#1b202b', ctermfg = 253, ctermbg = 235, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#4c5e7a',                 ctermfg = 60,                 cterm16_fg = 'Blue' },
    FrameGrain   = { fg = '#354157',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#88c0d0', bold = true,    ctermfg = 110,                cterm16_fg = 'Cyan' },
    Header       = { fg = '#eceff4', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#88c0d0',                 ctermfg = 110,                cterm16_fg = 'Cyan' },
    Icon         = { fg = '#88c0d0',                 ctermfg = 110,                cterm16_fg = 'Cyan' },
    Key          = { fg = '#ebcb8b', bold = true,    ctermfg = 222,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#eceff4',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#8fbcbb', bold = true,    ctermfg = 109,                cterm16_fg = 'Cyan' },
    Dir          = { fg = '#616e88',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#d8dee9',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7b88a1',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#a3be8c', bold = true,    ctermfg = 108,                cterm16_fg = 'Green' },
    Art1         = { fg = '#5e81ac',                 ctermfg = 67,                 cterm16_fg = 'Blue' },
    Art2         = { fg = '#8fbcbb', bold = true,    ctermfg = 109,                cterm16_fg = 'Green' },
    Art3         = { fg = '#b48ead',                 ctermfg = 139,                cterm16_fg = 'Magenta' },
    Art4         = { fg = '#ebcb8b', bold = true,    ctermfg = 222,                cterm16_fg = 'Yellow' },
    ArtDim       = { fg = '#88c0d0',                 ctermfg = 110,                cterm16_fg = 'Cyan' },
  },

  -- Clean frosted pure-ASCII NEOVIM banner (all lines exact 46 cols)
  header = {
    { { ' _   _  _____  _____  _   _  _____  __   __   ', hl = 'BaDashHeader' } },
    { { '| \\ | ||  ___||  _  || | | ||_   _||  \\ /  |  ', hl = 'BaDashHeader' } },
    { { '|  \\| || |__  | | | || | | |  | |  | . v . |  ', hl = 'BaDashHeaderAccent' } },
    { { '| . ` ||  __| | | | || \\ / |  | |  | |\\_/| |  ', hl = 'BaDashHeaderAccent' } },
    { { '|_|\\__||_____|\\_____/ \\___/  |___| |_|   |_|  ', hl = 'BaDashArt1' } },
  },

  subtitle = {
    { '* ', hl = 'BaDashDesc' },
    { 'nordic frost // aurora night', hl = 'BaDashTitle' },
    { ' *', hl = 'BaDashDesc' },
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
    'crisp air, clear logic',
    'northern lights above quiet buffers',
    'warm hearth in a winter terminal',
    'snow settles, focus sharpens',
    'still fjord, clean commits',
  },

  -- Ambient togglable weather: gentle snowfall across the entire aurora canvas
  weather = {
    kind = 'snow',
    interval_ms = 460,
    max_particles = 14,
    spawn_chance = 0.34,
    glyphs = { '.', '*', '+', ',' },
    hls = { 'BaDashDesc', 'BaDashArtDim', 'BaDashFooter' },
  },

  -- Outer frosted snow-draped frame anchored near the window borders
  frame = {
    style = 'frost',
    anchor = 'window',
    top_label = 'NORD // AURORA',
    bottom_label = 'winter fjord',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = frost_beam(ctx.width, '.-*', '*-.' , '~~-._*-.', ctx.top_label),
        bottom = frost_beam(ctx.width, "'--", "--'", '---~---.', ctx.bottom_label),
        left = function(rel)
          local is_flake = (rel % 5) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_flake and '*' or '.', hl = is_flake and 'BaDashDesc' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_flake = (rel % 5) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_flake and '*' or '.', hl = is_flake and 'BaDashDesc' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP (no tiny right-side box: the whole terminal is the scene!)
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Shimmering Northern Lights undulating across the full top sky (~2.3s)
      aurora = {
        interval_ms = 2300,
        initial_delay_ms = 1400,
        states = { 0, 3, 6, 9, 6, 3 },
      },
      -- Quiet arctic star twinkle
      stars = {
        interval_ms = { 4200, 900, 3300, 850 },
        initial_delay_ms = 2200,
        states = { 1, 2, 3, 4 },
      },
      -- Cozy cabin chimney smoke curling upward (~1.7s)
      smoke = {
        interval_ms = 1700,
        initial_delay_ms = 1100,
        states = {
          { s1 = '  . ', s2 = ' (  ', s3 = '  ) ' },
          { s1 = ' .  ', s2 = '  ) ', s3 = ' (  ' },
          { s1 = '  ~ ', s2 = ' (  ', s3 = '  ) ' },
          { s1 = '   .', s2 = '  ) ', s3 = ' (  ' },
        },
      },
      -- Warm cabin window & trail lantern hearth glow
      hearth = {
        interval_ms = { 3900, 950, 3200, 900 },
        initial_delay_ms = 2600,
        states = {
          { win = '[##]', lamp = '(*)' },
          { win = '[#*]', lamp = '(+)' },
          { win = '[##]', lamp = '(*)' },
          { win = '[*#]', lamp = '(o)' },
        },
      },
      -- Frozen fjord lake reflecting the aurora (~2.6s)
      fjord = {
        interval_ms = 2600,
        initial_delay_ms = 1900,
        states = { 0, 2, 4, 2 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local ground_y = H - 3

      -- 1. Full-width twinkling arctic starry sky (upper half)
      local star_glyphs = { '.', '*', '+', '.' }
      local star_rows = math.min(math.floor(H * 0.45), 16)
      for y = 1, star_rows do
        for x = 3, W - 2, 11 do
          local hash = (x * 17 + y * 31) % 13
          if hash < 3 then
            local sx = x + ((y * 7) % 8)
            local phase = ((hash + s.stars) % #star_glyphs) + 1
            local ch = star_glyphs[phase]
            local hl = ch == '*' and 'BaDashDesc' or 'BaDashFooter'
            canvas:put(sx, y, ch, hl)
          end
        end
      end

      -- 2. Full-width shimmering Aurora Borealis curtains across the upper sky
      local aurora_shift = s.aurora or 0
      local ribbon_rows = math.min(5, math.max(2, (mask and mask.top or 6) - 1))
      for x = 2, W - 1 do
        local wave = math.floor(math.sin((x + aurora_shift) * 0.11) * 1.6 + 1.5)
        local y0 = 1 + (wave % math.max(1, ribbon_rows))
        local glyph_idx = (x + aurora_shift) % 6
        if glyph_idx < 4 then
          local top_ch = (glyph_idx % 2 == 0) and '~' or ':'
          local mid_ch = (glyph_idx % 2 == 0) and ':' or '.'
          local hl_top = ((x + aurora_shift) % 14 < 5) and 'BaDashArt3' or 'BaDashArt2'
          canvas:put(x, y0, top_ch, hl_top)
          if y0 + 1 <= ribbon_rows + 1 then
            canvas:put(x, y0 + 1, mid_ch, 'BaDashArtDim')
          end
        end
      end

      -- 3. Crisp polar crescent moon in the upper-left sky
      if W >= 70 and H >= 16 then
        local mx = math.max(5, math.floor(W * 0.08))
        canvas:stamp(mx, 3, { ' .-. ', '(   )', " '-' " }, 'BaDashArt4')
      end

      -- 4. Sweeping snow-capped mountain ranges flanking BOTH left & right of the menu
      local left_space = mask and (mask.left - 1) or math.floor(W * 0.3)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.7)
      local right_space = W - right_start + 1

      if left_space >= 16 and H >= 20 then
        local mt_h = math.min(13, math.floor(H * 0.36))
        local base_y = ground_y - 3
        draw_peak(canvas, math.max(10, math.floor(left_space * 0.38)), base_y - mt_h, mt_h, 3)
        if left_space >= 28 then
          local mt2_h = math.max(7, mt_h - 3)
          draw_peak(canvas, math.floor(left_space * 0.78), base_y - mt2_h, mt2_h, 2)
        end
      end

      if right_space >= 16 and H >= 20 then
        local mt_h = math.min(14, math.floor(H * 0.38))
        local base_y = ground_y - 3
        draw_peak(canvas, right_start + math.floor(right_space * 0.58), base_y - mt_h, mt_h, 3)
        if right_space >= 28 then
          local mt2_h = math.max(7, mt_h - 4)
          draw_peak(canvas, right_start + math.floor(right_space * 0.24), base_y - mt2_h, mt2_h, 2)
        end
      end

      -- 5. Snow-dusted Nordic pine forest & warm trail lantern on the left flank
      if left_space >= 12 and H >= 18 then
        local tree_y = ground_y - 1
        local lantern_x = left_space >= 20 and (left_space - 5) or nil
        local tree_max_x = lantern_x and (lantern_x - 5) or (left_space - 4)
        local step = math.max(7, math.floor(tree_max_x / 4))
        local sizes = { 'lg', 'md', 'sm', 'md' }
        local idx = 1
        for tx = 5, tree_max_x, step do
          draw_pine(canvas, tx, tree_y, sizes[((idx - 1) % #sizes) + 1])
          idx = idx + 1
        end
        -- Warm snowy trail lantern post standing in a clearing beside the trees
        if lantern_x then
          canvas:put(lantern_x, tree_y - 3, s.hearth.lamp, 'BaDashArt4', true)
          canvas:put(lantern_x + 1, tree_y - 2, '|', 'BaDashFrame', true)
          canvas:put(lantern_x + 1, tree_y - 1, '|', 'BaDashFrame', true)
          canvas:put(lantern_x, tree_y, '_|_', 'BaDashDesc', true)
        end
      end

      -- 6. Cozy Nordic winter cabin with glowing hearth window & rising chimney smoke on right flank
      if right_space >= 22 and H >= 18 then
        local cabin_x = right_start + math.max(3, math.floor((right_space - 17) * 0.45))
        local cabin_y = ground_y - 6

        -- Rising chimney smoke
        canvas:put(cabin_x + 10, cabin_y - 3, s.smoke.s1, 'BaDashFooter')
        canvas:put(cabin_x + 10, cabin_y - 2, s.smoke.s2, 'BaDashArtDim')
        canvas:put(cabin_x + 10, cabin_y - 1, s.smoke.s3, 'BaDashArtDim')

        -- Snow-laden cabin roof + chimney (opaque so it sits cleanly in front of distant peaks)
        canvas:put(cabin_x + 11, cabin_y, '||', 'BaDashFrame', true)
        canvas:put(cabin_x + 3, cabin_y + 1, '.~~~---~~~.', 'BaDashDesc', true)
        canvas:put(cabin_x + 2, cabin_y + 2, '/~~~~~~~~~~~\\', 'BaDashDesc', true)
        canvas:put(cabin_x + 1, cabin_y + 3, '/=============\\', 'BaDashArt1', true)
        -- Timber cabin walls + glowing amber hearth window + doorway
        canvas:put(cabin_x + 2, cabin_y + 4, '|  ', 'BaDashFrame', true)
        canvas:put(cabin_x + 5, cabin_y + 4, s.hearth.win, 'BaDashArt4', true)
        canvas:put(cabin_x + 9, cabin_y + 4, '  _  |', 'BaDashFrame', true)
        canvas:put(cabin_x + 2, cabin_y + 5, '|       | | |', 'BaDashFrame', true)
        canvas:put(cabin_x + 1, cabin_y + 6, '===============', 'BaDashDesc', true)

        -- Flanking pines beside the cabin
        if cabin_x - right_start >= 6 then
          draw_pine(canvas, right_start + 3, ground_y - 1, 'md')
        end
        if W - (cabin_x + 17) >= 5 then
          draw_pine(canvas, cabin_x + 19, ground_y - 1, 'lg')
        end
      elseif right_space >= 12 and H >= 18 then
        draw_pine(canvas, right_start + math.floor(right_space / 2), ground_y - 1, 'md')
      end

      -- 7. Full-width rolling snowdrifts & frozen fjord reflecting the aurora along the bottom
      canvas:tile_row(ground_y, '_.-~~-._  ..  ', 'BaDashDesc', 0)
      if ground_y + 1 <= H then
        canvas:tile_row(ground_y + 1, '  ~~~   ::::   ~~   ...   ', 'BaDashArtDim', s.fjord)
      end
      if ground_y + 2 <= H then
        canvas:tile_row(ground_y + 2, '    ~~    ::    ~~~    ..    ', 'BaDashArt2', (s.fjord or 0) + 3)
      end
      if ground_y + 3 <= H then
        canvas:tile_row(ground_y + 3, '  .   ~~~    .    ~~    .   ', 'BaDashFrameGrain', (s.fjord or 0) + 1)
      end
    end,
  },
}
