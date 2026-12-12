-- Rainy Neon Tokyo (Shinjuku midnight rain & neon signs) dashboard theme
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required)

local ART_WIDTH = 40

--- Build a horizontal cyberpunk neon chassis beam of exact display `width`
---@param width integer
---@param label? string
---@return BA.dashboard.Segment[]
local function neon_beam(width, label)
  local left_cap = '<=[*]='
  local right_cap = '=[*]=>'
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===:'
  ---@param n integer
  ---@param offset integer
  ---@return BA.dashboard.Segment[]
  local function rail_fill(n, offset)
    local segs = {}
    local buf = {}
    local cur_hl = nil
    for i = 1, n do
      local idx = ((i - 1 + offset) % #pattern) + 1
      local ch = pattern:sub(idx, idx)
      local hl = ch == ':' and 'BaDashFrameGrain' or 'BaDashFrame'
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
    { '<=', hl = 'BaDashFrame' },
    { '[*]', hl = 'BaDashArt3' },
    { '=', hl = 'BaDashFrame' },
  }

  if label and #label > 0 and #label + 4 <= inner then
    local plaque = '[ ' .. label .. ' ]'
    local rem = inner - #plaque
    local left_n = math.floor(rem / 2)
    local right_n = rem - left_n
    vim.list_extend(out, rail_fill(left_n, 0))
    out[#out + 1] = { plaque, hl = 'BaDashFrameAccent' }
    vim.list_extend(out, rail_fill(right_n, left_n))
  else
    vim.list_extend(out, rail_fill(inner, 0))
  end

  out[#out + 1] = { '=', hl = 'BaDashFrame' }
  out[#out + 1] = { '[*]', hl = 'BaDashArt3' }
  out[#out + 1] = { '=>', hl = 'BaDashFrame' }
  return out
end

--- Build one state of the 40-col Shinjuku Rainy Neon Skyline scene
---@param opts { beacon: string, r1: string, r2: string, r3: string, r4: string, cyber: string, ramen: string, h24: string, p1: string, p2: string, p3: string }
---@return BA.dashboard.Segment[][]
local function make_tokyo_frame(opts)
  local B = 'BaDashFrame'
  local G = 'BaDashFrameGrain'
  local A = 'BaDashFrameAccent'
  local T = 'BaDashArt1' -- skyscraper indigo silhouettes
  local C = 'BaDashArt2' -- electric neon cyan
  local P = 'BaDashArt3' -- hot neon magenta/pink
  local Y = 'BaDashArt4' -- warm ramen amber
  local R = 'BaDashArtDim' -- falling neon rain blue
  local W = 'BaDashDesc' -- lit window silver

  return {
    -- 1: top neon chassis bar (40)
    {
      { '<=', hl = B },
      { '[*]', hl = P },
      { '==', hl = B },
      { ':', hl = G },
      { '===', hl = B },
      { '[ tokyo // 02:14 ]', hl = A },
      { '===', hl = B },
      { ':', hl = G },
      { '==', hl = B },
      { '[*]', hl = P },
      { '=>', hl = B },
    },
    -- 2: midnight sky + blinking radio beacon + rain (40)
    {
      { '|', hl = B },
      { '   ', hl = 'BaDashNormal' },
      { opts.r1, hl = R },
      { '     ', hl = 'BaDashNormal' },
      { opts.beacon, hl = P },
      { '        ', hl = 'BaDashNormal' },
      { opts.r2, hl = R },
      { '            ', hl = 'BaDashNormal' },
      { opts.r3, hl = R },
      { '      ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 3: antenna mast & highrise roof (40)
    {
      { '|', hl = B },
      { '        ', hl = 'BaDashNormal' },
      { '/|', hl = T },
      { '             ', hl = 'BaDashNormal' },
      { '.----.', hl = T },
      { '         ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 4: left tower crown + mid rain + right highrise (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '.---.', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '    ', hl = 'BaDashNormal' },
      { opts.r4, hl = R },
      { '       ', hl = 'BaDashNormal' },
      { '/| ', hl = T },
      { '..', hl = W },
      { ' |\\', hl = T },
      { '    ', hl = 'BaDashNormal' },
      { opts.r1, hl = R },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 5: neon tower top & windows (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { ':', hl = Y },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '.-----.', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|| ', hl = T },
      { '::', hl = C },
      { ' ||', hl = T },
      { '        ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 6: vertical [N] neon sign & far-right tower (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { ':', hl = W },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = C },
      { '[N]', hl = P },
      { ' |', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|| ', hl = T },
      { '..', hl = W },
      { ' ||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '.---.', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 7: vertical [E] neon sign (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '|---|', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = C },
      { '[E]', hl = C },
      { ' |', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '||----||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = T },
      { '::', hl = Y },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 8: vertical [O] neon sign (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { '.', hl = W },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = C },
      { '[O]', hl = P },
      { ' |', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|| ', hl = T },
      { '::', hl = W },
      { ' ||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { '.', hl = C },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 9: tower windows & sign base (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { ':', hl = C },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '|-----|', hl = C },
      { '   ', hl = 'BaDashNormal' },
      { '|| ', hl = T },
      { '..', hl = Y },
      { ' ||', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '|', hl = T },
      { '::', hl = W },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 10: elevated overpass & 24H neon sign (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '|===|=++==|', hl = T },
      { opts.h24, hl = C },
      { '|===++====++==|===|', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 11: CYBER billboard top & RAMEN awning (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '|   |', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '+---------+', hl = P },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { opts.ramen, hl = Y },
      { ' |', hl = T },
      { '   ', hl = 'BaDashNormal' },
      { '|', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 12: CYBER glowing marquee & ramen doorway (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { ':', hl = W },
      { ' |', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = P },
      { opts.cyber, hl = P },
      { ' |', hl = P },
      { '  ', hl = 'BaDashNormal' },
      { '|  ', hl = T },
      { '-----', hl = Y },
      { '  |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '.', hl = C },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 13: CYBER billboard base & noren stripes (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { '.', hl = Y },
      { ' |', hl = T },
      { '  ', hl = 'BaDashNormal' },
      { '+---------+', hl = P },
      { '  ', hl = 'BaDashNormal' },
      { '| ', hl = T },
      { '| | | |', hl = Y },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { ':', hl = W },
      { ' |', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 14: wet curb foundation (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '+---+--+---------+--+---------+---+', hl = T },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 15: rain-slicked avenue curb (40)
    {
      { '|', hl = B },
      { '  ', hl = 'BaDashNormal' },
      { '===================================', hl = G },
      { ' ', hl = 'BaDashNormal' },
      { '|', hl = B },
    },
    -- 16: neon puddle reflection row 1 (40)
    {
      { '|', hl = B },
      { opts.p1:sub(1, 12), hl = C },
      { opts.p1:sub(13, 24), hl = P },
      { opts.p1:sub(25, 32), hl = C },
      { opts.p1:sub(33, 38), hl = Y },
      { '|', hl = B },
    },
    -- 17: neon puddle reflection row 2 (40)
    {
      { '|', hl = B },
      { opts.p2:sub(1, 12), hl = R },
      { opts.p2:sub(13, 24), hl = P },
      { opts.p2:sub(25, 32), hl = C },
      { opts.p2:sub(33, 38), hl = Y },
      { '|', hl = B },
    },
    -- 18: faint wet asphalt sheen (40)
    {
      { '|', hl = B },
      { opts.p3:sub(1, 12), hl = R },
      { opts.p3:sub(13, 24), hl = P },
      { opts.p3:sub(25, 38), hl = R },
      { '|', hl = B },
    },
    -- 19: bottom neon chassis bar (40)
    {
      { '<=', hl = B },
      { '[*]', hl = P },
      { '==', hl = B },
      { ':', hl = G },
      { '======', hl = B },
      { '[ shinjuku ]', hl = A },
      { '======', hl = B },
      { ':', hl = G },
      { '==', hl = B },
      { '[*]', hl = P },
      { '=>', hl = B },
    },
  }
end

---@type BA.dashboard.Theme
return {
  id = 'tokyo_rain',
  label = 'TOKYO // NEON RAIN',

  -- TokyoNight midnight neon palette with 256-color and 16-color terminal fallbacks
  palette = {
    Normal       = { fg = '#a9b1d6', bg = '#131624', ctermfg = 146, ctermbg = 234, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#3d59a1',                 ctermfg = 62,                 cterm16_fg = 'Blue' },
    FrameGrain   = { fg = '#2a3759',                 ctermfg = 238,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#7dcfff', bold = true,    ctermfg = 117,                cterm16_fg = 'Cyan' },
    Header       = { fg = '#f7768e', bold = true,    ctermfg = 204,                cterm16_fg = 'Magenta' },
    HeaderAccent = { fg = '#7dcfff',                 ctermfg = 117,                cterm16_fg = 'Cyan' },
    Icon         = { fg = '#73daca',                 ctermfg = 115,                cterm16_fg = 'Cyan' },
    Key          = { fg = '#bb9af7', bold = true,    ctermfg = 141,                cterm16_fg = 'Magenta' },
    Desc         = { fg = '#c0caf5',                 ctermfg = 252,                cterm16_fg = 'White' },
    Title        = { fg = '#2ac3de', bold = true,    ctermfg = 44,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#565f89',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#c0caf5',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#737aa2',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#ff9e64', bold = true,    ctermfg = 215,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#526291',                 ctermfg = 61,                 cterm16_fg = 'Blue' },
    Art2         = { fg = '#2ac3de', bold = true,    ctermfg = 44,                 cterm16_fg = 'Cyan' },
    Art3         = { fg = '#f7768e', bold = true,    ctermfg = 204,                cterm16_fg = 'Magenta' },
    Art4         = { fg = '#e0af68', bold = true,    ctermfg = 179,                cterm16_fg = 'Yellow' },
    ArtDim       = { fg = '#7aa2f7',                 ctermfg = 111,                cterm16_fg = 'Blue' },
  },

  -- Cyber-blade pure-ASCII NEOVIM banner (all lines exact 49 cols)
  header = {
    { { '|\\    || =======  =====  \\      / ===== |\\     /|', hl = 'BaDashHeader' } },
    { { '||\\   || ||      /     \\ |\\    /|  |||  ||\\   /||', hl = 'BaDashHeader' } },
    { { '|| \\  || ||====  ||   ||  \\    /   |||  || \\ / ||', hl = 'BaDashKey' } },
    { { '||  \\ || ||      \\     /   \\  /    |||  ||  v  ||', hl = 'BaDashHeaderAccent' } },
    { { '||   \\|| =======  =====     \\/    ===== ||     ||', hl = 'BaDashHeaderAccent' } },
  },

  subtitle = {
    { '// ', hl = 'BaDashArt3' },
    { 'shinjuku midnight // neon rain', hl = 'BaDashTitle' },
    { ' //', hl = 'BaDashArt3' },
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
    'neon reflects clearest on wet asphalt',
    'midnight rain, zero distractions',
    'signal through the static',
    'late night commits, clean diffs',
    'electric quiet at 02:14',
  },

  -- Ambient togglable weather: crisp diagonal Tokyo midnight rain
  weather = {
    kind = 'rain',
    interval_ms = 210,
    max_particles = 12,
    spawn_chance = 0.42,
    glyphs = { '/', '/', "'", ',' },
    hls = { 'BaDashArtDim', 'BaDashArt2', 'BaDashDir' },
  },

  -- Outer cyberpunk neon rail frame anchored to window borders
  frame = {
    style = 'neon',
    anchor = 'window',
    top_label = 'TOKYO // NEON RAIN',
    bottom_label = 'shinjuku 02:14',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = neon_beam(ctx.width, ctx.top_label),
        bottom = neon_beam(ctx.width, ctx.bottom_label),
        left = function(rel)
          local is_tick = (rel % 5) == 0
          return {
            { '|', hl = 'BaDashFrame' },
            { is_tick and '>' or ':', hl = is_tick and 'BaDashFrameAccent' or 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local is_tick = (rel % 5) == 0
          return {
            { ' ', hl = 'BaDashNormal' },
            { is_tick and '<' or ':', hl = is_tick and 'BaDashFrameAccent' or 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- Independent multi-rate living neon skyline (only mutated rows redraw)
  art = {
    width = ART_WIDTH,
    layers = {
      -- Rooftop radio tower warning light (~2.2s on, 0.75s dim)
      beacon = {
        interval_ms = { 2200, 750 },
        initial_delay_ms = 1100,
        states = { '*', '.' },
      },
      -- Slanted midnight rain streaks above rooftops (~1.1s)
      sky_rain = {
        interval_ms = 1100,
        initial_delay_ms = 800,
        states = {
          { r1 = '/', r2 = '/', r3 = '/', r4 = '/' },
          { r1 = ' ', r2 = '/', r3 = "'", r4 = ' ' },
          { r1 = "'", r2 = ' ', r3 = '/', r4 = '/' },
          { r1 = '/', r2 = "'", r3 = ' ', r4 = "'" },
        },
      },
      -- Hot-magenta CYBER marquee: steady glow with occasional authentic neon flicker
      neon_cyber = {
        interval_ms = { 4400, 450, 3300, 550 },
        initial_delay_ms = 2100,
        states = { '* CYBER', '  CYBER', '* CYBER', '+ CYBER' },
      },
      -- Warm amber RAMEN & 24H signs: slower independent hum
      neon_ramen = {
        interval_ms = { 5100, 850, 3800, 700 },
        initial_delay_ms = 2900,
        states = {
          { ramen = '[RAMEN]', h24 = '24H  ' },
          { ramen = '[RAMEN]', h24 = ' 24H ' },
          { ramen = '*RAMEN*', h24 = '24H  ' },
          { ramen = '[RAMEN]', h24 = '24H *' },
        },
      },
      -- Wet street neon puddle reflections (~1.9s)
      puddles = {
        interval_ms = 1900,
        initial_delay_ms = 1500,
        states = {
          {
            p1 = '   ~ :::: ~~~ ===== ~~~ :::: ~~ == ~  ',
            p2 = '  ~~  ::  ~~  =====  ~~  ::  ~~ == ~~ ',
            p3 = '   .  ::   .   ---   .   ::   .  -  . ',
          },
          {
            p1 = '  ~  ::::  ~~ =====  ~~ ::::  ~ ==  ~ ',
            p2 = '   ~~ :: ~~   ====   ~~  :: ~~  == ~  ',
            p3 = '  .   ::  .    ---    .  ::  .   -   .',
          },
          {
            p1 = '    ~ ::: ~~~  ===== ~~  ::: ~~~ == ~ ',
            p2 = '  ~  :::  ~~  =====  ~~ :::  ~~ == ~~ ',
            p3 = '   .  :.   .   ---   .   .:   .  -  . ',
          },
          {
            p1 = '  ~~ :::: ~~  ===== ~~~ :::: ~  == ~~ ',
            p2 = '   ~  ::  ~~~ =====  ~   ::  ~~ == ~  ',
            p3 = '   .  ::   .   - -   .   ::   .  -  . ',
          },
        },
      },
    },
    render = function(s)
      return make_tokyo_frame {
        beacon = s.beacon,
        r1 = s.sky_rain.r1,
        r2 = s.sky_rain.r2,
        r3 = s.sky_rain.r3,
        r4 = s.sky_rain.r4,
        cyber = s.neon_cyber,
        ramen = s.neon_ramen.ramen,
        h24 = s.neon_ramen.h24,
        p1 = s.puddles.p1,
        p2 = s.puddles.p2,
        p3 = s.puddles.p3,
      }
    end,
  },
}
