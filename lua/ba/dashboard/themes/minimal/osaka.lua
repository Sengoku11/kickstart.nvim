-- Osaka Earthy Cedar & Tea House dashboard theme
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required)

local ART_WIDTH = 40

--- Build a horizontal textured cedar plank beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function wood_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local grain = '===~===---'
  ---@param n integer
  ---@param offset integer
  ---@return BA.dashboard.Segment[]
  local function plank_fill(n, offset)
    local segs = {}
    local buf = {}
    local cur_hl = nil
    for i = 1, n do
      local idx = ((i - 1 + offset) % #grain) + 1
      local ch = grain:sub(idx, idx)
      local hl = (ch == '~' or ch == '-') and 'BaDashFrameGrain' or 'BaDashFrame'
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
    { left_cap, hl = 'BaDashFrameAccent' },
  }

  if label and #label > 0 and #label + 4 <= inner then
    local plaque = '[ ' .. label .. ' ]'
    local rem = inner - #plaque
    local left_n = math.floor(rem / 2)
    local right_n = rem - left_n
    vim.list_extend(out, plank_fill(left_n, 0))
    out[#out + 1] = { plaque, hl = 'BaDashFrameAccent' }
    vim.list_extend(out, plank_fill(right_n, left_n))
  else
    vim.list_extend(out, plank_fill(inner, 0))
  end

  out[#out + 1] = { right_cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Build one frame of the 40-col Osaka Tea House & Bamboo Garden scene
---@param opts { bamboo_top: string, star: string, steam_hi: string, steam_lo: string, lantern: string, water1: string, water2: string }
---@return BA.dashboard.Segment[][]
local function make_tea_frame(opts)
  local B = 'BaDashFrame'
  local G = 'BaDashFrameGrain'
  local A = 'BaDashFrameAccent'
  local W = 'BaDashArt1' -- warm cedar wood
  local M = 'BaDashArt2' -- moss / bamboo olive
  local L = 'BaDashArt3' -- warm lantern / moon gold
  local R = 'BaDashArt4' -- terracotta roof
  local D = 'BaDashArtDim' -- steam & water mist
  local C = 'BaDashDesc' -- ceramic cup cream

  return {
    -- 1: top wooden window frame (40)
    {
      { '+---', hl = B },
      { '~', hl = G },
      { '---===---', hl = B },
      { '[ tea room ]', hl = A },
      { '---===---', hl = B },
      { '~', hl = G },
      { '---+', hl = B },
    },
    -- 2: air (40)
    { { '|', hl = B }, { string.rep(' ', 38), hl = 'BaDashNormal' }, { '|', hl = B } },
    -- 3: bamboo crown + moon top (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { opts.bamboo_top, hl = M },
      { '          ', hl = 'BaDashNormal' },
      { '.-.', hl = L },
      { '                   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 4: bamboo + moon mid + star (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '          ', hl = 'BaDashNormal' },
      { '(   )', hl = L },
      { '        ', hl = 'BaDashNormal' },
      { opts.star, hl = L },
      { '         ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 5: bamboo leaf + moon base (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '\\|', hl = M },
      { '           ', hl = 'BaDashNormal' },
      { "'-'", hl = L },
      { '                   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 6: pagoda finial + faint wisp (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '        ', hl = 'BaDashNormal' },
      { '_.-^-._', hl = R },
      { '          ', hl = 'BaDashNormal' },
      { '.', hl = D },
      { '       ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 7: upper roof (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|/', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '/=======\\', hl = R },
      { '                 ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 8: wide eaves + upper steam (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '/=========\\', hl = R },
      { '      ', hl = 'BaDashNormal' },
      { opts.steam_hi, hl = D },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 9: shoji walls + lower steam (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '\\|', hl = M },
      { '       ', hl = 'BaDashNormal' },
      { '|  ___  |', hl = W },
      { '        ', hl = 'BaDashNormal' },
      { opts.steam_lo, hl = D },
      { '      ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 10: doorway + cup rim (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '       ', hl = 'BaDashNormal' },
      { '| |   | |', hl = W },
      { '      ', hl = 'BaDashNormal' },
      { '.-----.', hl = C },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 11: glowing lantern + cup body (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|/', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '| | ', hl = W },
      { opts.lantern, hl = L },
      { ' | |', hl = W },
      { '      ', hl = 'BaDashNormal' },
      { '|     |\\', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 12: tea house veranda + matcha surface (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '_|_|___|_|_', hl = W },
      { '     ', hl = 'BaDashNormal' },
      { '| ', hl = C },
      { '~~~', hl = M },
      { ' | |', hl = C },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 13: cedar steps + cup lower (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '\\|', hl = M },
      { '     ', hl = 'BaDashNormal' },
      { '/===========\\', hl = W },
      { '    ', hl = 'BaDashNormal' },
      { '|     |/', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 14: cup base (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '                      ', hl = 'BaDashNormal' },
      { "'-----'", hl = C },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 15: pond ripples + cedar tray top (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|/', hl = M },
      { '    ', hl = 'BaDashNormal' },
      { opts.water1, hl = D },
      { '   ', hl = 'BaDashNormal' },
      { '=========', hl = W },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 16: pond ripples + cedar tray base (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { opts.water2, hl = D },
      { '     ', hl = 'BaDashNormal' },
      { '/', hl = W },
      { '~~~~~~~~~', hl = G },
      { '\\', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 17: air (40)
    { { '|', hl = B }, { string.rep(' ', 38), hl = 'BaDashNormal' }, { '|', hl = B } },
    -- 18: moss garden floor (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '.,,..,,,..,,,..,..,,,..,,,..,,..,,,.', hl = M },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 19: bottom wooden window frame (40)
    {
      { '+---', hl = B },
      { '~', hl = G },
      { '---===-----', hl = B },
      { '[ osaka ]', hl = A },
      { '----===---', hl = B },
      { '~', hl = G },
      { '---+', hl = B },
    },
  }
end

---@type BA.dashboard.Theme
return {
  id = 'osaka',
  label = 'OSAKA // CEDAR',

  -- Solarized Osaka earthy tones with 256-color and 16-color terminal fallbacks
  palette = {
    Normal      = { fg = '#93a1a1', bg = '#001e26', ctermfg = 247, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame       = { fg = '#a86b38',                 ctermfg = 130,                cterm16_fg = 'DarkYellow' },
    FrameGrain  = { fg = '#6e4524',                 ctermfg = 94,                 cterm16_fg = 'DarkGrey' },
    FrameAccent = { fg = '#d4a024', bold = true,    ctermfg = 178,                cterm16_fg = 'Yellow' },
    Header      = { fg = '#d9a441', bold = true,    ctermfg = 179,                cterm16_fg = 'Yellow' },
    HeaderAccent= { fg = '#cb4b16',                 ctermfg = 166,                cterm16_fg = 'Red' },
    Icon        = { fg = '#859900',                 ctermfg = 106,                cterm16_fg = 'Green' },
    Key         = { fg = '#cb4b16', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    Desc        = { fg = '#eee8d5',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title       = { fg = '#2aa198', bold = true,    ctermfg = 37,                 cterm16_fg = 'Cyan' },
    Dir         = { fg = '#586e75',                 ctermfg = 242,                cterm16_fg = 'DarkGrey' },
    File        = { fg = '#d6cfc0',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer      = { fg = '#839496',                 ctermfg = 245,                cterm16_fg = 'Grey' },
    Special     = { fg = '#b58900', bold = true,    ctermfg = 136,                cterm16_fg = 'Yellow' },
    Art1        = { fg = '#b5763a',                 ctermfg = 130,                cterm16_fg = 'DarkYellow' },
    Art2        = { fg = '#859900',                 ctermfg = 106,                cterm16_fg = 'Green' },
    Art3        = { fg = '#e0a938', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Art4        = { fg = '#cb4b16',                 ctermfg = 166,                cterm16_fg = 'Red' },
    ArtDim      = { fg = '#2aa198',                 ctermfg = 37,                 cterm16_fg = 'Cyan' },
  },

  -- Pure-ASCII 2-tone earthy banner (all lines exact 43 cols so centering aligns cleanly)
  header = {
    { { ' _   _  _____  _____ __     __ ___  __  __ ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____|/  _  \\\\ \\   / /|_ _||  \\/  |', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ \\ / /  | | | |\\/| |', hl = 'BaDashHeader' } },
    { { '| |\\  || |___ | |_| |  \\ V /   | | | |  | |', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____|\\_____/   \\_/   |___||_|  |_|', hl = 'BaDashHeaderAccent' } },
  },

  subtitle = {
    { '~~~ ', hl = 'BaDashFrameGrain' },
    { 'cedar & tea house', hl = 'BaDashTitle' },
    { ' ~~~', hl = 'BaDashFrameGrain' },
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
    'measure twice, edit once',
    'still water reflects clean code',
    'carve the grain, not against it',
    'small tools, sharp edges',
    'warm tea, calm terminal',
  },

  -- Ambient togglable weather: gentle cedar/autumn leaves drifting across open space
  weather = {
    kind = 'leaves',
    interval_ms = 440,
    max_particles = 7,
    spawn_chance = 0.24,
  },

  -- Outer cedar wood plank frame anchored near the window borders for breathing room
  frame = {
    style = 'wood',
    anchor = 'window',
    top_label = 'OSAKA // CEDAR',
    bottom_label = 'earthy cedar',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local rail_pattern = { '|', ':', '|', ';', '|' }
      return {
        rail_width = 3,
        top = wood_beam(ctx.width, '.=[+]', '[+]=.', ctx.top_label),
        bottom = wood_beam(ctx.width, "'=[+]", "[+]='", ctx.bottom_label),
        left = function(rel)
          local inner = rail_pattern[((rel - 1) % #rail_pattern) + 1]
          return {
            { '|', hl = 'BaDashFrame' },
            { inner, hl = inner == '|' and 'BaDashFrame' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local inner = rail_pattern[((rel + 1) % #rail_pattern) + 1]
          return {
            { ' ', hl = 'BaDashNormal' },
            { inner, hl = inner == '|' and 'BaDashFrame' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- Independent multi-rate living ASCII scene (calm, non-harmonic cadences; only changed rows redraw)
  art = {
    width = ART_WIDTH,
    layers = {
      -- Gentle rising tea steam (~1.6s per curl)
      steam = {
        interval_ms = 1600,
        initial_delay_ms = 1200,
        states = {
          { hi = '(   )', lo = ') (' },
          { hi = ' ) ( ', lo = '( )' },
          { hi = '(  ) ', lo = ' )(' },
          { hi = ' (  )', lo = '(  ' },
        },
      },
      -- Slow pond ripples (~2.2s, offset phase)
      water = {
        interval_ms = 2200,
        initial_delay_ms = 1900,
        states = {
          { w1 = '~  ~  ~  ~  ~', w2 = '~   ~   ~' },
          { w1 = ' ~  ~  ~  ~  ', w2 = ' ~   ~   ' },
          { w1 = '  ~  ~  ~  ~ ', w2 = '~   ~   ~' },
          { w1 = ' ~  ~  ~  ~  ', w2 = '  ~   ~  ' },
        },
      },
      -- Warm tea-house lantern: mostly steady glow with rare soft flickers
      lantern = {
        interval_ms = { 3800, 900, 3100, 1100 },
        initial_delay_ms = 2600,
        states = { '*', '+', '*', 'o' },
      },
      -- Quiet night star: steady with occasional gentle twinkle
      star = {
        interval_ms = { 4600, 800, 3400, 700 },
        initial_delay_ms = 3300,
        states = { '*', '.', '*', '+' },
      },
      -- Bamboo crown: rests still, nudged occasionally by a passing breeze
      bamboo = {
        interval_ms = { 5400, 950, 4200, 950 },
        initial_delay_ms = 4100,
        states = { '\\|/', ' |/', '\\|/', '\\| ' },
      },
    },
    render = function(s)
      return make_tea_frame {
        bamboo_top = s.bamboo,
        star = s.star,
        steam_hi = s.steam.hi,
        steam_lo = s.steam.lo,
        lantern = s.lantern,
        water1 = s.water.w1,
        water2 = s.water.w2,
      }
    end,
  },
}
