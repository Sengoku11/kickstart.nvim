-- Osaka Mountains (Minoo Valley & Mt. Kongo mist) dashboard theme
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required)

local ART_WIDTH = 40

--- Build a horizontal mountain-ridge or valley-reflection frame beam of exact display `width`
---@param width integer
---@param cap string
---@param pattern string
---@param label? string
---@return BA.dashboard.Segment[]
local function ridge_beam(width, cap, pattern, label)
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
    { cap, hl = 'BaDashFrameAccent' },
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

  out[#out + 1] = { cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Build one state of the 40-col Minoo Valley & Mt. Kongo mountain scene
---@param opts { s1: string, s2: string, s3: string, bird: string, mist: string, wf1: string, wf2: string, wf3: string, pool: string }
---@return BA.dashboard.Segment[][]
local function make_mountain_frame(opts)
  local B = 'BaDashFrame'
  local G = 'BaDashFrameGrain'
  local A = 'BaDashFrameAccent'
  local S = 'BaDashArt1' -- slate-teal mountain rock
  local P = 'BaDashArt2' -- mountain pine & moss olive
  local L = 'BaDashArt3' -- warm summit moon / stars
  local T = 'BaDashArt4' -- shrine torii vermilion / maple
  local M = 'BaDashArtDim' -- valley mist & waterfall

  return {
    -- 1: top mountain ridge frame (40)
    {
      { '/^\\', hl = A },
      { '==/\\', hl = B },
      { '~~', hl = G },
      { '===', hl = B },
      { '[ minoo valley ]', hl = A },
      { '===', hl = B },
      { '~~', hl = G },
      { '/\\==', hl = B },
      { '/^\\', hl = A },
    },
    -- 2: upper summit sky & stars (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { opts.s1, hl = L },
      { '            ', hl = 'BaDashNormal' },
      { opts.s2, hl = L },
      { '             ', hl = 'BaDashNormal' },
      { opts.s3, hl = L },
      { '      ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 3: moon top & gliding bird (40)
    {
      { '|', hl = B },
      { '           ', hl = 'BaDashNormal' },
      { '.-.', hl = L },
      { '    ', hl = 'BaDashNormal' },
      { opts.bird, hl = S },
      { '       ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 4: moon body & highest peak (40)
    {
      { '|', hl = B },
      { '          ', hl = 'BaDashNormal' },
      { '(   )', hl = L },
      { '      ', hl = 'BaDashNormal' },
      { '/\\', hl = L },
      { '               ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 5: moon base & twin ridge crowns (40)
    {
      { '|', hl = B },
      { '      ', hl = 'BaDashNormal' },
      { '/\\', hl = L },
      { '   ', hl = 'BaDashNormal' },
      { "'-'", hl = L },
      { '      ', hl = 'BaDashNormal' },
      { '/  \\', hl = S },
      { '       ', hl = 'BaDashNormal' },
      { '/\\', hl = L },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 6: upper mountain range (40)
    {
      { '|', hl = B },
      { '     ', hl = 'BaDashNormal' },
      { '/  \\', hl = S },
      { '    ', hl = 'BaDashNormal' },
      { '/\\', hl = S },
      { '    ', hl = 'BaDashNormal' },
      { '/ /\\ \\', hl = S },
      { '     ', hl = 'BaDashNormal' },
      { '/  \\', hl = S },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 7: layered mountain slopes (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '/ /\\ \\', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { '/  \\', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { '/ /  \\ \\', hl = S },
      { '   ', hl = 'BaDashNormal' },
      { '/ /\\ \\', hl = S },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 8: interlocking mountain valleys (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '/ /  \\ \\/ /\\ \\/ /    \\ \\ / /  \\ \\', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 9: rolling valley mist band (40)
    {
      { '|', hl = B },
      { opts.mist, hl = M },
      { '|', hl = B },
    },
    -- 10: foothills & torii lintel (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '/ /    \\ /    \\/  ', hl = S },
      { '====', hl = T },
      { '  \\ /      \\', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 11: cedar treetops & torii upper beam (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '/ /  ', hl = S },
      { '/\\', hl = P },
      { '  \\  ', hl = S },
      { '/\\', hl = P },
      { '    ', hl = 'BaDashNormal' },
      { '_|__|_', hl = T },
      { '  \\   ', hl = S },
      { '/\\', hl = P },
      { '   \\', hl = S },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 12: pine trees & torii pillars (40)
    {
      { '|', hl = B },
      { '  /  ', hl = S },
      { '/||\\', hl = P },
      { '  \\', hl = S },
      { '/||\\', hl = P },
      { '    ', hl = 'BaDashNormal' },
      { '|  |', hl = T },
      { '    \\ ', hl = S },
      { '/||\\', hl = P },
      { '   \\', hl = S },
      { '|', hl = B },
    },
    -- 13: lower pines & shrine step (40)
    {
      { '|', hl = B },
      { '    ', hl = 'BaDashNormal' },
      { '/||||\\', hl = P },
      { '  ', hl = 'BaDashNormal' },
      { '/||\\', hl = P },
      { '   ', hl = 'BaDashNormal' },
      { '_|__|_', hl = S },
      { '   ', hl = 'BaDashNormal' },
      { '/||||\\', hl = P },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 14: moss banks & waterfall top (40)
    {
      { '|', hl = B },
      { '  ..  ', hl = P },
      { '||', hl = G },
      { '  .. ', hl = P },
      { '||', hl = G },
      { ' ..   ', hl = P },
      { opts.wf1, hl = M },
      { '   ..  ', hl = P },
      { '||', hl = G },
      { '  ..  ', hl = P },
      { '|', hl = B },
    },
    -- 15: valley mist & waterfall mid (40)
    {
      { '|', hl = B },
      { '    ~~~~~~~  ~~    ', hl = M },
      { opts.wf2, hl = M },
      { '   ~~~~~~~   ', hl = M },
      { '|', hl = B },
    },
    -- 16: waterfall splash & quiet water (40)
    {
      { '|', hl = B },
      { '  ~   ~~~    ~      ', hl = M },
      { opts.wf3, hl = M },
      { '     ~~~   ~  ', hl = M },
      { '|', hl = B },
    },
    -- 17: mossy stones & basin (40)
    {
      { '|', hl = B },
      { '  .,.,..,,,..,.  ', hl = P },
      { '~~~~~~~~~~', hl = M },
      { '  .,..,,.  ', hl = P },
      { '|', hl = B },
    },
    -- 18: valley stream reflection (40)
    {
      { '|', hl = B },
      { opts.pool, hl = M },
      { '|', hl = B },
    },
    -- 19: bottom valley reflection frame (40)
    {
      { '\\_/', hl = A },
      { '==\\/', hl = B },
      { '~~', hl = G },
      { '====', hl = B },
      { '[ kongo peak ]', hl = A },
      { '====', hl = B },
      { '~~', hl = G },
      { '\\/==', hl = B },
      { '\\_/', hl = A },
    },
  }
end

---@type BA.dashboard.Theme
return {
  id = 'osaka_mountains',
  label = 'OSAKA // MOUNTAINS',

  -- Misty Solarized Osaka mountain slate, evergreen pine, and warm summit gold
  palette = {
    Normal       = { fg = '#93a1a1', bg = '#001b22', ctermfg = 247, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#4c7a80',                 ctermfg = 66,                 cterm16_fg = 'Cyan' },
    FrameGrain   = { fg = '#36555c',                 ctermfg = 240,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#d9a441', bold = true,    ctermfg = 179,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#e3ad42', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    HeaderAccent = { fg = '#2aa198',                 ctermfg = 37,                 cterm16_fg = 'Cyan' },
    Icon         = { fg = '#7a9630',                 ctermfg = 106,                cterm16_fg = 'Green' },
    Key          = { fg = '#cc5929', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    Desc         = { fg = '#eee8d5',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#d9a441', bold = true,    ctermfg = 179,                cterm16_fg = 'Yellow' },
    Dir          = { fg = '#586e75',                 ctermfg = 242,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#d6cfc0',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#839496',                 ctermfg = 245,                cterm16_fg = 'Grey' },
    Special      = { fg = '#2aa198', bold = true,    ctermfg = 37,                 cterm16_fg = 'Cyan' },
    Art1         = { fg = '#628d91',                 ctermfg = 66,                 cterm16_fg = 'Cyan' },
    Art2         = { fg = '#7a9630',                 ctermfg = 106,                cterm16_fg = 'Green' },
    Art3         = { fg = '#e3ad42', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#cc5929', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#2aa198',                 ctermfg = 37,                 cterm16_fg = 'Cyan' },
  },

  -- Peaked pure-ASCII NEOVIM banner (all lines exact 51 cols)
  header = {
    { { ' /\\  /\\  _____   ____  __    __  _____  /\\    /\\   ', hl = 'BaDashHeader' } },
    { { '|  \\|  || ____| / __ \\ \\ \\  / / |_   _||  \\  /  |  ', hl = 'BaDashHeader' } },
    { { '|   \\  ||  _|  | |  | | \\ \\/ /    | |  |   \\/   |  ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\   || |___ | |__| |  \\  /    _| |_ | |\\  /| |  ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\__||_____| \\____/    \\/    |_____||_| \\/ |_|  ', hl = 'BaDashArt2' } },
  },

  subtitle = {
    { '/^\\ ', hl = 'BaDashFrameAccent' },
    { 'minoo ridge // misty peaks', hl = 'BaDashArt1' },
    { ' /^\\', hl = 'BaDashFrameAccent' },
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

  startup_icon = '^ ',

  quotes = {
    'high ridges clear the mind',
    'mist parts for patient steps',
    'steady climb, quiet summit',
    'stone endures, water finds a way',
    'pine air and a clean buffer',
  },

  -- Ambient togglable weather: quiet misty mountain drizzle across the canvas
  weather = {
    kind = 'rain',
    interval_ms = 270,
    max_particles = 8,
    spawn_chance = 0.28,
    glyphs = { '/', "'", '.', ',' },
    hls = { 'BaDashArtDim', 'BaDashDir', 'BaDashFrame' },
  },

  -- Outer mountain-ridge frame anchored near the window borders
  frame = {
    style = 'ridge',
    anchor = 'window',
    top_label = 'OSAKA // MOUNTAINS',
    bottom_label = 'minoo ridge',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local left_pat = { '|/', '||', '|:', '|\\', '||' }
      local right_pat = { '\\|', '||', ':|', '/|', '||' }
      return {
        rail_width = 3,
        top = ridge_beam(ctx.width, '/^\\', '==/\\~~', ctx.top_label),
        bottom = ridge_beam(ctx.width, '\\_/', '==\\/~~', ctx.bottom_label),
        left = function(rel)
          local pair = left_pat[((rel - 1) % #left_pat) + 1]
          local second = pair:sub(2, 2)
          return {
            { '|', hl = 'BaDashFrame' },
            { second, hl = second == '|' and 'BaDashFrame' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local pair = right_pat[((rel - 1) % #right_pat) + 1]
          local first = pair:sub(1, 1)
          return {
            { ' ', hl = 'BaDashNormal' },
            { first, hl = first == '|' and 'BaDashFrame' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- Independent multi-rate living mountain scene (only mutated rows redraw)
  art = {
    width = ART_WIDTH,
    layers = {
      -- Minoo waterfall cascade shimmer (~1.2s)
      waterfall = {
        interval_ms = 1200,
        initial_delay_ms = 900,
        states = {
          { wf1 = '::', wf2 = '::  ::', wf3 = ':  :' },
          { wf1 = ':.', wf2 = '.:  ::', wf3 = '.  :' },
          { wf1 = '.:', wf2 = '::  :.', wf3 = ':  .' },
          { wf1 = '||', wf2 = ':.  .:', wf3 = ':  :' },
        },
      },
      -- Calm valley stream ripples (~2.2s)
      stream = {
        interval_ms = 2200,
        initial_delay_ms = 1700,
        states = {
          '  ~~~  ~~~~  ~~~  ~~~~  ~~~  ~~~~  ~  ',
          '   ~~~  ~~~~  ~~~  ~~~~  ~~~  ~~~~    ',
          '  ~  ~~~  ~~~~  ~~~  ~~~~  ~~~  ~~~~  ',
          '    ~~~  ~~~~  ~~~  ~~~~  ~~~  ~~~~   ',
        },
      },
      -- Rolling mid-mountain cloud/mist band (~2.7s)
      mist = {
        interval_ms = 2700,
        initial_delay_ms = 1500,
        states = {
          '  ~~~/~~~\\~~/~~\\~~/~~~~~~\\~/~/~~~~\\~  ',
          '  ~/~~~/~~~\\~~/~~\\~~/~~~~~~\\~/~/~~~   ',
          '   ~~~/~~~\\~~/~~\\~~/~~~~~~\\~/~/~~~~\\  ',
          '  ~~/~~~\\~~/~~\\~~/~~~~~~\\~/~/~~~~\\~~  ',
        },
      },
      -- Distant mountain bird gliding lazily across the upper sky
      bird = {
        interval_ms = { 3400, 1500, 1500, 1500, 4800 },
        initial_delay_ms = 2200,
        states = {
          '        v    ',
          '      ~      ',
          '    v        ',
          '  ~          ',
          '             ',
        },
      },
      -- Quiet summit stars softly twinkling
      stars = {
        interval_ms = { 4600, 850, 3400, 750 },
        initial_delay_ms = 3100,
        states = {
          { s1 = '*', s2 = '.', s3 = '*' },
          { s1 = '+', s2 = '*', s3 = '.' },
          { s1 = '*', s2 = '.', s3 = '+' },
          { s1 = '.', s2 = '+', s3 = '*' },
        },
      },
    },
    render = function(s)
      return make_mountain_frame {
        s1 = s.stars.s1,
        s2 = s.stars.s2,
        s3 = s.stars.s3,
        bird = s.bird,
        mist = s.mist,
        wf1 = s.waterfall.wf1,
        wf2 = s.waterfall.wf2,
        wf3 = s.waterfall.wf3,
        pool = s.stream,
      }
    end,
  },
}
