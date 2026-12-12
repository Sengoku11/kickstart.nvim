-- Full-Canvas Theme: Cowboy Bebop // Alba City Midnight (Mars Noir)
-- One cohesive physical Cowboy Bebop world (Ballad of Fallen Angels + Jupiter Jazz):
--   - Midnight sky: the shattered Earth Moon (left) & crimson Swordfish II banking between the spires (right)
--   - Left skyline: Alba City Gothic Cathedral with glowing stained-glass rose window & Mars tenement roof
--   - Center: open starry night sky with minimalist SESSION // 05 title rule (zero monitor box!)
--   - Right skyline: corner BLUE // JAZZ CLUB with flickering vertical JAZZ neon sign, warm Venetian-blind
--     windows, lit doorway awning & a vintage cast-iron streetlamp
--   - Bottom: continuous full-width rain-slicked midnight avenue reflecting crimson, brass & jazz-blue puddles
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a sleek noir-jazz brass & crimson frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function bebop_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '---===---*'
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
      local hl = ch == '*' and 'BaDashArt4' or (ch == '=' and 'BaDashFrame' or 'BaDashFrameGrain')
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

--- Draw a softly feathered streetlamp warm brass light cone onto the wet noir sidewalk
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param top_y integer
---@param h integer
---@param min_x integer
---@param max_x integer
---@param phase integer
local function draw_lamp_pool(canvas, cx, top_y, h, min_x, max_x, phase)
  for dy = 1, h do
    local y = top_y + dy
    local prog = dy / math.max(1, h)
    local half = 1 + math.floor(dy * 0.55)
    local xl = math.max(min_x, cx - half)
    local xr = math.min(max_x, cx + half)
    for x = xl, xr do
      if x ~= cx then
        local hash = (x * 5 + y * 3 + phase) % 7
        if prog < 0.38 then
          if hash == 0 or hash == 3 then
            canvas:put(x, y, ':', 'BaDashArt3')
          elseif hash == 5 then
            canvas:put(x, y, '.', 'BaDashArt1')
          end
        elseif prog < 0.75 then
          if hash == 1 or hash == 4 then
            canvas:put(x, y, '.', 'BaDashArt1')
          end
        else
          if hash == 2 then
            canvas:put(x, y, "'", 'BaDashFrameGrain')
          end
        end
      end
    end
  end
end

---@type BA.dashboard.Theme
return {
  id = 'cowboy_bebop',
  label = 'ALBA CITY // MARS NOIR',

  -- Smoky Mars noir palette: obsidian midnight, warm brass gold, velvet crimson, terracotta brick & moody jazz-blue
  palette = {
    Normal       = { fg = '#dfd7c8', bg = '#0c0a0f', ctermfg = 253, ctermbg = 233, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#5c5463',                 ctermfg = 241,                cterm16_fg = 'DarkGrey' },
    FrameGrain   = { fg = '#2c2733',                 ctermfg = 236,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#eab64d', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#eab64d', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    HeaderAccent = { fg = '#d93d32', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    Icon         = { fg = '#eab64d',                 ctermfg = 221,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#d93d32', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    Desc         = { fg = '#ece3d3',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#7ba2c7', bold = true,    ctermfg = 110,                cterm16_fg = 'Cyan' },
    Dir          = { fg = '#686070',                 ctermfg = 242,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#dfd7c8',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#968b86',                 ctermfg = 246,                cterm16_fg = 'Grey' },
    Special      = { fg = '#eab64d', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#b56638',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#7ba2c7', bold = true,    ctermfg = 110,                cterm16_fg = 'Cyan' },
    Art3         = { fg = '#eab64d', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#d93d32', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#485970',                 ctermfg = 60,                 cterm16_fg = 'Blue' },
  },

  -- Bold noir-jazz pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashArt2' } },
  },

  subtitle = {
    { '... ', hl = 'BaDashArt4' },
    { "3, 2, 1, let's jam // alba city, mars", hl = 'BaDashTitle' },
    { ' ...', hl = 'BaDashArt4' },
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
    'see you space cowboy...',
    'whatever happens, happens.',
    "you're gonna carry that weight.",
    'do you have a comrade?',
    'easy come, easy go...',
  },

  -- Ambient togglable weather: gentle noir midnight drizzle
  weather = {
    kind = 'rain',
    interval_ms = 240,
    max_particles = 10,
    spawn_chance = 0.28,
    glyphs = { '/', '/', '.' },
    hls = { 'BaDashArtDim', 'BaDashFrameGrain', 'BaDashArt2' },
  },

  -- Outer noir cinema frame anchored near the window borders
  frame = {
    style = 'bebop_noir',
    anchor = 'window',
    top_label = 'COWBOY BEBOP // ALBA CITY',
    bottom_label = 'SEE YOU SPACE COWBOY...',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', ':', '|', '=' }
      return {
        rail_width = 3,
        top = bebop_beam(ctx.width, '=[*]=', '=[*]=', ctx.top_label),
        bottom = bebop_beam(ctx.width, '=[*]=', '=[*]=', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = ch == '=' and 'BaDashArt4' or 'BaDashFrameGrain'
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = ch == '=' and 'BaDashArt4' or 'BaDashFrameGrain'
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- ONE COHESIVE PHYSICAL WORLD: ALBA CITY, MARS AT MIDNIGHT
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Wet pavement puddle shimmer, Swordfish ion trail & cathedral candle glow (~1.2s)
      city = {
        interval_ms = 1200,
        initial_delay_ms = 700,
        states = {
          { wake = '~~~', rose = '(*)', ripple = 1, star = '*' },
          { wake = '---', rose = '(+)', ripple = 2, star = '+' },
          { wake = '=~=', rose = '(*)', ripple = 3, star = '.' },
          { wake = '---', rose = '(o)', ripple = 4, star = '*' },
        },
      },
      -- Realistic smoky noir flicker on the vertical JAZZ neon sign & streetlamp (~4.6s cadence)
      neon = {
        interval_ms = { 4600, 180, 140, 220, 4200 },
        initial_delay_ms = 1900,
        states = {
          { jazz_on = true,  z_on = true,  lamp = '[=]', beam = true },
          { jazz_on = true,  z_on = false, lamp = '[=]', beam = true },
          { jazz_on = false, z_on = false, lamp = '[-]', beam = false },
          { jazz_on = true,  z_on = false, lamp = '[=]', beam = true },
          { jazz_on = true,  z_on = true,  lamp = '[=]', beam = true },
        },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local ct = s.city or { wake = '~~~', rose = '(*)', ripple = 1, star = '*' }
      local ne = s.neon or { jazz_on = true, z_on = true, lamp = '[=]', beam = true }

      local c_x1 = mask and (mask.left - 2) or math.floor(W * 0.28)
      local c_x2 = mask and (mask.right + 2) or math.floor(W * 0.72)
      local c_y1 = mask and (mask.top - 1) or 4
      local left_space = c_x1 - 1
      local right_start = c_x2 + 1
      local right_space = W - right_start + 1

      local street_y = H - 3
      local full_scene = (left_space >= 30 and right_space >= 30 and H >= 28)

      -- =========================================================================
      -- 1. MIDNIGHT MARTIAN SKY (stars high in the night sky, fading out into city haze!)
      -- =========================================================================
      local star_bot = full_scene and math.max(12, street_y - 12) or H
      for y = 2, star_bot do
        for x = 2, W - 1 do
          local h = (x * 41 + y * 97 + x * y * 5) % 139
          if h == 0 then
            canvas:put(x, y, '*', 'BaDashDesc')
          elseif h == 23 then
            canvas:put(x, y, '.', 'BaDashFooter')
          elseif h == 61 then
            canvas:put(x, y, '.', 'BaDashFrameGrain')
          elseif h == 107 then
            canvas:put(x, y, ct.star, 'BaDashArt2')
          end
        end
      end

      -- Minimalist open noir episode header above the unboxed menu (ZERO monitor!)
      if mask and c_y1 >= 2 and (c_x2 - c_x1) >= 44 then
        local bw = c_x2 - c_x1 + 1
        local tag = ' SESSION // 05 : BALLAD OF FALLEN ANGELS '
        if #tag + 6 <= bw then
          local pad_l = math.floor((bw - #tag - 4) / 2)
          local pad_r = bw - #tag - 4 - pad_l
          canvas:put(c_x1, c_y1 - 1, string.rep('-', pad_l), 'BaDashFrameGrain', true)
          canvas:put(c_x1 + pad_l, c_y1 - 1, '=[', 'BaDashArt4', true)
          canvas:put(c_x1 + pad_l + 2, c_y1 - 1, tag, 'BaDashFrameAccent', true)
          canvas:put(c_x1 + pad_l + 2 + #tag, c_y1 - 1, ']=', 'BaDashArt4', true)
          canvas:put(c_x1 + pad_l + 4 + #tag, c_y1 - 1, string.rep('-', pad_r), 'BaDashFrameGrain', true)
        end
      end

      if full_scene then
        -- =========================================================================
        -- 2. UPPER-LEFT SKY: THE SHATTERED EARTH MOON (Cowboy Bebop's signature sky!)
        -- =========================================================================
        local mx = 5
        local my = 3
        if left_space >= 28 then
          canvas:put(mx + 2, my,     ' .----.     ', 'BaDashNormal', true)
          canvas:put(mx,     my + 1, ' .\'  o  \\  .  ', 'BaDashNormal', true)
          canvas:put(mx,     my + 2, '/  .    / \\  \'', 'BaDashNormal', true)
          canvas:put(mx,     my + 3, '| o    |  o . ', 'BaDashNormal', true)
          canvas:put(mx,     my + 4, '\\     _\\   \'  ', 'BaDashNormal', true)
          canvas:put(mx + 1, my + 5, ' \'---\'  `  . ', 'BaDashNormal', true)

          canvas:put(mx + 3, my,     '.----.', 'BaDashDesc', true)
          canvas:put(mx + 1, my + 1, '.\'  o  \\', 'BaDashDesc', true)
          canvas:put(mx + 5, my + 1, 'o', 'BaDashFooter', true)
          canvas:put(mx + 11, my + 1, '.', 'BaDashArt3', true)
          canvas:put(mx,     my + 2, '/  .    /', 'BaDashDesc', true)
          canvas:put(mx + 10, my + 2, '\\  \'', 'BaDashFooter', true)
          canvas:put(mx,     my + 3, '| o    |', 'BaDashDesc', true)
          canvas:put(mx + 2, my + 3, 'o', 'BaDashFooter', true)
          canvas:put(mx + 10, my + 3, 'o .', 'BaDashFooter', true)
          canvas:put(mx,     my + 4, '\\     _\\', 'BaDashFooter', true)
          canvas:put(mx + 11, my + 4, '\'', 'BaDashFrameGrain', true)
          canvas:put(mx + 2, my + 5, '\'---\'', 'BaDashFooter', true)
          canvas:put(mx + 9, my + 5, '`  .', 'BaDashFrameGrain', true)
        end

        -- =========================================================================
        -- 3. UPPER-RIGHT SKY: CRIMSON SWORDFISH II BANKING ABOVE THE CITY SPIRES!
        -- =========================================================================
        local sf_x = right_start + math.max(1, math.floor((right_space - 35) / 2))
        local sf_y = 3
        if sf_x + 34 <= W and sf_y + 9 < 15 then
          canvas:put(sf_x + 15, sf_y,     '      ', 'BaDashNormal', true)
          canvas:put(sf_x + 15, sf_y + 1, '       ', 'BaDashNormal', true)
          canvas:put(sf_x + 10, sf_y + 2, '                    ', 'BaDashNormal', true)
          canvas:put(sf_x + 4,  sf_y + 3, '                              ', 'BaDashNormal', true)
          canvas:put(sf_x,      sf_y + 4, '                                   ', 'BaDashNormal', true)
          canvas:put(sf_x + 4,  sf_y + 5, '                              ', 'BaDashNormal', true)
          canvas:put(sf_x + 6,  sf_y + 6, '                 ', 'BaDashNormal', true)
          canvas:put(sf_x + 15, sf_y + 7, '       ', 'BaDashNormal', true)
          canvas:put(sf_x + 14, sf_y + 8, '       ', 'BaDashNormal', true)

          -- Tall swept upper wing + bubble canopy + rear engine housing (flying LEFT across the sky!)
          canvas:put(sf_x + 18, sf_y,     '|\\', 'BaDashArt4', true)
          canvas:put(sf_x + 18, sf_y + 1, '| \\', 'BaDashArt4', true)
          canvas:put(sf_x + 11, sf_y + 2, '.---.', 'BaDashArt2', true)
          canvas:put(sf_x + 18, sf_y + 2, '|  \\', 'BaDashArt4', true)
          canvas:put(sf_x + 23, sf_y + 2, '____', 'BaDashFooter', true)

          canvas:put(sf_x + 6,  sf_y + 3, '____/:::::\\=+===|    |==', 'BaDashArt4', true)
          canvas:put(sf_x + 10, sf_y + 3, '/:::::\\', 'BaDashArt2', true)
          canvas:put(sf_x + 22, sf_y + 3, '|    |', 'BaDashFooter', true)
          canvas:put(sf_x + 30, sf_y + 3, ct.wake, 'BaDashArt2', true)

          canvas:put(sf_x,      sf_y + 4, '<=========\\:::::/=====| () |=', 'BaDashArt4', true)
          canvas:put(sf_x,      sf_y + 4, '<=', 'BaDashArt3', true)
          canvas:put(sf_x + 10, sf_y + 4, '\\:::::/', 'BaDashArt2', true)
          canvas:put(sf_x + 22, sf_y + 4, '| () |', 'BaDashFooter', true)
          canvas:put(sf_x + 24, sf_y + 4, '()', 'BaDashArt2', true)
          canvas:put(sf_x + 29, sf_y + 4, '=---.', 'BaDashArt2', true)

          canvas:put(sf_x + 5,  sf_y + 5, '\'---===---===+===|____|==', 'BaDashArt4', true)
          canvas:put(sf_x + 5,  sf_y + 5, '\'---===', 'BaDashFooter', true)
          canvas:put(sf_x + 22, sf_y + 5, '|____|', 'BaDashFooter', true)
          canvas:put(sf_x + 30, sf_y + 5, ct.wake, 'BaDashArt2', true)

          canvas:put(sf_x + 6,  sf_y + 6, '\'---===\\', 'BaDashFooter', true)
          canvas:put(sf_x + 17, sf_y + 6, '/  /', 'BaDashArt4', true)
          canvas:put(sf_x + 16, sf_y + 7, '/  /', 'BaDashArt4', true)
          canvas:put(sf_x + 15, sf_y + 8, '|__/', 'BaDashArt4', true)
        end

        -- =========================================================================
        -- 4. LEFT SKYLINE: ALBA CITY GOTHIC CATHEDRAL (Ballad of Fallen Angels)
        --    + ADJACENT GRITTY MARS TENEMENT BUILDING (grounded on `street_y`)!
        -- =========================================================================
        local cat_x = 2
        local cat_w = 23
        local cat_roof = street_y - 17 -- y = 19 on 156x44; spire peaks around y = 11!
        if cat_roof >= 15 and cat_x + cat_w < left_space - 2 then
          -- Clear stars behind the cathedral spire & body
          for y = cat_roof, street_y - 1 do
            canvas:put(cat_x, y, string.rep(' ', cat_w), 'BaDashNormal', true)
          end
          -- Pointed gothic central needle steeple + twin side pinnacles
          local scx = cat_x + math.floor(cat_w / 2)
          canvas:put(scx,     cat_roof - 8, '+', 'BaDashArt3', true)
          canvas:put(scx,     cat_roof - 7, '|', 'BaDashFrame', true)
          canvas:put(scx - 1, cat_roof - 6, '/|\\', 'BaDashFrame', true)
          canvas:put(scx - 2, cat_roof - 5, '/ | \\', 'BaDashFrame', true)
          canvas:put(scx - 3, cat_roof - 4, '/  |  \\', 'BaDashFrame', true)
          canvas:put(scx - 4, cat_roof - 3, '/___|___\\', 'BaDashFrame', true)
          canvas:put(scx - 5, cat_roof - 2, '/  |===|  \\', 'BaDashFrame', true)
          canvas:put(scx - 6, cat_roof - 1, '/   |   |   \\', 'BaDashFrame', true)

          -- Twin left & right gothic corner pinnacles
          canvas:put(cat_x + 1, cat_roof - 3, '^', 'BaDashFrame', true)
          canvas:put(cat_x,     cat_roof - 2, '/|\\', 'BaDashFrame', true)
          canvas:put(cat_x,     cat_roof - 1, '| |', 'BaDashFrame', true)
          canvas:put(cat_x + cat_w - 2, cat_roof - 3, '^', 'BaDashFrame', true)
          canvas:put(cat_x + cat_w - 3, cat_roof - 2, '/|\\', 'BaDashFrame', true)
          canvas:put(cat_x + cat_w - 3, cat_roof - 1, '| |', 'BaDashFrame', true)

          -- Cathedral stone cornice & buttressed outer walls
          canvas:put(cat_x, cat_roof, '+' .. string.rep('=', cat_w - 2) .. '+', 'BaDashFrame', true)
          for y = cat_roof + 1, street_y - 1 do
            canvas:put(cat_x,             y, '|', 'BaDashFrame', true)
            canvas:put(cat_x + 2,         y, '|', 'BaDashFrameGrain', true)
            canvas:put(cat_x + cat_w - 3, y, '|', 'BaDashFrameGrain', true)
            canvas:put(cat_x + cat_w - 1, y, '|', 'BaDashFrame', true)
          end

          -- ICONIC GLOWING STAINED-GLASS ROSE WINDOW (crimson velvet, brass gold & sapphire!)
          local ry = cat_roof + 2
          canvas:put(scx - 5, ry,     '  .-----.  ', 'BaDashFrame', true)
          canvas:put(scx - 5, ry + 1, '.\' \\ | / \'.', 'BaDashArt4', true)
          canvas:put(scx,     ry + 1, '|', 'BaDashArt3', true)
          canvas:put(scx - 5, ry + 2, '| --' .. ct.rose .. '-- |', 'BaDashArt4', true)
          canvas:put(scx - 1, ry + 2, ct.rose, 'BaDashArt3', true)
          canvas:put(scx - 3, ry + 2, '--', 'BaDashArt2', true)
          canvas:put(scx + 2, ry + 2, '--', 'BaDashArt2', true)
          canvas:put(scx - 5, ry + 3, '\'. / | \\ .\'', 'BaDashArt4', true)
          canvas:put(scx,     ry + 3, '|', 'BaDashArt3', true)
          canvas:put(scx - 5, ry + 4, '  \'-----\'  ', 'BaDashFrame', true)

          -- Stone mid-ledge + tall arched gothic lancet windows + grand cathedral entrance!
          canvas:put(cat_x + 1, cat_roof + 8, string.rep('-', cat_w - 2), 'BaDashFrameGrain', true)
          -- Side arched lancet windows glowing softly warm amber
          for _, wx in ipairs { cat_x + 4, cat_x + cat_w - 7 } do
            canvas:put(wx, cat_roof + 10, '/\\', 'BaDashArt1', true)
            canvas:put(wx, cat_roof + 11, '||', 'BaDashArt3', true)
            canvas:put(wx, cat_roof + 12, '||', 'BaDashArt1', true)
            canvas:put(wx, cat_roof + 13, '==', 'BaDashFrame', true)
          end
          -- Arched cathedral doorway resting on the wet midnight street!
          local dy = street_y - 5
          canvas:put(scx - 3, dy,     '.-----.', 'BaDashFrame', true)
          canvas:put(scx - 3, dy + 1, '|  :  |', 'BaDashArt1', true)
          canvas:put(scx - 3, dy + 2, '|  :  |', 'BaDashArt1', true)
          canvas:put(scx - 3, dy + 3, '|  :  |', 'BaDashArt3', true)
          canvas:put(scx - 3, dy + 4, '|=====|', 'BaDashFrame', true)
          canvas:put(scx - 3, dy + 1, '|', 'BaDashFrame', true)
          canvas:put(scx + 3, dy + 1, '|', 'BaDashFrame', true)
          canvas:put(scx - 3, dy + 2, '|', 'BaDashFrame', true)
          canvas:put(scx + 3, dy + 2, '|', 'BaDashFrame', true)
          canvas:put(scx - 3, dy + 3, '|', 'BaDashFrame', true)
          canvas:put(scx + 3, dy + 3, '|', 'BaDashFrame', true)
        end

        -- Adjacent Mars tenement building tucked right beside the Cathedral (`x = 25 .. left_space - 2`)
        local tn_x = cat_x + cat_w
        local tn_w = math.min(13, left_space - tn_x - 1)
        local tn_roof = street_y - 13
        if tn_w >= 9 and tn_roof >= 18 then
          for y = tn_roof, street_y - 1 do
            canvas:put(tn_x, y, string.rep(' ', tn_w), 'BaDashNormal', true)
          end
          -- Rooftop water tank & radio antenna
          canvas:put(tn_x + 2, tn_roof - 3, '+---+', 'BaDashFrameGrain', true)
          canvas:put(tn_x + 2, tn_roof - 2, '|===|', 'BaDashFrameGrain', true)
          canvas:put(tn_x + 3, tn_roof - 1, '| |', 'BaDashFrameGrain', true)
          canvas:put(tn_x + tn_w - 3, tn_roof - 2, '_|_', 'BaDashFrameGrain', true)
          canvas:put(tn_x + tn_w - 2, tn_roof - 1, '|', 'BaDashFrameGrain', true)

          canvas:put(tn_x, tn_roof, string.rep('-', tn_w - 1) .. '+', 'BaDashFrame', true)
          for y = tn_roof + 1, street_y - 1 do
            canvas:put(tn_x + tn_w - 1, y, '|', 'BaDashFrame', true)
          end
          -- Sparse warm Venetian-blind lit apartment windows
          canvas:put(tn_x + 2, tn_roof + 2, '[===]', 'BaDashArt1', true)
          canvas:put(tn_x + 2, tn_roof + 5, '[   ]', 'BaDashFrameGrain', true)
          canvas:put(tn_x + 2, tn_roof + 8, '[===]', 'BaDashArt3', true)
          canvas:put(tn_x + 2, street_y - 2, '+---+', 'BaDashFrameGrain', true)
          canvas:put(tn_x + 2, street_y - 1, '| . |', 'BaDashFrameGrain', true)
        end

        -- =========================================================================
        -- 5. RIGHT SKYLINE: CORNER "BLUE // JAZZ CLUB" + VERTICAL JAZZ NEON SIGN
        --    + WARM VENETIAN-BLIND WINDOWS + CAST-IRON STREETLAMP!
        -- =========================================================================
        local jc_x = math.max(right_start + 10, W - 27)
        local jc_w = W - jc_x + 1
        local jc_roof = street_y - 18 -- y = 18 on 156x44 (cleanly below Swordfish II!)
        if jc_w >= 22 and jc_roof >= 15 then
          -- Clear stars behind the Jazz Club building & roofline margin
          for y = jc_roof - 2, street_y - 1 do
            canvas:put(jc_x - 1, y, string.rep(' ', jc_w + 1), 'BaDashNormal', true)
          end
          -- Rooftop exhaust vent & brick cornice
          canvas:put(jc_x + 4, jc_roof - 2, '+----+', 'BaDashFrameGrain', true)
          canvas:put(jc_x + 4, jc_roof - 1, '| == |', 'BaDashFrameGrain', true)
          canvas:put(jc_x + jc_w - 7, jc_roof - 2, '_|_', 'BaDashFrameGrain', true)
          canvas:put(jc_x + jc_w - 6, jc_roof - 1, '|', 'BaDashFrameGrain', true)

          canvas:put(jc_x, jc_roof, '+' .. string.rep('=', jc_w - 1), 'BaDashFrame', true)
          for y = jc_roof + 1, street_y - 1 do
            canvas:put(jc_x, y, '|', 'BaDashFrame', true)
          end

          -- UPPER-STORY NOIR WINDOWS WITH WARM VENETIAN BLINDS!
          local w1x = jc_x + 3
          local w2x = jc_x + 13
          -- Window 1 (lit warm amber Venetian blinds)
          canvas:put(w1x, jc_roof + 2, '+-----+', 'BaDashFrame', true)
          canvas:put(w1x, jc_roof + 3, '|=====|', 'BaDashArt3', true)
          canvas:put(w1x, jc_roof + 4, '|-----|', 'BaDashArt1', true)
          canvas:put(w1x, jc_roof + 5, '+-----+', 'BaDashFrame', true)
          canvas:put(w1x, jc_roof + 3, '|', 'BaDashFrame', true)
          canvas:put(w1x + 6, jc_roof + 3, '|', 'BaDashFrame', true)
          canvas:put(w1x, jc_roof + 4, '|', 'BaDashFrame', true)
          canvas:put(w1x + 6, jc_roof + 4, '|', 'BaDashFrame', true)
          -- Window 2 (quiet smoky jazz-blue upstairs room)
          if w2x + 7 <= W then
            canvas:put(w2x, jc_roof + 2, '+-----+', 'BaDashFrame', true)
            canvas:put(w2x, jc_roof + 3, '|-----|', 'BaDashArtDim', true)
            canvas:put(w2x, jc_roof + 4, '|     |', 'BaDashFrameGrain', true)
            canvas:put(w2x, jc_roof + 5, '+-----+', 'BaDashFrame', true)
            canvas:put(w2x, jc_roof + 3, '|', 'BaDashFrame', true)
            canvas:put(w2x + 6, jc_roof + 3, '|', 'BaDashFrame', true)
          end

          -- Architectural brick belt-course separating upstairs from the Jazz Club storefront
          canvas:put(jc_x + 1, jc_roof + 7, string.rep('-', jc_w - 1), 'BaDashFrameGrain', true)

          -- VERTICAL GLOWING "J A Z Z" NEON SIGN hanging off the left facade over the sidewalk!
          local nx = jc_x - 6
          local ny = jc_roof + 1
          if nx >= right_start + 2 then
            local box_hl = ne.jazz_on and 'BaDashArt4' or 'BaDashFrameGrain'
            local ltr_hl = ne.jazz_on and 'BaDashArt3' or 'BaDashFrameGrain'
            local z_hl = ne.z_on and 'BaDashArt3' or 'BaDashFrameGrain'
            canvas:put(nx, ny,     '+---+', box_hl, true)
            canvas:put(nx, ny + 1, '| J |--', box_hl, true)
            canvas:put(nx + 2, ny + 1, 'J', ltr_hl, true)
            canvas:put(nx + 5, ny + 1, '--', 'BaDashFrame', true)
            canvas:put(nx, ny + 2, '| A |', box_hl, true)
            canvas:put(nx + 2, ny + 2, 'A', ltr_hl, true)
            canvas:put(nx, ny + 3, '| Z |--', box_hl, true)
            canvas:put(nx + 2, ny + 3, 'Z', ltr_hl, true)
            canvas:put(nx + 5, ny + 3, '--', 'BaDashFrame', true)
            canvas:put(nx, ny + 4, '| Z |', box_hl, true)
            canvas:put(nx + 2, ny + 4, 'Z', z_hl, true)
            canvas:put(nx, ny + 5, '+---+', box_hl, true)
          end

          -- GROUND-FLOOR "CLUB BLUE" AWNING & WARM LIT JAZZ CLUB ENTRANCE!
          local aw_y = street_y - 8
          local aw_w = jc_w - 1
          canvas:put(jc_x, aw_y,     '/' .. string.rep('=', aw_w - 2) .. '\\', 'BaDashArt4', true)
          canvas:put(jc_x, aw_y + 1, '|' .. string.rep('-', aw_w - 2) .. '|', 'BaDashArt1', true)
          local club_lbl = ' CLUB BLUE // JAZZ '
          if #club_lbl <= aw_w - 2 then
            local lx = jc_x + math.floor((aw_w - #club_lbl) / 2)
            canvas:put(lx, aw_y, club_lbl, 'BaDashArt2', true)
            canvas:put(lx + 14, aw_y, 'JAZZ', 'BaDashArt3', true)
          end
          -- Warm glowing Jazz Club doorway + wide lit jazz-bar window
          local dr_x = jc_x + 3
          canvas:put(dr_x, aw_y + 3, '.-----.', 'BaDashFrame', true)
          canvas:put(dr_x, aw_y + 4, '| ::: |', 'BaDashArt3', true)
          canvas:put(dr_x, aw_y + 5, '| ::: |', 'BaDashArt1', true)
          canvas:put(dr_x, aw_y + 6, '|  o  |', 'BaDashArt3', true)
          canvas:put(dr_x, aw_y + 7, '|=====|', 'BaDashFrame', true)
          for dy = 4, 6 do
            canvas:put(dr_x, aw_y + dy, '|', 'BaDashFrame', true)
            canvas:put(dr_x + 6, aw_y + dy, '|', 'BaDashFrame', true)
          end
          -- Wide warm-lit Jazz Club parlor window beside the door
          local pw_x = jc_x + 12
          local pw_w = math.min(11, W - pw_x - 1)
          if pw_w >= 8 then
            canvas:put(pw_x, aw_y + 3, '+' .. string.rep('-', pw_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(pw_x, aw_y + 4, '|' .. string.rep(':', pw_w - 2) .. '|', 'BaDashArt1', true)
            canvas:put(pw_x, aw_y + 5, '|' .. string.rep(' ', pw_w - 2) .. '|', 'BaDashNormal', true)
            canvas:put(pw_x, aw_y + 6, '+' .. string.rep('-', pw_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(pw_x + 3, aw_y + 5, 'LIVE', 'BaDashArt4', true)
            canvas:put(pw_x, aw_y + 4, '|', 'BaDashFrame', true)
            canvas:put(pw_x + pw_w - 1, aw_y + 4, '|', 'BaDashFrame', true)
            canvas:put(pw_x, aw_y + 5, '|', 'BaDashFrame', true)
            canvas:put(pw_x + pw_w - 1, aw_y + 5, '|', 'BaDashFrame', true)
          end

          -- VINTAGE CAST-IRON STREETLAMP on the sidewalk curb beside Club Blue!
          local lx = jc_x - 5
          local ly = street_y - 9
          if lx >= right_start + 2 then
            canvas:put(lx - 1, ly,     '/=\\', 'BaDashFrame', true)
            canvas:put(lx - 1, ly + 1, ne.lamp, ne.beam and 'BaDashArt3' or 'BaDashFrameGrain', true)
            for y = ly + 2, street_y - 2 do
              canvas:put(lx, y, '|', 'BaDashFrame', true)
            end
            canvas:put(lx - 1, street_y - 1, '_|_', 'BaDashFrame', true)
            if ne.beam then
              draw_lamp_pool(canvas, lx, ly + 1, 7, right_start + 1, jc_x - 1, ct.ripple)
            end
          end
        end

        -- =========================================================================
        -- 6. FULL-WIDTH RAIN-SLICKED MIDNIGHT AVENUE (`street_y .. H`)
        --    Soft crimson, warm brass & smoky jazz-blue puddle reflections!
        -- =========================================================================
        canvas:put(1, street_y, string.rep('=', W), 'BaDashFrameGrain', true)
        for y = street_y + 1, H do
          canvas:put(1, y, string.rep(' ', W), 'BaDashNormal', true)
          for x = 2, W - 1 do
            local h = (x * 7 + y * 13 + ct.ripple * 3) % 11
            if x >= 6 and x <= 23 then
              -- Crimson & brass reflection of the Gothic Cathedral rose window & doorway!
              if h == 0 or h == 4 then
                canvas:put(x, y, '~', 'BaDashArt4', true)
              elseif h == 2 or h == 7 then
                canvas:put(x, y, '-', 'BaDashArt1', true)
              elseif h == 9 and x >= 11 and x <= 17 then
                canvas:put(x, y, '=', 'BaDashArt3', true)
              end
            elseif x >= jc_x - 8 and x <= W - 2 then
              -- Warm brass streetlamp, crimson JAZZ neon & jazz-blue Club Blue reflections!
              if x <= jc_x - 1 and ne.beam then
                if h == 0 or h == 3 or h == 6 then
                  canvas:put(x, y, (h == 3) and '=' or '~', 'BaDashArt3', true)
                elseif h == 8 then
                  canvas:put(x, y, '-', 'BaDashArt1', true)
                end
              elseif x >= jc_x + 2 and x <= jc_x + 11 then
                if h == 1 or h == 5 then
                  canvas:put(x, y, '~', 'BaDashArt3', true)
                elseif h == 8 then
                  canvas:put(x, y, '-', 'BaDashArt2', true)
                end
              else
                if h == 2 or h == 6 then
                  canvas:put(x, y, '-', 'BaDashArt4', true)
                elseif h == 9 then
                  canvas:put(x, y, '.', 'BaDashArt1', true)
                end
              end
            else
              -- Quiet dark wet midnight avenue across the center
              if h == 0 then
                canvas:put(x, y, '-', 'BaDashFrameGrain', true)
              elseif h == 5 and (x + y) % 3 == 0 then
                canvas:put(x, y, '.', 'BaDashArtDim', true)
              end
            end
          end
        end
      end
    end,
  },
}
