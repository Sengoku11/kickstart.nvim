-- Rainy Neon Tokyo Variant: Yamanote Overpass & Shibuya Midnight Rain
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required)

local ART_WIDTH = 40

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

--- Build one state of the 40-col Yamanote Midnight Overpass scene
---@param opts { r1: string, r2: string, r3: string, train: string, sig: string, vend: string, arc: string, p1: string, p2: string, p3: string, p4: string }
---@return BA.dashboard.Segment[][]
local function make_station_frame(opts)
  local B = 'BaDashFrame'
  local G = 'BaDashFrameGrain'
  local A = 'BaDashFrameAccent'
  local S = 'BaDashArt1' -- steel viaduct & concrete pillars
  local M = 'BaDashArt2' -- electric mint / yamanote jade
  local V = 'BaDashArt3' -- neon violet / arcade magenta
  local Y = 'BaDashArt4' -- warm crossing amber / signal
  local R = 'BaDashArtDim' -- midnight rain & reflections
  local W = 'BaDashDesc' -- train headlights / crisp white

  return {
    -- 1: top metro gantry bar (40)
    {
      { '[=]', hl = B },
      { '[o]', hl = M },
      { '==', hl = B },
      { '+', hl = A },
      { '==', hl = B },
      { '[ yamanote 00:47 ]', hl = A },
      { '==', hl = B },
      { '+', hl = A },
      { '==', hl = B },
      { '[o]', hl = M },
      { '[=]', hl = B },
    },
    -- 2: catenary poles & falling midnight rain (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '         ', hl = 'BaDashNormal' },
      { opts.r1, hl = R },
      { '        ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '        ', hl = 'BaDashNormal' },
      { opts.r2, hl = R },
      { '    ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 3: overhead catenary wire (40)
    {
      { '|', hl = B },
      { '---+------------------+-------------+ ', hl = G },
      { '|', hl = B },
    },
    -- 4: gliding yamanote midnight train (40)
    {
      { '|', hl = B },
      { opts.train, hl = M },
      { '|', hl = B },
    },
    -- 5: elevated steel rail bed (40)
    {
      { '|', hl = B },
      { '======================================', hl = S },
      { '|', hl = B },
    },
    -- 6: steel bridge truss (40)
    {
      { '|', hl = B },
      { '/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\/\\', hl = G },
      { '|', hl = B },
    },
    -- 7: viaduct signboard & alternating crossing lights (40)
    {
      { '|', hl = B },
      { '======', hl = S },
      { '[  YAMANOTE LINE  ]', hl = M },
      { '======', hl = S },
      { opts.sig, hl = Y },
      { '=', hl = S },
      { '|', hl = B },
    },
    -- 8: overpass support pillars (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '                          ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 9: arcade top, 24h vending machine, umbrella canopy (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '.----.', hl = V },
      { '   ', hl = 'BaDashNormal' },
      { '+-------+', hl = M },
      { '     ', hl = 'BaDashNormal' },
      { '.-^-.', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { opts.r3, hl = R },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 10: arcade neon, vending drinks row 1, umbrella dome (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = V },
      { opts.arc, hl = V },
      { '|', hl = V },
      { '   ', hl = 'BaDashNormal' },
      { '| ', hl = M },
      { opts.vend, hl = Y },
      { '|', hl = M },
      { '    ', hl = 'BaDashNormal' },
      { '/_____\\', hl = W },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 11: arcade neon, vending drinks row 2, umbrella handle (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = V },
      { 'ADE ', hl = V },
      { '|', hl = V },
      { '   ', hl = 'BaDashNormal' },
      { '| ', hl = M },
      { '[o][o]', hl = M },
      { '|', hl = M },
      { '       ', hl = 'BaDashNormal' },
      { '|', hl = S },
      { '    ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 12: arcade doorway, vending tray, commuter coat, rain (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '| ', hl = V },
      { '::', hl = M },
      { ' |', hl = V },
      { '   ', hl = 'BaDashNormal' },
      { '| ', hl = M },
      { '[===]', hl = W },
      { ' |', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '/|\\', hl = S },
      { '   ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '  ', hl = 'BaDashNormal' },
      { opts.r1, hl = R },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 13: alley street base (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '+----+', hl = V },
      { '   ', hl = 'BaDashNormal' },
      { '+-------+', hl = M },
      { '      ', hl = 'BaDashNormal' },
      { '/ \\', hl = S },
      { '   ', hl = 'BaDashNormal' },
      { '||', hl = S },
      { '     ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 14: wet shibuya curb (40)
    {
      { '|', hl = B },
      { '======================================', hl = G },
      { '|', hl = B },
    },
    -- 15: puddle neon reflection row 1 (40)
    {
      { '|', hl = B },
      { opts.p1:sub(1, 10), hl = V },
      { opts.p1:sub(11, 22), hl = M },
      { opts.p1:sub(23, 30), hl = V },
      { opts.p1:sub(31, 38), hl = Y },
      { '|', hl = B },
    },
    -- 16: puddle neon reflection row 2 (40)
    {
      { '|', hl = B },
      { opts.p2:sub(1, 10), hl = V },
      { opts.p2:sub(11, 22), hl = M },
      { opts.p2:sub(23, 30), hl = R },
      { opts.p2:sub(31, 38), hl = Y },
      { '|', hl = B },
    },
    -- 17: wet asphalt sheen (40)
    {
      { '|', hl = B },
      { opts.p3:sub(1, 16), hl = R },
      { opts.p3:sub(17, 26), hl = M },
      { opts.p3:sub(27, 38), hl = R },
      { '|', hl = B },
    },
    -- 18: lower rain shimmer (40)
    {
      { '|', hl = B },
      { opts.p4, hl = R },
      { '|', hl = B },
    },
    -- 19: bottom metro gantry bar (40)
    {
      { '[=]', hl = B },
      { '[o]', hl = M },
      { '==', hl = B },
      { '+', hl = A },
      { '====', hl = B },
      { '[ shibuya st ]', hl = A },
      { '====', hl = B },
      { '+', hl = A },
      { '==', hl = B },
      { '[o]', hl = M },
      { '[=]', hl = B },
    },
  }
end

---@type BA.dashboard.Theme
return {
  id = 'tokyo_station',
  label = 'TOKYO // YAMANOTE',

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
    Art1         = { fg = '#58628f',                 ctermfg = 61,                 cterm16_fg = 'Blue' },
    Art2         = { fg = '#5de4c7', bold = true,    ctermfg = 86,                 cterm16_fg = 'Cyan' },
    Art3         = { fg = '#c678dd', bold = true,    ctermfg = 176,                cterm16_fg = 'Magenta' },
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

  -- Ambient togglable weather: electric midnight rain across the whole canvas
  weather = {
    kind = 'rain',
    interval_ms = 225,
    max_particles = 11,
    spawn_chance = 0.40,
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

  -- Independent multi-rate living Yamanote overpass scene (only mutated rows redraw)
  art = {
    width = ART_WIDTH,
    layers = {
      -- Midnight Yamanote train gliding smoothly across the viaduct, then resting quietly
      train = {
        interval_ms = { 1250, 1250, 1250, 1250, 1250, 5200 },
        initial_delay_ms = 1400,
        states = {
          ' [===][===][o]                        ',
          '       [===][===][===][o]             ',
          '              [===][===][===][o]      ',
          '                     [===][===][===]  ',
          '                            [===][===]',
          '                                      ',
        },
      },
      -- Alternating railway crossing signal lights (~1.8s)
      signals = {
        interval_ms = 1800,
        initial_delay_ms = 900,
        states = { '(*)( )', '( )(*)' },
      },
      -- Glowing vending machine & arcade neon hum
      vending = {
        interval_ms = { 4600, 750, 3500, 650 },
        initial_delay_ms = 2400,
        states = {
          { vend = '[o][o]', arc = 'ARC ' },
          { vend = '[*][o]', arc = 'ARC ' },
          { vend = '[o][o]', arc = 'AR* ' },
          { vend = '[o][*]', arc = 'ARC ' },
        },
      },
      -- Slanted midnight rain above & below the viaduct (~1.05s)
      sky_rain = {
        interval_ms = 1050,
        initial_delay_ms = 750,
        states = {
          { r1 = '/', r2 = '/', r3 = '/' },
          { r1 = ' ', r2 = '/', r3 = "'" },
          { r1 = "'", r2 = ' ', r3 = '/' },
          { r1 = '/', r2 = "'", r3 = ' ' },
        },
      },
      -- Rain-slicked street neon puddle reflections (~2.0s)
      puddles = {
        interval_ms = 2000,
        initial_delay_ms = 1600,
        states = {
          {
            p1 = '  ===  ~~~ :::: ~~~  ===  ~~~  ::  ~  ',
            p2 = '  ---   ~~  ::   ~~  ---   ~~  ::  ~~ ',
            p3 = '   .    ~   ..   ~    .    ~   ..   . ',
            p4 = '  ~   .    ~~~~    .    ~    ~~~~  ~  ',
          },
          {
            p1 = '  ===   ~~ ::::  ~~  ===   ~~  :: ~~  ',
            p2 = '   ---  ~~  ::  ~~   ---  ~~   ::  ~  ',
            p3 = '  .    ~    ..    ~  .    ~    ..    .',
            p4 = '   ~  .   ~~~~   .    ~   ~~~~   ~    ',
          },
          {
            p1 = '  ===  ~~  :::: ~~~  ===  ~~   :.  ~  ',
            p2 = '  ---  ~~~  ::   ~~  ---  ~~~  .:  ~~ ',
            p3 = '   .    ~   ..   ~    .    ~   ..   . ',
            p4 = '  ~    .   ~~~~   .    ~   ~~~~   ~   ',
          },
        },
      },
    },
    render = function(s)
      return make_station_frame {
        r1 = s.sky_rain.r1,
        r2 = s.sky_rain.r2,
        r3 = s.sky_rain.r3,
        train = s.train,
        sig = s.signals,
        vend = s.vending.vend,
        arc = s.vending.arc,
        p1 = s.puddles.p1,
        p2 = s.puddles.p2,
        p3 = s.puddles.p3,
        p4 = s.puddles.p4,
      }
    end,
  },
}
