-- Full-Canvas Theme: Naruto // Konohagakure Evening Lantern Village & Ichiraku Ramen
-- Authentic Masashi Kishimoto Konoha architecture merged with evening lantern atmosphere:
--   - Upper Sky: Deep cool twilight-slate night sky (#131820), pale crescent moon, stars,
--     and draped catenary chochin lantern garlands curving across the alley
--   - Left Flank: Ichiraku Ramen stall topped by a 2nd-story stucco-and-timber Konoha shop,
--     receding stepped Konoha apartment blocks with exposed exterior pipes & iconic cylindrical
--     rooftop water towers, towering Konoha forest pines, utility pole, and far-horizon rooftops
--   - Right Flank: Moonlit Hokage Rock Monument cliff high in the twilight sky above the crimson
--     Hokage Mansion dome & watchtower, staggered hillside Konoha houses (terracotta & flat/domed
--     stucco roofs, exposed pipes, glowing shoji windows) resting on textured Japanese ishigaki
--     stone retaining walls with moss, winding stone steps, and Naruto's steaming ramen bowl stack
--   - Bottom: Organic, curving cobblestone mountain-village street (never ruler-straight!)
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal Ichiraku timber & lantern frame beam of exact display `width`
---@param width integer
---@param label? string
---@return BA.dashboard.Segment[]
local function ichiraku_beam(width, label)
  local left_cap = '={o}=='
  local right_cap = '=={o}='
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===~===---'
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
      local hl = ch == '~' and 'BaDashArt3' or (ch == '-' and 'BaDashFrameGrain' or 'BaDashFrame')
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
    { '=', hl = 'BaDashFrame' },
    { '{o}', hl = 'BaDashLantern' },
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
  out[#out + 1] = { '{o}', hl = 'BaDashLantern' }
  out[#out + 1] = { '=', hl = 'BaDashFrame' }
  return out
end

--- Draw an ornate hanging wooden Ichiraku MENU board wrapping cleanly around `ctx.mask`
---@param canvas BA.dashboard.Canvas
---@param mask { top: integer, bottom: integer, left: integer, right: integer }
---@param W integer
---@param H integer
local function draw_central_menu_board(canvas, mask, W, H)
  local x1 = mask.left - 3
  local x2 = mask.right + 3
  local y1 = mask.top - 1
  local y2 = mask.bottom + 1
  local bw = x2 - x1 + 1
  if x1 < 1 or x2 > W or y1 < 2 or y2 > H or bw < 32 then
    return
  end

  -- Two iron chains suspending the wooden menu board cleanly from the overhead beam
  local chain_l = x1 + 6
  local chain_r = x2 - 6
  for y = 1, y1 - 1 do
    canvas:put(chain_l, y, '|', 'BaDashFrame', true)
    canvas:put(chain_r, y, '|', 'BaDashFrame', true)
  end

  -- Carved top wooden menu header with warm brass mounts
  local top_tag = '[ (@) ICHIRAKU RAMEN -- MENU (@) ]'
  local top_rem = bw - 6 - #top_tag
  local tl = math.max(0, math.floor(top_rem / 2))
  local tr = math.max(0, top_rem - tl)
  canvas:put(x1, y1, '+==', 'BaDashTimber', true)
  canvas:put(x1 + 3, y1, string.rep('=', tl), 'BaDashTimber', true)
  canvas:put(x1 + 3 + tl, y1, top_tag, 'BaDashShoji', true)
  canvas:put(x1 + 3 + tl + #top_tag, y1, string.rep('=', tr), 'BaDashTimber', true)
  canvas:put(x2 - 2, y1, '==+', 'BaDashTimber', true)

  -- Carved bottom menu beam with signature specials
  local bot_tag = '[ MISO 780 * SHIO 720 * CHASHU 900 ]'
  local bot_rem = bw - 6 - #bot_tag
  local bl = math.max(0, math.floor(bot_rem / 2))
  local br = math.max(0, bot_rem - bl)
  canvas:put(x1, y2, '+==', 'BaDashTimber', true)
  canvas:put(x1 + 3, y2, string.rep('=', bl), 'BaDashTimber', true)
  canvas:put(x1 + 3 + bl, y2, bot_tag, 'BaDashFrameAccent', true)
  canvas:put(x1 + 3 + bl + #bot_tag, y2, string.rep('=', br), 'BaDashTimber', true)
  canvas:put(x2 - 2, y2, '==+', 'BaDashTimber', true)

  -- Double-timber vertical menu frame rails with wooden pegs
  for y = y1 + 1, y2 - 1 do
    local is_peg = ((y - y1) % 6 == 0)
    canvas:put(x1,     y, '|', 'BaDashTimber', true)
    canvas:put(x1 + 1, y, is_peg and '+' or '|', is_peg and 'BaDashShoji' or 'BaDashFrameGrain', true)
    canvas:put(x2 - 1, y, is_peg and '+' or '|', is_peg and 'BaDashShoji' or 'BaDashFrameGrain', true)
    canvas:put(x2,     y, '|', 'BaDashTimber', true)
  end
end

--- Draw a glowing warm amber shoji lattice window (`w` cols wide x `h` rows tall)
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param bright boolean
local function draw_shoji_window(canvas, x, y, w, h, bright)
  if w < 5 or h < 2 then return end
  local inner = w - 2
  local fill_hl = bright and 'BaDashShojiBright' or 'BaDashShoji'
  for dy = 0, h - 1 do
    local row = {}
    for i = 1, inner do
      if dy == h - 1 then
        row[i] = (i % 3 == 0) and '+' or '-'
      else
        row[i] = (i % 3 == 0) and '|' or '#'
      end
    end
    canvas:put(x, y + dy, '|', 'BaDashTimber', true)
    canvas:put(x + 1, y + dy, table.concat(row), fill_hl, true)
    for i = 3, inner, 3 do
      canvas:put(x + i, y + dy, dy == h - 1 and '+' or '|', 'BaDashTimber', true)
    end
    canvas:put(x + w - 1, y + dy, '|', 'BaDashTimber', true)
  end
end

--- Draw a textured Japanese mountain-village `ishigaki` stone retaining foundation
--- with interlocking masonry courses, subtle hillside moss tufts & weathered rock grain!
---@param put_y fun(x: integer, y: integer, text: string, hl: string)
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param lantern_niche? boolean
local function draw_ishigaki(put_y, x, y, w, h, lantern_niche)
  if w < 6 or h < 1 then return end
  put_y(x, y, '+' .. string.rep('=', w - 2) .. '+', 'BaDashStone')
  for dy = 1, h - 1 do
    local pat = (dy % 2 == 1) and '[###][##]' or '##][###]['
    local inner_w = w - 2
    local line = string.rep(pat, math.ceil(inner_w / #pat) + 1):sub(1, inner_w)
    local hl = (dy % 2 == 1) and 'BaDashStone' or 'BaDashStoneDim'
    put_y(x, y + dy, '/', 'BaDashStoneDim')
    put_y(x + 1, y + dy, line, hl)
    put_y(x + w - 1, y + dy, '\\', 'BaDashStoneDim')
    -- Subtle Konoha moss tufts tucked into the stone joints
    if dy == 1 and w >= 12 then
      put_y(x + 2, y + dy, '@@', 'BaDashLeaf')
    elseif dy == h - 1 and w >= 14 then
      put_y(x + w - 5, y + dy, '@@@', 'BaDashLeaf')
    end
    -- Optional small recessed stone lantern niche in taller retaining walls
    if lantern_niche and dy == math.floor(h / 2) and w >= 16 then
      local nx = x + math.floor(w / 2) - 2
      put_y(nx, y + dy, '[o]', 'BaDashShoji')
      put_y(nx, y + dy, '[', 'BaDashStone')
      put_y(nx + 2, y + dy, ']', 'BaDashStone')
    end
  end
end

---@type BA.dashboard.Theme
return {
  id = 'naruto_ramen',
  label = 'KONOHA // ICHIRAKU',

  -- Cool Konoha twilight-slate night background (#131820 — ZERO multicolor bg patches!),
  -- combining authentic Konoha stucco, warm terracotta roofs, exposed industrial pipes,
  -- moonlit ishigaki stone walls, Hidden Leaf forest pines, and focused golden shoji/lantern glow!
  palette = {
    Normal       = { fg = '#d5dde3', bg = '#131820', ctermfg = 253, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#687382',                 ctermfg = 242,                cterm16_fg = 'Grey' },
    FrameGrain   = { fg = '#3b4452',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#e8e3da', bold = true,    ctermfg = 254,                cterm16_fg = 'White' },
    Header       = { fg = '#eb6b34', bold = true,    ctermfg = 202,                cterm16_fg = 'Red' },
    HeaderAccent = { fg = '#f2efe8', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    Icon         = { fg = '#64b56a',                 ctermfg = 71,                 cterm16_fg = 'Green' },
    Key          = { fg = '#e05246', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    Desc         = { fg = '#edf0f2',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#64b56a', bold = true,    ctermfg = 71,                 cterm16_fg = 'Green' },
    Dir          = { fg = '#606d7a',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#dce2e8',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7c8a96',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#eb7b38', bold = true,    ctermfg = 208,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#7d8a99',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Art2         = { fg = '#5cb366', bold = true,    ctermfg = 71,                 cterm16_fg = 'Green' },
    Art3         = { fg = '#ebb052', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#e84c3d', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#82c4d6',                 ctermfg = 116,                cterm16_fg = 'Cyan' },

    -- Authentic Konoha evening pure-foreground colors (all inherit Normal.bg!)
    Shoji        = { fg = '#eda949', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    ShojiBright  = { fg = '#ffd985', bold = true,    ctermfg = 222,                cterm16_fg = 'Yellow' },
    Lantern      = { fg = '#f2503f', bold = true,    ctermfg = 203,                cterm16_fg = 'Red' },
    Terracotta   = { fg = '#b85a3e', bold = true,    ctermfg = 131,                cterm16_fg = 'DarkRed' },
    Timber       = { fg = '#916748', bold = true,    ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Stucco       = { fg = '#a0aab5',                 ctermfg = 248,                cterm16_fg = 'LightGrey' },
    Pipe         = { fg = '#708294', bold = true,    ctermfg = 67,                 cterm16_fg = 'Grey' },
    Roof         = { fg = '#58677a', bold = true,    ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    Stone        = { fg = '#8b98a8', bold = true,    ctermfg = 103,                cterm16_fg = 'Grey' },
    StoneDim     = { fg = '#505c6b',                 ctermfg = 240,                cterm16_fg = 'DarkGrey' },
    Moon         = { fg = '#eef5ff', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    Leaf         = { fg = '#4ea35a', bold = true,    ctermfg = 71,                 cterm16_fg = 'Green' },
  },

  -- Bold Konoha ramen-shop signboard pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashDesc' } },
  },

  subtitle = {
    { '(@) ', hl = 'BaDashLantern' },
    { 'ichiraku ramen // konohagakure', hl = 'BaDashTitle' },
    { ' (@)', hl = 'BaDashLantern' },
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

  startup_icon = '@ ',

  quotes = {
    'believe it! -- miso pork ramen, extra chashu',
    'teuchi-san keeps the broth simmering all night',
    'will of fire burning under the hokage rock',
    'warm ramen after a long S-rank refactor',
    'dattebayo -- one more bowl, one more commit!',
  },

  -- Ambient togglable weather: gentle Konoha evening breeze & drifting village leaves
  weather = {
    kind = 'leaves',
    interval_ms = 450,
    max_particles = 6,
    spawn_chance = 0.22,
    glyphs = { ',', "'", '`', '~' },
    hls = { 'BaDashLeaf', 'BaDashShoji', 'BaDashLantern', 'BaDashDesc' },
  },

  -- Outer Ichiraku timber & lantern frame anchored near the window borders
  frame = {
    style = 'ichiraku',
    anchor = 'window',
    top_label = 'KONOHA // ICHIRAKU RAMEN',
    bottom_label = 'believe it! // dattebayo',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = ichiraku_beam(ctx.width, ctx.top_label),
        bottom = ichiraku_beam(ctx.width, ctx.bottom_label),
        left = function(rel)
          local is_lan = (rel % 6) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_lan and 'o' or ':', hl = is_lan and 'BaDashLantern' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_lan = (rel % 6) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_lan and 'o' or ':', hl = is_lan and 'BaDashLantern' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 1,
    layers = {
      -- Hot ramen steam rising lazily from Ichiraku's stockpot & bowls (~1.5s)
      steam = {
        interval_ms = 1500,
        initial_delay_ms = 850,
        states = {
          { s1 = ' (  ) ', s2 = '  )(  ', s3 = ' (  ) ' },
          { s1 = '  )(  ', s2 = ' (  ) ', s3 = '  )(  ' },
          { s1 = ' ( )  ', s2 = '  )(  ', s3 = ' ( )  ' },
          { s1 = '  ) ( ', s2 = ' ( )  ', s3 = '  ) ( ' },
        },
      },
      -- Ichiraku noren curtains fluttering gently in the evening breeze (~2.6s)
      noren = {
        interval_ms = 2600,
        initial_delay_ms = 1400,
        states = { '|', '/', '|', '\\' },
      },
      -- Glowing crimson chochin lanterns & warm shoji breath (~2.8s)
      lanterns = {
        interval_ms = { 3400, 900, 3100, 850 },
        initial_delay_ms = 1600,
        states = {
          { lan = '(o)', core = 'o', glow = '*', bright = false },
          { lan = '(*)', core = '*', glow = '+', bright = true },
          { lan = '(o)', core = 'o', glow = '*', bright = false },
          { lan = '(+)', core = '+', glow = 'o', bright = true },
        },
      },
      -- Subtle lantern-reflection shimmer along the curving mountain-village cobblestones (~2.4s)
      village = {
        interval_ms = 2400,
        initial_delay_ms = 1500,
        states = { 0, 1, 2, 1 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local st = s.steam or { s1 = ' (  ) ', s2 = '  )(  ', s3 = ' (  ) ' }
      local lt = s.lanterns or { lan = '(o)', core = 'o', glow = '*', bright = false }
      local noren_ch = s.noren or '|'
      local v_phase = s.village or 0

      local counter_y = H - 3
      local floor_y = counter_y - 1

      local board_x1 = mask and (mask.left - 3) or math.floor(W * 0.28)
      local board_x2 = mask and (mask.right + 3) or math.floor(W * 0.72)
      local board_y1 = mask and (mask.top - 1) or 6
      local left_space = board_x1 - 1
      local right_start = board_x2 + 1
      local right_space = W - right_start + 1

      local function put_y(x, y, text, hl)
        if y >= 1 and y <= H and x <= W and x + #text - 1 >= 1 then
          local x1 = math.max(1, x)
          local x2 = math.min(W, x + #text - 1)
          canvas:put(x1, y, text:sub(x1 - x + 1, x2 - x + 1), hl, true)
        end
      end

      -- =========================================================================
      -- 1. TWILIGHT KONOHA NIGHT SKY, CRESCENT MOON & OVERHEAD LANTERN GARLANDS!
      -- =========================================================================
      if H >= 16 then
        local star_pts = {
          { 0.08, 2, '.' }, { 0.16, 3, '*' }, { 0.24, 2, '.' }, { 0.34, 2, '.' },
          { 0.42, 3, '*' }, { 0.56, 2, '.' }, { 0.64, 3, '.' }, { 0.74, 2, '*' },
          { 0.84, 2, '.' }, { 0.92, 3, '.' },
        }
        for _, sp in ipairs(star_pts) do
          local sx_p = math.floor(W * sp[1])
          if sx_p >= 3 and sx_p <= W - 3 then
            put_y(sx_p, sp[2], sp[3], (sp[3] == '*') and 'BaDashMoon' or 'BaDashFooter')
          end
        end

        -- Crisp pale crescent moon glowing cleanly between the menu chains above the alley!
        local moon_x = math.floor((board_x1 + board_x2) / 2) - 9
        if moon_x > board_x1 + 8 and moon_x + 4 < board_x2 - 8 and board_y1 >= 6 then
          put_y(moon_x + 1, 2, '.-.', 'BaDashMoon')
          put_y(moon_x,     3, '(  \'', 'BaDashMoon')
          put_y(moon_x + 1, 4, '`-\'', 'BaDashMoon')
        elseif W >= 50 then
          put_y(math.floor(W * 0.48), 2, '(_)', 'BaDashMoon')
        end

        -- Draped catenary overhead chochin lantern garland stretching across the alley!
        if board_y1 >= 5 and W >= 90 then
          local g_l = (left_space >= 46) and 35 or (board_x1 - 2)
          local g_r = right_start
          local g_span = g_r - g_l
          local sag_y = math.min(board_y1 - 2, 6)
          if g_span >= 40 and sag_y >= 4 then
            local count = math.max(6, math.floor(g_span / 12))
            local prev_x, prev_y = nil, nil
            for i = 0, count do
              local t = i / count
              local lx = math.floor(g_l + t * g_span)
              local dy = math.floor(4 * t * (1 - t) * (sag_y - 3) + 0.5)
              local ly = 3 + dy
              if prev_x then
                local mid_lx = math.floor((prev_x + lx) / 2)
                local mid_ly = math.floor((prev_y + ly) / 2)
                for wx = prev_x + 2, lx - 2 do
                  local wy = (wx < mid_lx) and prev_y or ((wx > mid_lx) and ly or mid_ly)
                  put_y(wx, wy, '-', 'BaDashFrameGrain')
                end
              end
              if i > 0 and i < count then
                local is_alt = (i % 2 == 0)
                put_y(lx - 1, ly, lt.lan, 'BaDashLantern')
                put_y(lx,     ly, is_alt and lt.core or lt.glow, is_alt and 'BaDashShojiBright' or 'BaDashShoji')
              end
              prev_x, prev_y = lx, ly
            end
          end
        end
      end

      -- =========================================================================
      -- 2. LEFT FLANK: KONOHAGAKURE GOING FAR INTO THE HORIZON ABOVE ICHIRAKU!
      --    - Far-horizon Konoha rooftops, forested bowl ridge & rounded domes (`y = 4..11`)
      --    - Mid-distance Konoha stucco apartment with exposed pipes & iconic rooftop WATER TOWER!
      --    - Towering Konoha forest pines woven between residential blocks
      --    - 2nd-story stucco-and-timber shop directly above Ichiraku Ramen
      --    - Wooden utility pole + staggered curving back-alley Konoha shops on stone ishigaki!
      -- =========================================================================
      if left_space >= 30 and H >= 26 then
        local sw = math.min(31, left_space - 2)
        local sx = (left_space >= 46) and 2 or math.max(2, math.floor((left_space - sw) / 2) + 1)
        local sy = math.max(12, floor_y - 19)
        local m_top = sy - 10

        -- 2d. FAR-HORIZON KONOHA VILLAGE SKYLINE GOING DEEP INTO THE FOREST BOWL!
        if m_top >= 8 then
          -- Distant forested mountain-bowl ridge & far Konoha village roofs stretching across `1..left_space`
          local hz_y = math.max(3, m_top - 10)
          if hz_y >= 3 and m_top >= 13 then
            -- Forested mountain rim & tiny glowing far-horizon Konoha roofs (`y = 5..9`)
            put_y(2,  hz_y,     '  .---.      /====\\    .@@@@.   /===\\', 'BaDashStoneDim')
            put_y(15, hz_y,     '/====\\', 'BaDashTerracotta')
            put_y(25, hz_y,     '.@@@@.', 'BaDashLeaf')
            put_y(34, hz_y,     '/===\\', 'BaDashRoof')
            put_y(2,  hz_y + 1, ' /=====\\    | *  * |  @@@@@@@@ | * |  .---.', 'BaDashRoof')
            put_y(16, hz_y + 1, '*  *', 'BaDashShoji')
            put_y(24, hz_y + 1, '@@@@@@@@', 'BaDashLeaf')
            put_y(35, hz_y + 1, '*', 'BaDashShoji')
            put_y(40, hz_y + 1, '.---.', 'BaDashTerracotta')
            if left_space >= 48 then
              put_y(39, hz_y + 2, '/====\\   .@@@@.  /===\\', 'BaDashTerracotta')
              put_y(48, hz_y + 2, '.@@@@.', 'BaDashLeaf')
              put_y(56, hz_y + 2, '/==\\', 'BaDashRoof')
              put_y(39, hz_y + 3, '| * *|  @@####@@ | *|', 'BaDashStucco')
              put_y(41, hz_y + 3, '* *', 'BaDashShoji')
              put_y(47, hz_y + 3, '@@####@@', 'BaDashLeaf')
              put_y(57, hz_y + 3, '*', 'BaDashShojiBright')
              -- Receding curved distant lantern garland bending around the far mountain alley!
              put_y(41, hz_y + 5, 'o---o--o-.', 'BaDashLantern')
              put_y(41, hz_y + 5, 'o', 'BaDashShojiBright')
              put_y(45, hz_y + 5, 'o', 'BaDashShoji')
              put_y(48, hz_y + 5, 'o', 'BaDashShojiBright')
            end
          end

          -- Mid-distance Konoha Stucco Apartment + Iconic Cylindrical Rooftop WATER TOWER (Rasengan tank!)
          local uy = m_top - 7
          if uy >= 3 then
            -- Iconic cylindrical Konoha water tower perched on the apartment roof (`uy .. uy+2`)
            put_y(sx + 4, uy,     ' .====. ', 'BaDashPipe')
            put_y(sx + 4, uy + 1, '|######|', 'BaDashPipe')
            put_y(sx + 5, uy + 1, '======', 'BaDashStucco')
            put_y(sx + 4, uy + 2, ' / || \\ ', 'BaDashPipe')
            -- Flat-topped Konoha stucco apartment with exposed vertical pipe & glowing windows!
            put_y(sx + 2, uy + 3, '+==================+', 'BaDashStucco')
            put_y(sx + 2, uy + 4, '| [##|##]   [##] |||', 'BaDashStucco')
            put_y(sx + 4, uy + 4, '[##|##]', 'BaDashShoji')
            put_y(sx + 14, uy + 4, '[##]', 'BaDashShojiBright')
            put_y(sx + 19, uy + 4, '||', 'BaDashPipe')
            put_y(sx + 2, uy + 5, '| [##|##]   [##] |||', 'BaDashStucco')
            put_y(sx + 4, uy + 5, '[##|##]', 'BaDashShoji')
            put_y(sx + 14, uy + 5, '[##]', 'BaDashShoji')
            put_y(sx + 19, uy + 5, '||', 'BaDashPipe')
            put_y(sx + 2, uy + 6, '+==================+', 'BaDashStone')
            -- Towering Konoha forest pine rising right beside the stucco apartment!
            put_y(sx + 23, uy + 1, ' .@@@@. ', 'BaDashLeaf')
            put_y(sx + 22, uy + 2, '@@@####@@', 'BaDashLeaf')
            put_y(sx + 22, uy + 3, '@@####@@@', 'BaDashLeaf')
            put_y(sx + 23, uy + 4, ' @@@@@@ ', 'BaDashLeaf')
            put_y(sx + 26, uy + 5, '||', 'BaDashTimber')
            put_y(sx + 26, uy + 6, '||', 'BaDashTimber')
          end
        end

        -- 2b. 2ND-STORY KONOHA STUCCO & TIMBER SHOP DIRECTLY ABOVE ICHIRAKU (`y = sy - 10 .. sy - 1`)!
        if m_top >= 2 then
          -- Warm terracotta Konoha pitched upper roof eaves
          put_y(sx + 2, m_top,     '/' .. string.rep('=', sw - 6) .. '\\', 'BaDashTerracotta')
          put_y(sx + 1, m_top + 1, '/' .. string.rep('~', sw - 4) .. '\\', 'BaDashTerracotta')
          put_y(sx,     m_top + 2, '+' .. string.rep('=', sw - 2) .. '+', 'BaDashTimber')

          -- Weathered stucco wall + exposed exterior vertical pipe (`||`) on far left + glowing shoji window!
          for my = m_top + 3, sy - 1 do
            put_y(sx,          my, '|', 'BaDashTimber')
            put_y(sx + 1,      my, '|', 'BaDashPipe')
            put_y(sx + 2,      my, string.rep(' ', sw - 3), 'BaDashNormal')
            put_y(sx + sw - 1, my, '|', 'BaDashTimber')
          end
          put_y(sx + 1, m_top + 4, '=', 'BaDashPipe') -- pipe bracket
          put_y(sx + 1, m_top + 7, '=', 'BaDashPipe')

          local win_w = math.min(18, sw - 9)
          local win_x = sx + 3
          local win_h = math.min(4, sy - m_top - 5)
          if win_h >= 2 then
            draw_shoji_window(canvas, win_x, m_top + 3, win_w, win_h, lt.bright)
          end

          -- Wooden balcony railing right beneath the glowing shoji window
          local rail_y = m_top + 3 + win_h
          if rail_y <= sy - 2 then
            put_y(win_x, rail_y,     '+' .. string.rep('-', win_w - 2) .. '+', 'BaDashTimber')
            put_y(win_x, rail_y + 1, '|' .. string.rep('#|', math.floor((win_w - 2) / 2)):sub(1, win_w - 2) .. '|', 'BaDashTimber')
          end

          -- Hanging vertical wooden shop signboard & glowing red lantern on the right timber post
          local sb_x = sx + sw - 5
          if sb_x > win_x + win_w then
            put_y(sb_x, m_top + 3, '+--+', 'BaDashTimber')
            put_y(sb_x, m_top + 4, '|RA|', 'BaDashShoji')
            put_y(sb_x, m_top + 5, '|ME|', 'BaDashShoji')
            put_y(sb_x, m_top + 6, '|N!|', 'BaDashLantern')
            put_y(sb_x, m_top + 7, '+--+', 'BaDashTimber')
          end
          if sx + sw + 2 <= left_space then
            put_y(sx + sw,     m_top + 3, lt.lan, 'BaDashLantern')
            put_y(sx + sw + 1, m_top + 3, lt.core, 'BaDashShojiBright')
          end
        end

        -- 2c. TALL WOODEN UTILITY POLE & STAGGERED RECEDING KONOHA ALLEY SHOPS ON ISHIGAKI STONE!
        local alley_x1 = sx + sw + 2
        local alley_w = left_space - alley_x1 + 1
        if alley_w >= 13 then
          local pole_x = alley_x1 + 1
          local pole_top = math.max(3, m_top - 4)
          put_y(pole_x - 2, pole_top + 1, '==+==', 'BaDashTimber')
          put_y(pole_x - 2, pole_top + 3, '==+==', 'BaDashTimber')
          for py = pole_top, floor_y do
            put_y(pole_x, py, '|', 'BaDashTimber')
          end
          put_y(pole_x + 1, pole_top + 4, '[#]', 'BaDashPipe')
          put_y(pole_x + 2, pole_top + 2, '-' .. lt.lan, 'BaDashLantern')
          put_y(pole_x + 4, pole_top + 2, lt.core, 'BaDashShojiBright')

          -- Split wide alleys (`bw >= 20`, e.g. 210x55) into TWO staggered Konoha shops receding around the bend!
          local bx1 = pole_x + 3
          local total_bw = left_space - bx1
          if total_bw >= 20 then
            -- Closer staggered Konoha shop (`bx1`, width 11, sitting on textured ishigaki stone!)
            local b1_w = 11
            local b1_top = math.max(8, sy - 5)
            local b1_stone_y = floor_y - 5
            put_y(bx1 + 1, b1_top,     '/' .. string.rep('=', b1_w - 4) .. '\\', 'BaDashTerracotta')
            put_y(bx1,     b1_top + 1, '/' .. string.rep('~', b1_w - 2) .. '\\', 'BaDashTerracotta')
            for y = b1_top + 2, b1_stone_y - 1 do
              put_y(bx1,          y, '|', 'BaDashStucco')
              put_y(bx1 + b1_w - 1, y, '|', 'BaDashPipe')
            end
            draw_shoji_window(canvas, bx1 + 2, b1_top + 2, 7, 3, not lt.bright)
            local e_mid = b1_top + 6
            put_y(bx1, e_mid, '+' .. string.rep('=', b1_w - 2) .. '+', 'BaDashRoof')
            put_y(bx1 + 1, e_mid + 1, lt.lan, 'BaDashLantern')
            put_y(bx1 + 2, e_mid + 1, lt.core, 'BaDashShojiBright')
            put_y(bx1 + b1_w - 4, e_mid + 1, lt.lan, 'BaDashLantern')
            put_y(bx1 + b1_w - 3, e_mid + 1, lt.core, 'BaDashShojiBright')
            local g_h = math.min(4, b1_stone_y - e_mid - 2)
            if g_h >= 2 then
              draw_shoji_window(canvas, bx1 + 2, e_mid + 2, 7, g_h, lt.bright)
            end
            -- Textured ishigaki stone retaining foundation right down to the curved alley (ZERO hollow wall!)
            draw_ishigaki(put_y, bx1, b1_stone_y, b1_w, floor_y - b1_stone_y + 1, false)

            -- Deeper, HIGHER staggered Konoha shop receding into the hillside bend (`bx2 = bx1 + 12`)!
            local bx2 = bx1 + b1_w + 1
            local b2_w = left_space - bx2
            if b2_w >= 8 then
              local b2_top = b1_top - 4 -- staggered higher uphill!
              local b2_stone_y = floor_y - 8 -- higher terraced stone foundation!
              put_y(bx2 + 1, b2_top,     '/' .. string.rep('=', b2_w - 4) .. '\\', 'BaDashRoof')
              put_y(bx2,     b2_top + 1, '/' .. string.rep('~', b2_w - 2) .. '\\', 'BaDashRoof')
              for y = b2_top + 2, b2_stone_y - 1 do
                put_y(bx2,          y, '|', 'BaDashStucco')
                put_y(bx2 + b2_w - 1, y, '|', 'BaDashTimber')
              end
              local w2 = math.min(b2_w - 2, 7)
              if w2 >= 5 then
                draw_shoji_window(canvas, bx2 + 1, b2_top + 2, w2, 3, lt.bright)
                put_y(bx2, b2_top + 6, '+' .. string.rep('=', b2_w - 2) .. '+', 'BaDashTerracotta')
                put_y(bx2 + 1, b2_top + 7, lt.lan, 'BaDashLantern')
                put_y(bx2 + 2, b2_top + 7, lt.core, 'BaDashShojiBright')
                local g2 = math.min(3, b2_stone_y - b2_top - 8)
                if g2 >= 2 then
                  draw_shoji_window(canvas, bx2 + 1, b2_top + 8, w2, g2, not lt.bright)
                end
              end
              -- Tall terraced ishigaki stone retaining wall & curving uphill stone stairs!
              draw_ishigaki(put_y, bx2, b2_stone_y, b2_w, 5, false)
              -- Winding diagonal stone stair steps curving down from the deeper terrace!
              put_y(bx2,     b2_stone_y + 5, '/======\\', 'BaDashStone')
              put_y(bx2 - 1, b2_stone_y + 6, '/=======\\', 'BaDashStoneDim')
              put_y(bx2 - 1, b2_stone_y + 7, '========= ', 'BaDashStone')
            end
          elseif total_bw >= 10 then
            -- Medium alley (`180x50`): single crisp staggered Konoha shop with exposed pipe & ishigaki stone base!
            local b1_top = math.max(7, sy - 6)
            local b1_stone_y = floor_y - 5
            put_y(bx1 + 1, b1_top,     '/' .. string.rep('=', total_bw - 4) .. '\\', 'BaDashTerracotta')
            put_y(bx1,     b1_top + 1, '/' .. string.rep('~', total_bw - 2) .. '\\', 'BaDashTerracotta')
            for y = b1_top + 2, b1_stone_y - 1 do
              put_y(bx1,              y, '|', 'BaDashStucco')
              put_y(bx1 + total_bw - 1, y, '|', 'BaDashPipe')
            end
            local sw2 = math.min(total_bw - 4, 9)
            if sw2 >= 5 then
              draw_shoji_window(canvas, bx1 + 2, b1_top + 2, sw2, 3, not lt.bright)
            end
            local mid_eave = b1_top + 6
            if mid_eave + 3 <= b1_stone_y then
              put_y(bx1, mid_eave, '+' .. string.rep('=', total_bw - 2) .. '+', 'BaDashRoof')
              put_y(bx1 + 1, mid_eave + 1, lt.lan, 'BaDashLantern')
              put_y(bx1 + 2, mid_eave + 1, lt.core, 'BaDashShojiBright')
              local dh = math.min(4, b1_stone_y - mid_eave - 2)
              if dh >= 2 and sw2 >= 5 then
                draw_shoji_window(canvas, bx1 + 2, mid_eave + 2, sw2, dh, lt.bright)
              end
            end
            draw_ishigaki(put_y, bx1, b1_stone_y, total_bw, floor_y - b1_stone_y + 1, false)
          end
        end

        -- 2a. FOREGROUND LEFT: ICONIC ICHIRAKU RAMEN STALL!
        local sign_x = sx + math.floor((sw - 17) / 2)
        put_y(sign_x,      sy,     '+---------------+', 'BaDashFrameAccent')
        put_y(sign_x,      sy + 1, '| ICHIRAKU (@)  |', 'BaDashLantern')
        put_y(sign_x + 2,  sy + 1, 'ICHIRAKU', 'BaDashShojiBright')
        put_y(sign_x + 11, sy + 1, '(@)', 'BaDashDesc')
        put_y(sign_x,      sy + 2, '+---------------+', 'BaDashFrameAccent')

        put_y(sx + 2, sy + 3, '/' .. string.rep('=', sw - 6) .. '\\', 'BaDashRoof')
        put_y(sx + 1, sy + 4, '/' .. string.rep('~', sw - 4) .. '\\', 'BaDashRoof')
        put_y(sx,     sy + 5, '+' .. string.rep('=', sw - 2) .. '+', 'BaDashTimber')

        -- Iconic Ichiraku hanging cream Noren curtains (`R A M E N`)
        local panels = { 'R', 'A', 'M', 'E', 'N' }
        local n_cnt = math.min(5, math.floor((sw - 4) / 5))
        local np_start = sx + math.floor((sw - (n_cnt * 5)) / 2)
        for dy = 6, 8 do
          put_y(sx,          sy + dy, '|', 'BaDashTimber')
          put_y(sx + sw - 1, sy + dy, '|', 'BaDashTimber')
        end
        for i = 1, n_cnt do
          local px = np_start + (i - 1) * 5
          put_y(px,     sy + 6, noren_ch .. ' ' .. panels[i] .. ' ' .. noren_ch, 'BaDashDesc')
          put_y(px + 2, sy + 6, panels[i], 'BaDashLantern')
          put_y(px,     sy + 7, noren_ch .. '---' .. noren_ch, 'BaDashDesc')
          put_y(px,     sy + 8, "'---'", 'BaDashLantern')
        end

        -- Warm glowing Ichiraku kitchen interior: lanterns + steaming stockpot + Chef Teuchi!
        for y = sy + 9, floor_y - 4 do
          put_y(sx,          y, '|', 'BaDashTimber')
          put_y(sx + sw - 1, y, '|', 'BaDashTimber')
        end
        put_y(sx + 1,      sy + 9, lt.lan, 'BaDashLantern')
        put_y(sx + 2,      sy + 9, lt.core, 'BaDashShojiBright')
        put_y(sx + sw - 4, sy + 9, lt.lan, 'BaDashLantern')
        put_y(sx + sw - 3, sy + 9, lt.core, 'BaDashShojiBright')

        -- Teuchi's giant bubbling stockpot (centered cleanly behind the counter beside Naruto!)
        local pot_x = sx + 11
        local pot_y = floor_y - 7
        put_y(pot_x, pot_y - 3, st.s1, 'BaDashMoon')
        put_y(pot_x, pot_y - 2, st.s2, 'BaDashArtDim')
        put_y(pot_x, pot_y - 1, st.s3, 'BaDashMoon')
        put_y(pot_x, pot_y,     '+-----+', 'BaDashFrame')
        put_y(pot_x, pot_y + 1, '| ~~~ |', 'BaDashShojiBright')
        put_y(pot_x, pot_y + 2, '|_____|', 'BaDashFrame')

        -- Chef Teuchi (iconic white headband & apron!) happily serving behind the counter
        local chef_x = sx + sw - 10
        if chef_x > pot_x + 7 then
          put_y(chef_x + 1, pot_y - 2, '.___.', 'BaDashDesc')
          put_y(chef_x,     pot_y - 1, '[=====]', 'BaDashDesc')
          put_y(chef_x + 1, pot_y,     '(^.^)', 'BaDashDesc')
          put_y(chef_x,     pot_y + 1, '/|   |\\', 'BaDashDesc')
          put_y(chef_x,     pot_y + 2, '| [o] |', 'BaDashShoji')
        end

        -- Cedar serving counter, Naruto's steaming ramen bowl & 3 stools!
        put_y(sx, floor_y - 4, '+' .. string.rep('=', sw - 2) .. '+', 'BaDashTimber')
        -- Steaming miso ramen bowl right next to Naruto on the counter + animated chopsticks
        local b_x = sx + 11
        put_y(b_x, floor_y - 5, '\\=(@)=/', 'BaDashLantern')
        put_y(b_x + 2, floor_y - 5, '(@)', 'BaDashShojiBright')
        for y = floor_y - 3, floor_y do
          put_y(sx,          y, '|', 'BaDashTimber')
          put_y(sx + sw - 1, y, '|', 'BaDashTimber')
        end
        local stool_xs = { sx + 4, sx + math.floor(sw / 2) - 1, sx + sw - 9 }
        for _, stx in ipairs(stool_xs) do
          if stx > sx + 1 and stx + 5 < sx + sw - 1 then
            put_y(stx,     floor_y - 2, '[===]', 'BaDashLantern')
            put_y(stx + 1, floor_y - 1, '| |', 'BaDashTimber')
            put_y(stx + 1, floor_y,     '| |', 'BaDashTimber')
          end
        end

        -- NARUTO UZUMAKI sitting on the leftmost stool facing the counter (drawn cleanly in front!):
        -- Spiky blonde hair, Konoha headband + fluttering ribbon, iconic orange jacket + red Uzumaki swirl!
        local nx = sx + 3
        local tail = (noren_ch == '/' or noren_ch == '\\') and '~' or '-'
        put_y(nx + 1, floor_y - 6, '/\\/\\/\\', 'BaDashShojiBright')
        put_y(nx + 1, floor_y - 5, '[====]' .. tail, 'BaDashArtDim')
        put_y(nx + 2, floor_y - 5, '====', 'BaDashMoon')
        put_y(nx,     floor_y - 4, '/==##==\\', 'BaDashHeader')
        put_y(nx + 3, floor_y - 4, '##', 'BaDashFrame')
        put_y(nx,     floor_y - 3, '| [@@] |', 'BaDashHeader')
        put_y(nx + 2, floor_y - 3, '[@@]', 'BaDashLantern')
        put_y(nx,     floor_y - 2, '\\[===]/', 'BaDashHeader')
        put_y(nx + 1, floor_y - 2, '[===]', 'BaDashLantern')
        put_y(nx + 1, floor_y - 1, '/| |\\', 'BaDashHeader')
        put_y(nx + 2, floor_y - 1, '| |', 'BaDashTimber')
        put_y(nx + 1, floor_y,     '_| |_ ', 'BaDashFrame')
        put_y(nx + 2, floor_y,     '| |', 'BaDashTimber')
      end

      -- =========================================================================
      -- 3. RIGHT FLANK: HOKAGE ROCK MONUMENT CLIFF, CRIMSON HOKAGE MANSION DOME,
      --    STAGGERED KONOHA HILLSIDE TERRACES ON TEXTURED ISHIGAKI STONE BASES,
      --    EXPOSED PIPES, ROOFTOP WATER TANK & WINDING STONE STAIRS!
      -- =========================================================================
      if right_space >= 28 and H >= 26 then
        local rx = right_start + 1
        local rw = right_space - 2

        -- 3a. UPPER-RIGHT: MOONLIT HOKAGE ROCK MONUMENT CLIFF (`y = 3..10`)
        local hk_y = 3
        put_y(rx + 4, hk_y,     '/\\' .. string.rep('~', math.max(8, rw - 10)) .. '/\\', 'BaDashStone')
        put_y(rx + 2, hk_y + 1, '/  ' .. string.rep('^', math.max(10, rw - 8)) .. '  \\', 'BaDashStone')
        put_y(rx + 1, hk_y + 2, '/' .. string.rep(':', math.max(12, rw - 4)) .. '\\', 'BaDashStoneDim')
        local faces_w = 29
        local fx = rx + math.max(2, math.floor((rw - faces_w) / 2))
        if fx + faces_w <= W - 1 then
          put_y(fx, hk_y + 2, ' .---.   /\\_/\\   /\\/\\/\\  /\\/\\/\\', 'BaDashStone')
          put_y(fx, hk_y + 3, '|[===]| |\\===|  | === | |\\=== /|', 'BaDashStone')
          put_y(fx, hk_y + 4, '| -.- | | -.- | | -.- | | -.- |', 'BaDashFrameAccent')
          put_y(fx, hk_y + 5, ' \\===/   \\===/   \\=v=/   \\===/ ', 'BaDashStone')
          put_y(fx, hk_y + 6, ' /:::|   /:::|   /:::|   /:::| ', 'BaDashStoneDim')
        else
          local sfx = rx + math.max(2, math.floor((rw - 23) / 2))
          put_y(sfx, hk_y + 3, '[===] [===] [===] [===]', 'BaDashStone')
          put_y(sfx, hk_y + 4, '(-.-) (-.-) (-.-) (-.-)', 'BaDashFrameAccent')
          put_y(sfx, hk_y + 5, '\\---/ \\---/ \\---/ \\---/', 'BaDashStoneDim')
        end
        put_y(rx, hk_y + 7, '/' .. string.rep(':', math.max(10, rw - 2)) .. '\\', 'BaDashStoneDim')

        -- 3b. CRIMSON HOKAGE MANSION DOME + KONOHA WATCHTOWER + FOREST PINES (`y = 10..14`)!
        local hm_y = hk_y + 7
        local hm_x = rx + math.max(2, math.floor(rw * 0.30))
        if hm_x + 22 <= W - 1 then
          put_y(hm_x + 4, hm_y,     '.-------.', 'BaDashLantern')
          put_y(hm_x + 2, hm_y + 1, '/===[@]===\\', 'BaDashLantern')
          put_y(hm_x + 6, hm_y + 1, '[@]', 'BaDashShojiBright')
          put_y(hm_x,     hm_y + 2, '/====:::====\\', 'BaDashLantern')
          put_y(hm_x,     hm_y + 3, '|###|:::|###|', 'BaDashTimber')
          put_y(hm_x + 1, hm_y + 3, '###', 'BaDashShoji')
          put_y(hm_x + 9, hm_y + 3, '###', 'BaDashShoji')
          local wt_x = hm_x + 15
          if wt_x + 5 <= W - 1 then
            put_y(wt_x + 1, hm_y - 1, '/\\', 'BaDashLantern')
            put_y(wt_x,     hm_y,     '[##]', 'BaDashShoji')
            put_y(wt_x,     hm_y + 1, '|::|', 'BaDashStone')
            put_y(wt_x,     hm_y + 2, '|::|', 'BaDashStone')
            put_y(wt_x - 1, hm_y + 3, '@@@@@@', 'BaDashLeaf')
          end
          local pine_w = hm_x - rx - 2
          if pine_w >= 6 then
            put_y(rx + 1, hm_y + 2, (' .@@@@.  .@@@.'):sub(1, pine_w), 'BaDashLeaf')
            put_y(rx + 1, hm_y + 3, ('@@####@@@@###@@'):sub(1, pine_w), 'BaDashLeaf')
          end
        end

        -- 3c. MID-RIGHT: STAGGERED KONOHA HILLSIDE HOUSES ON TEXTURED ISHIGAKI STONE RETAINING WALLS!
        local house_top = hm_y + 5
        local house_bot = floor_y - 8
        if house_bot - house_top >= 11 then
          -- House 1: Higher terrace Konoha shopfront with terracotta roof, exposed side pipe,
          -- compact 2-story body & textured ISHIGAKI stone retaining base (NO hollow 10-row basement!)
          local h1_w = math.min(25, math.max(18, math.floor(rw * 0.54)))
          local h1_x = rx + 1
          local h1_wood_bot = math.min(house_bot - 3, house_top + 13)
          put_y(h1_x + 2, house_top,     '/' .. string.rep('=', h1_w - 6) .. '\\', 'BaDashTerracotta')
          put_y(h1_x + 1, house_top + 1, '/' .. string.rep('~', h1_w - 4) .. '\\', 'BaDashTerracotta')
          put_y(h1_x,     house_top + 2, '+' .. string.rep('=', h1_w - 2) .. '+', 'BaDashTimber')
          for y = house_top + 3, h1_wood_bot do
            put_y(h1_x,            y, '|', 'BaDashStucco')
            put_y(h1_x + 1,        y, string.rep(' ', h1_w - 2), 'BaDashNormal')
            put_y(h1_x + h1_w - 1, y, '|', 'BaDashPipe') -- exposed Konoha vertical pipe!
          end
          put_y(h1_x + h1_w - 1, house_top + 5, '=', 'BaDashPipe')
          local w1_w = math.min(16, h1_w - 6)
          local w1_x = h1_x + math.floor((h1_w - w1_w) / 2)
          draw_shoji_window(canvas, w1_x, house_top + 3, w1_w, 3, lt.bright)
          put_y(w1_x, house_top + 6, '+' .. string.rep('#', w1_w - 2) .. '+', 'BaDashTimber')

          local e1_y = house_top + 7
          put_y(h1_x, e1_y, '+' .. string.rep('=', h1_w - 2) .. '+', 'BaDashRoof')
          put_y(h1_x + 2, e1_y + 1, string.rep('=', h1_w - 4), 'BaDashLeaf')
          put_y(h1_x + 1,        e1_y + 2, lt.lan, 'BaDashLantern')
          put_y(h1_x + 2,        e1_y + 2, lt.core, 'BaDashShojiBright')
          put_y(h1_x + h1_w - 4, e1_y + 2, lt.lan, 'BaDashLantern')
          put_y(h1_x + h1_w - 3, e1_y + 2, lt.core, 'BaDashShojiBright')
          local g1_h = math.min(4, h1_wood_bot - e1_y - 1)
          if g1_h >= 2 then
            draw_shoji_window(canvas, w1_x, e1_y + 2, w1_w, g1_h, not lt.bright)
          end

          -- Textured Japanese ISHIGAKI cut-stone retaining wall supporting House 1 on the hillside!
          local ishi1_h = house_bot - h1_wood_bot
          if ishi1_h >= 2 then
            draw_ishigaki(put_y, h1_x, h1_wood_bot + 1, h1_w, ishi1_h, ishi1_h >= 4)
          else
            put_y(h1_x, house_bot, '+' .. string.rep('=', h1_w - 2) .. '+', 'BaDashStone')
          end

          -- House 2: STAGGERED LOWER Konoha stucco apartment with cylindrical ROOFTOP WATER TANK,
          -- exposed pipe, towering pine in the alley gap & textured ishigaki terrace!
          local h2_x = h1_x + h1_w + 4
          local h2_w = (rx + rw) - h2_x
          if h2_w >= 13 then
            local h2_top = house_top + 4 -- staggered lower on the mountain slope!
            local h2_wood_bot = math.min(house_bot - 3, h2_top + 11)
            -- Tall Konoha pine & curved lantern string tucked in the narrow winding alley between h1 & h2!
            put_y(h1_x + h1_w + 1, h2_top - 2, '.@@.', 'BaDashLeaf')
            put_y(h1_x + h1_w,     h2_top - 1, '@@@@@', 'BaDashLeaf')
            put_y(h1_x + h1_w + 1, h2_top,     '@@@', 'BaDashLeaf')
            put_y(h1_x + h1_w + 2, h2_top + 1, '|', 'BaDashTimber')
            put_y(h1_x + h1_w,     h2_top + 2, '-' .. lt.lan, 'BaDashLantern')
            put_y(h1_x + h1_w + 2, h2_top + 2, lt.core, 'BaDashShojiBright')

            -- Classic Konoha cylindrical rooftop water tank on House 2's flat stucco roof!
            if h2_w >= 14 then
              put_y(h2_x + 3, h2_top - 2, '.====.', 'BaDashPipe')
              put_y(h2_x + 3, h2_top - 1, '|####|', 'BaDashStucco')
            end
            put_y(h2_x, h2_top, '+' .. string.rep('=', h2_w - 2) .. '+', 'BaDashStucco')
            for y = h2_top + 1, h2_wood_bot do
              put_y(h2_x,            y, '|', 'BaDashPipe')
              put_y(h2_x + 1,        y, string.rep(' ', h2_w - 2), 'BaDashNormal')
              put_y(h2_x + h2_w - 1, y, '|', 'BaDashStucco')
            end
            local w2_w = math.min(h2_w - 4, 11)
            if w2_w >= 5 then
              draw_shoji_window(canvas, h2_x + 2, h2_top + 1, w2_w, 3, not lt.bright)
            end
            local e2_y = h2_top + 5
            if e2_y + 2 <= h2_wood_bot then
              put_y(h2_x, e2_y, '+' .. string.rep('=', h2_w - 2) .. '+', 'BaDashTerracotta')
              put_y(h2_x + 1, e2_y + 1, lt.lan, 'BaDashLantern')
              put_y(h2_x + 2, e2_y + 1, lt.core, 'BaDashShojiBright')
              local g2_h = math.min(4, h2_wood_bot - e2_y)
              if g2_h >= 2 and w2_w >= 5 then
                draw_shoji_window(canvas, h2_x + 2, e2_y + 1, w2_w, g2_h, lt.bright)
              end
            end
            -- Textured ishigaki stone terrace under House 2 (shifted lower & right to echo the winding slope!)
            local ishi2_h = house_bot - h2_wood_bot + 1
            if ishi2_h >= 2 then
              draw_ishigaki(put_y, h2_x, h2_wood_bot + 1, h2_w, ishi2_h, false)
            end
          end

          -- Winding curved mountain-village stone stairs descending diagonally from the alley gap between h1 & h2!
          local st_y = house_bot + 1
          if st_y <= floor_y - 6 then
            put_y(h1_x + 3, st_y,     '/========/', 'BaDashStone')
            if st_y + 1 <= floor_y - 6 then
              put_y(h1_x + 1, st_y + 1, '/========/', 'BaDashStoneDim')
            end
          end
        end

        -- 3d. FOREGROUND RIGHT: STEAMING MATCHA TEA CUP + NARUTO'S GIANT RAMEN BOWL + EMPTY BOWL TOWER!
        local bx = right_start + math.max(9, math.floor((right_space - 24) * 0.52))
        if bx + 23 > W - 1 then
          bx = math.max(right_start + 8, W - 25)
        end
        local by = floor_y - 5

        -- Traditional handleless Japanese ceramic yunomi teacup of hot green matcha tea beside the ramen!
        local mx = (bx - 9 >= right_start + 1) and (bx - 9) or (bx - 8)
        if mx >= right_start + 1 and mx + 7 <= bx then
          local m_steam = (st.s1:find('%(') == 2) and ' ( ~' or ' ~ )'
          put_y(mx + 1, floor_y - 4, m_steam, 'BaDashMoon')
          put_y(mx,     floor_y - 3, '.-----.', 'BaDashStone')
          put_y(mx,     floor_y - 2, '|~~~~~|', 'BaDashStone')
          put_y(mx + 1, floor_y - 2, '~~~~~', 'BaDashArt2')
          put_y(mx,     floor_y - 1, '|:::::|', 'BaDashTimber')
          put_y(mx,     floor_y - 1, '|', 'BaDashStone')
          put_y(mx + 6, floor_y - 1, '|', 'BaDashStone')
          put_y(mx + 1, floor_y,     '\'---\'', 'BaDashStoneDim')
        end

        put_y(bx + 2, by - 2, st.s2, 'BaDashMoon')
        put_y(bx + 6, by - 1, '// //', 'BaDashTimber')
        put_y(bx,     by,     '+===========+', 'BaDashLantern')
        put_y(bx + 1, by + 1, '\\ ~ (@) ~ /', 'BaDashShojiBright')
        put_y(bx + 5, by + 1, '(@)', 'BaDashDesc')
        put_y(bx + 2, by + 2, '\\=======/', 'BaDashLantern')
        put_y(bx + 3, by + 3, '\\_____/', 'BaDashLantern')
        put_y(bx + 4, by + 4, '|___|', 'BaDashTimber')
        put_y(bx + 2, by + 5, '=========', 'BaDashFrame')

        local st_x = bx + 15
        if st_x + 9 <= W - 1 then
          put_y(st_x,     floor_y - 5, '\\=======/', 'BaDashLantern')
          put_y(st_x + 1, floor_y - 4, '\\_____/', 'BaDashShoji')
          put_y(st_x,     floor_y - 3, '\\=======/', 'BaDashLantern')
          put_y(st_x + 1, floor_y - 2, '\\_____/', 'BaDashShoji')
          put_y(st_x,     floor_y - 1, '\\=======/', 'BaDashLantern')
          put_y(st_x,     floor_y,     '=========', 'BaDashFrame')
        end
      end

      -- =========================================================================
      -- 4. ORGANIC WINDING MOUNTAIN-VILLAGE COBBLESTONE STREET (`counter_y .. H`)!
      --    (Curves & steps naturally across the hillside instead of straight flat tracks!)
      -- =========================================================================
      local wave_segs = {
        { '====----~~~====', 'BaDashTimber' },
        { '---~~~====----=', 'BaDashStone' },
        { '===----~~~====-', 'BaDashStoneDim' },
      }
      -- Gently undulating stepped stone street curb along `counter_y` (NOT a ruler-straight line!)
      local cx_p = 1
      local seg_i = 0
      while cx_p <= W do
        seg_i = seg_i + 1
        local ws = wave_segs[((seg_i - 1) % #wave_segs) + 1]
        local y_off = (seg_i % 3 == 2) and 1 or 0
        if cx_p <= 34 or cx_p >= right_start + 3 then
          -- Solid warm cedar Ichiraku counter lip directly under the stall & foreground ramen bowls
          put_y(cx_p, counter_y, string.rep('=', math.min(15, W - cx_p + 1)), 'BaDashTimber')
        else
          -- Winding stepped hillside cobblestone road curving through the alley under the menu!
          put_y(cx_p, counter_y + y_off, ws[1], ws[2])
        end
        cx_p = cx_p + 15
      end

      -- Curved diagonal cobblestone blocks & shimmering warm lantern reflections (`counter_y+1 .. H`)
      for rx_c = 2, W - 8, 13 do
        local curve = ((math.floor(rx_c / 13) + v_phase) % 3)
        local cy1 = counter_y + 1 + ((curve == 0) and 0 or 1)
        if cy1 <= H then
          put_y(rx_c, cy1, (curve == 1) and '/===\\' or '[===]', (curve == 2) and 'BaDashStone' or 'BaDashStoneDim')
        end
        if counter_y + 2 <= H and (rx_c % 2 == 0) then
          put_y(rx_c + 6, counter_y + 2, (curve == 0) and '~~~' or ' . ', (curve == 0) and 'BaDashShoji' or 'BaDashFrameGrain')
        end
        if counter_y + 3 <= H then
          local g_ch = (curve == 1) and '\\===/' or ((curve == 2) and '  *  ' or ' --- ')
          local g_hl = (curve == 2) and 'BaDashShoji' or 'BaDashStoneDim'
          put_y(rx_c + 3, counter_y + 3, g_ch, g_hl)
        end
      end

      -- =========================================================================
      -- 5. CENTER: HANGING WOODEN ICHIRAKU "MENU" BOARD (drawn cleanly on top!)
      -- =========================================================================
      if mask then
        draw_central_menu_board(canvas, mask, W, H)
      end
    end,
  },
}
