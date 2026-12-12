-- Osaka Lantern Alley & Canal (Dotonbori / Hozenji dusk) dashboard theme
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required)

local ART_WIDTH = 40

--- Build a horizontal shoji timber beam with hanging corner lanterns of exact display `width`
---@param width integer
---@param label? string
---@return BA.dashboard.Segment[]
local function shoji_beam(width, label)
  local left_cap = '+==[o]==+'
  local right_cap = '+==[o]==+'
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '---+'
  ---@param n integer
  ---@param offset integer
  ---@return BA.dashboard.Segment[]
  local function lattice_fill(n, offset)
    local segs = {}
    local buf = {}
    local cur_hl = nil
    for i = 1, n do
      local idx = ((i - 1 + offset) % #pattern) + 1
      local ch = pattern:sub(idx, idx)
      local hl = ch == '+' and 'BaDashFrame' or 'BaDashFrameGrain'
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
    { '+==', hl = 'BaDashFrame' },
    { '[o]', hl = 'BaDashArt4' },
    { '==+', hl = 'BaDashFrame' },
  }

  if label and #label > 0 and #label + 4 <= inner then
    local plaque = '[ ' .. label .. ' ]'
    local rem = inner - #plaque
    local left_n = math.floor(rem / 2)
    local right_n = rem - left_n
    vim.list_extend(out, lattice_fill(left_n, 0))
    out[#out + 1] = { plaque, hl = 'BaDashFrameAccent' }
    vim.list_extend(out, lattice_fill(right_n, left_n))
  else
    vim.list_extend(out, lattice_fill(inner, 0))
  end

  out[#out + 1] = { '+==', hl = 'BaDashFrame' }
  out[#out + 1] = { '[o]', hl = 'BaDashArt4' }
  out[#out + 1] = { '==+', hl = 'BaDashFrame' }
  return out
end

--- Build one state of the 40-col Osaka Lantern Alley & Canal scene
---@param opts { lo: string, li: string, noren: string, w1: string, w2: string, w3: string, w4_l: string, w4_m: string, w4_r: string }
---@return BA.dashboard.Segment[][]
local function make_alley_frame(opts)
  local B = 'BaDashFrame'
  local G = 'BaDashFrameGrain'
  local A = 'BaDashFrameAccent'
  local W = 'BaDashArt1' -- aged dark timber & eaves
  local M = 'BaDashArt2' -- tatami / noren olive-teal
  local L = 'BaDashArt3' -- warm lantern gold glow
  local R = 'BaDashArt4' -- vermilion / persimmon lantern
  local D = 'BaDashArtDim' -- dark canal water
  local C = 'BaDashDesc' -- shoji paper & stone

  return {
    -- 1: top lantern frame (40)
    {
      { '+==', hl = B },
      { '[o]', hl = R },
      { '==+--', hl = B },
      { '[ lantern alley ]', hl = A },
      { '---+==', hl = B },
      { '[o]', hl = R },
      { '==+', hl = B },
    },
    -- 2: upper roof ridge (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '__________________________________', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 3: heavy tiled eaves (40)
    {
      { '|', hl = B },
      { ' ', hl = 'BaDashNormal' },
      { '/==================================\\', hl = W },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 4: lantern cords (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '       ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '              ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '       ', hl = 'BaDashNormal' },
      { '|', hl = G },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 5: glowing paper lanterns (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { opts.lo, hl = R },
      { '     ', hl = 'BaDashNormal' },
      { opts.li, hl = L },
      { '            ', hl = 'BaDashNormal' },
      { opts.li, hl = L },
      { '     ', hl = 'BaDashNormal' },
      { opts.lo, hl = R },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 6: lantern tassels (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { "'", hl = L },
      { '       ', hl = 'BaDashNormal' },
      { "'", hl = R },
      { '              ', hl = 'BaDashNormal' },
      { "'", hl = R },
      { '       ', hl = 'BaDashNormal' },
      { "'", hl = L },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 7: machiya upper lintels (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '.-------.', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '.----------.', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '.-------.', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 8: wooden lattice & warm shoji window top (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| | | | |', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '+----+', hl = C },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '| | | | |', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 9: lattice & lit paper screen (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| | | | |', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '| ', hl = C },
      { '::', hl = L },
      { ' |', hl = C },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '| | | | |', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 10: lattice sill & window bottom (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { "'-|-|-|-'" , hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '+----+', hl = C },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { "'-|-|-|-'" , hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 11: lower facade & fluttering noren curtain (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '|       |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { opts.noren, hl = M },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|       |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 12: stone lanterns & wooden step (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '[_]', hl = C },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '/____\\', hl = G },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = W },
      { '[_]', hl = C },
      { '  |', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 13: alley base foundation (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '+-------+--+----------+--+-------+', hl = W },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 14: stone canal embankment & landing (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '=========', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '===[    ]===', hl = C },
      { '  ', hl = 'BaDashNormal' },
      { '=========', hl = G },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 15: canal upper ripples & lantern reflection (40)
    {
      { '|', hl = B },
      { opts.w1:sub(1, 16), hl = D },
      { opts.w1:sub(17, 22), hl = L },
      { opts.w1:sub(23, 38), hl = D },
      { '|', hl = B },
    },
    -- 16: canal mid ripples & warm shimmer (40)
    {
      { '|', hl = B },
      { opts.w2:sub(1, 16), hl = D },
      { opts.w2:sub(17, 22), hl = R },
      { opts.w2:sub(23, 38), hl = D },
      { '|', hl = B },
    },
    -- 17: canal lower ripples (40)
    {
      { '|', hl = B },
      { opts.w3:sub(1, 16), hl = D },
      { opts.w3:sub(17, 22), hl = L },
      { opts.w3:sub(23, 38), hl = D },
      { '|', hl = B },
    },
    -- 18: evening canal shimmer & fireflies (40)
    {
      { '|', hl = B },
      { '  .  ', hl = D },
      { opts.w4_l, hl = L },
      { '    .       ', hl = D },
      { opts.w4_m, hl = D },
      { '       .     ', hl = D },
      { opts.w4_r, hl = L },
      { ' .  ', hl = D },
      { '|', hl = B },
    },
    -- 19: bottom lantern frame (40)
    {
      { '+==', hl = B },
      { '[o]', hl = R },
      { '==+----', hl = B },
      { '[ dotonbori ]', hl = A },
      { '-----+==', hl = B },
      { '[o]', hl = R },
      { '==+', hl = B },
    },
  }
end

---@type BA.dashboard.Theme
return {
  id = 'osaka_lantern',
  label = 'OSAKA // LANTERN',

  -- Deeper twilight Solarized Osaka palette with warm vermilion/amber lantern glow
  palette = {
    Normal       = { fg = '#93a1a1', bg = '#00161d', ctermfg = 247, ctermbg = 233, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#8f5d38',                 ctermfg = 130,                cterm16_fg = 'DarkYellow' },
    FrameGrain   = { fg = '#4b5c61',                 ctermfg = 240,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#e8a838', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#e36a35', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    HeaderAccent = { fg = '#e8a838',                 ctermfg = 214,                cterm16_fg = 'Yellow' },
    Icon         = { fg = '#e8a838',                 ctermfg = 214,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#dc572a', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    Desc         = { fg = '#eee8d5',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#2aa198', bold = true,    ctermfg = 37,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#586e75',                 ctermfg = 242,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#d6cfc0',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#7f9396',                 ctermfg = 245,                cterm16_fg = 'Grey' },
    Special      = { fg = '#e8a838', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#9e683c',                 ctermfg = 130,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#7d9926',                 ctermfg = 106,                cterm16_fg = 'Green' },
    Art3         = { fg = '#f0b23a', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#dc572a', bold = true,    ctermfg = 166,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#2aa198',                 ctermfg = 37,                 cterm16_fg = 'Cyan' },
  },

  -- Slanted calligraphic pure-ASCII banner (all lines exact 44 cols)
  header = {
    { { '    _   __ ______ ____  _    __ ____ __  ___', hl = 'BaDashHeader' } },
    { { '   / | / // ____// __ \\| |  / //  _//  |/  /', hl = 'BaDashHeader' } },
    { { '  /  |/ // __/  / / / /| | / / / / / /|_/ / ', hl = 'BaDashHeaderAccent' } },
    { { ' / /|  // /___ / /_/ / | |/ /_/ / / /  / /  ', hl = 'BaDashHeaderAccent' } },
    { { '/_/ |_//_____/ \\____/  |___//___//_/  /_/   ', hl = 'BaDashFrame' } },
  },

  subtitle = {
    { '[o] ', hl = 'BaDashArt4' },
    { 'lantern alley // osaka dusk', hl = 'BaDashTitle' },
    { ' [o]', hl = 'BaDashArt4' },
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
    weather  = '=',
  },

  startup_icon = '* ',

  quotes = {
    'paper lanterns outlast rushing winds',
    'quiet alleys hold the sharpest craft',
    'dusk settles, focus deepens',
    'one clean stroke, then the next',
    'glow warm in a dark terminal',
  },

  -- Ambient togglable weather: gentle twilight wind wisps drifting across the full canvas
  weather = {
    kind = 'wind',
    interval_ms = 300,
    max_particles = 7,
    spawn_chance = 0.34,
  },

  -- Outer shoji lattice & hanging lantern frame anchored to window edges
  frame = {
    style = 'shoji',
    anchor = 'window',
    top_label = 'OSAKA // LANTERN',
    bottom_label = 'dotonbori dusk',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = shoji_beam(ctx.width, ctx.top_label),
        bottom = shoji_beam(ctx.width, ctx.bottom_label),
        left = function(rel)
          local is_joint = (rel % 4) == 0
          return {
            { is_joint and '+' or '|', hl = 'BaDashFrame' },
            { is_joint and '-' or ':', hl = 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_joint = (rel % 4) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_joint and '-' or ':', hl = 'BaDashFrameGrain' },
            { is_joint and '+' or '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- Independent multi-rate living ASCII scene (only mutated rows redraw)
  art = {
    width = ART_WIDTH,
    layers = {
      -- Outer vermilion paper lanterns: calm steady glow with soft flicker
      lantern_outer = {
        interval_ms = { 4100, 950, 3300, 850 },
        initial_delay_ms = 1600,
        states = { '(o)', '(*)', '(o)', '(+)' },
      },
      -- Inner amber lanterns: slower, independent pulse
      lantern_inner = {
        interval_ms = { 4700, 1100, 3100, 1000 },
        initial_delay_ms = 2500,
        states = { '(O)', '(@)', '(O)', '(0)' },
      },
      -- Doorway noren cloth curtain: rests still, occasional gentle breeze
      noren = {
        interval_ms = { 5500, 900, 4300, 900 },
        initial_delay_ms = 3200,
        states = { '| || |', '/ // /', '| || |', '\\ \\\\ \\' },
      },
      -- Canal water ripples & shimmering reflections (~2.1s)
      canal = {
        interval_ms = 2100,
        initial_delay_ms = 1300,
        states = {
          {
            w1 = '    .   ~      ~  ::  ~      ~   .    ',
            w2 = '  ~   ~    ~    ~ :: ~    ~    ~   ~  ',
            w3 = '      ~      ~    ..    ~      ~      ',
            w4_m = '~~',
          },
          {
            w1 = '     .   ~      ~ ::  ~       ~   .   ',
            w2 = '   ~   ~    ~   ~ ::  ~    ~    ~   ~ ',
            w3 = '       ~      ~   ..     ~      ~     ',
            w4_m = '~ ',
          },
          {
            w1 = '   .   ~      ~  ::   ~     ~   .     ',
            w2 = ' ~   ~    ~     ~ :: ~   ~    ~   ~   ',
            w3 = '     ~      ~     ..   ~      ~       ',
            w4_m = ' ~',
          },
          {
            w1 = '    .   ~      ~  :.  ~      ~   .    ',
            w2 = '  ~   ~    ~    ~ .: ~    ~    ~   ~  ',
            w3 = '      ~      ~    ..    ~      ~      ',
            w4_m = '~~',
          },
        },
      },
      -- Quiet canal fireflies: steady dim dots with rare soft blinks
      firefly = {
        interval_ms = { 4900, 850, 3700, 800 },
        initial_delay_ms = 3800,
        states = {
          { l = '*', r = '*' },
          { l = '+', r = '.' },
          { l = '.', r = '*' },
          { l = '*', r = '+' },
        },
      },
    },
    render = function(s)
      return make_alley_frame {
        lo = s.lantern_outer,
        li = s.lantern_inner,
        noren = s.noren,
        w1 = s.canal.w1,
        w2 = s.canal.w2,
        w3 = s.canal.w3,
        w4_l = s.firefly.l,
        w4_m = s.canal.w4_m,
        w4_r = s.firefly.r,
      }
    end,
  },
}
