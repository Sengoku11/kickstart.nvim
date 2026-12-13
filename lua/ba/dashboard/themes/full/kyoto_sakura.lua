-- Full-Canvas Theme: Kyoto // Spring Afternoon Hanami Picnic (Matcha & Dango under Sunlit Sakura,
-- Arched Tatsumi Bridge, Sparkling Shirakawa Canal, Gion Machiya Row, Yasaka Pagoda & Wagasa Parasol)
-- Uses the entire dashboard window as a live pure-ASCII daytime Kyoto scene around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a sunlit cedar & sakura blossom frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function kyoto_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===---*---'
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
      local hl = ch == '*' and 'BaDashArt3' or (ch == '-' and 'BaDashFrameGrain' or 'BaDashFrame')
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

  local out = { { left_cap, hl = 'BaDashFrame' } }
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
  out[#out + 1] = { right_cap, hl = 'BaDashFrame' }
  return out
end

--- Draw a graceful pure-ASCII Kyoto kimono figure (3-row body, optional 4th-row wagasa parasol).
--- Feet rest on `foot_y`, centered around `x`.
---@param canvas BA.dashboard.Canvas
---@param x integer center x (occupies x-1..x+1, or up to x+2 / x-2 with parasol)
---@param foot_y integer ground/deck row
---@param opts { robe_hl: string, obi_hl: string, parasol_hl?: string, dir?: 'r'|'l', step?: boolean }
local function draw_kimono_person(canvas, x, foot_y, opts)
  local dir = opts.dir or 'r'
  local hem = opts.step and (dir == 'r' and '/_|' or '|_\\') or '|_|'

  -- Clear a subtle 1-col halo on head/body rows so background lattice doesn't tangle into the figure
  canvas:put(x - 1, foot_y - 2, '   ', 'BaDashNormal', true)
  canvas:put(x - 1, foot_y - 1, '   ', 'BaDashNormal', true)
  canvas:put(x - 1, foot_y,     '   ', 'BaDashNormal', true)

  -- Kimono body (feet at foot_y, wide sleeves + obi at foot_y - 1, head at foot_y - 2)
  canvas:put(x - 1, foot_y,     hem,   opts.robe_hl, true)
  canvas:put(x - 1, foot_y - 1, '/ \\', opts.robe_hl, true)
  canvas:put(x,     foot_y - 1, '=',   opts.obi_hl, true)
  canvas:put(x,     foot_y - 2, 'o',   'BaDashDesc', true)

  -- Optional Kyoto wagasa paper parasol held gracefully beside the sleeve (never overwriting / or \)
  if opts.parasol_hl then
    local shaft_x = (dir == 'r') and (x + 2) or (x - 2)
    local roof_x = (dir == 'r') and (x - 1) or (x - 3)
    canvas:put(shaft_x, foot_y - 1, '|',     'BaDashArt1', true)
    canvas:put(shaft_x, foot_y - 2, '|',     'BaDashArt1', true)
    canvas:put(roof_x,  foot_y - 3, '.---.', opts.parasol_hl, true)
    canvas:put(roof_x + 2, foot_y - 3, '-',  'BaDashFrameAccent', true)
  end
end

--- Build a serene, unhurried timeline for kimono strollers crossing Tatsumi Bridge (left flank).
---@return { states: table[], intervals: integer[] }
local function build_bridge_stroll_timeline()
  local states, intervals = {}, {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end

  -- Quiet initial pause so the scene opens serene
  push({ active = false }, 7500)

  -- Pass 1 (Left -> Right): Woman in vermilion kimono + pink wagasa parasol crosses Tatsumi Bridge
  local n1 = 16
  for i = 1, n1 do
    local t = ((i - 1) / n1) * 0.50 -- 0.00 -> 0.47 (approaches & climbs to bridge crest)
    push({
      active = true, dir = 'r', t = t,
      robe_hl = 'BaDashArt4', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt3',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 420)
  end
  -- Pauses gracefully on the crest of Tatsumi Bridge admiring the sakura & canal
  push({
    active = true, dir = 'r', t = 0.50,
    robe_hl = 'BaDashArt4', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt3',
    step = false,
  }, 6500)
  for i = 1, n1 do
    local t = 0.50 + (i / n1) * 0.50 -- 0.53 -> 1.00 (strolls gently off to the right)
    push({
      active = true, dir = 'r', t = t,
      robe_hl = 'BaDashArt4', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt3',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 420)
  end

  -- Long calm empty bridge stretch
  push({ active = false }, 18000)

  -- Pass 2 (Right -> Left): Stroller in indigo kimono crosses bridge toward the weeping sakura
  local n2 = 16
  for i = 1, n2 do
    local t = 1.0 - ((i - 1) / n2) * 0.48 -- 1.00 -> 0.55
    push({
      active = true, dir = 'l', t = t,
      robe_hl = 'BaDashKimonoIndigo', obi_hl = 'BaDashFrameAccent',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 440)
  end
  push({
    active = true, dir = 'l', t = 0.52,
    robe_hl = 'BaDashKimonoIndigo', obi_hl = 'BaDashFrameAccent',
    step = false,
  }, 5200)
  for i = 1, n2 do
    local t = 0.52 - (i / n2) * 0.52 -- 0.49 -> 0.00
    push({
      active = true, dir = 'l', t = t,
      robe_hl = 'BaDashKimonoIndigo', obi_hl = 'BaDashFrameAccent',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 440)
  end

  push({ active = false }, 20000)
  return { states = states, intervals = intervals }
end

--- Build a serene timeline for kimono strollers along the Gion Machiya canal promenade (right flank).
---@return { states: table[], intervals: integer[] }
local function build_gion_stroll_timeline()
  local states, intervals = {}, {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end

  -- Calm opening
  push({ active = false }, 4000)

  -- Vignette 1: Couple strolling Right -> Left along the Gion machiya promenade
  local c_n1 = 16
  for i = 1, c_n1 do
    local t = 1.0 - ((i - 1) / c_n1) * 0.48 -- 1.00 -> 0.55
    push({
      active = true, kind = 'couple', dir = 'l', t = t,
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 420)
  end
  -- Pause together gazing at the canal blossoms
  push({ active = true, kind = 'couple', dir = 'l', t = 0.52, step = false }, 5500)
  for i = 1, c_n1 do
    local t = 0.52 - (i / c_n1) * 0.52 -- 0.49 -> 0.00
    push({
      active = true, kind = 'couple', dir = 'l', t = t,
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 420)
  end

  push({ active = false }, 15000)

  -- Vignette 2: Stroller in matcha kimono walks Left -> Gion teahouse noren doorway and steps inside
  local n_in = 12
  for i = 1, n_in do
    local t = (i - 1) / (n_in - 1)
    push({
      active = true, kind = 'to_teahouse', dir = 'r', t = t,
      robe_hl = 'BaDashArt2', obi_hl = 'BaDashArt4',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 440)
  end
  push({
    active = true, kind = 'to_teahouse', dir = 'r', t = 1.0,
    robe_hl = 'BaDashArt2', obi_hl = 'BaDashArt4', step = false,
  }, 900)

  push({ active = false }, 16000)

  -- Vignette 3: Woman in sakura-pink kimono with crimson parasol steps out of the teahouse & strolls right
  push({
    active = true, kind = 'from_teahouse', dir = 'r', t = 0.0,
    robe_hl = 'BaDashArt3', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt4',
    step = false,
  }, 1200)
  local n_out = 18
  for i = 1, n_out do
    local t = i / n_out
    push({
      active = true, kind = 'from_teahouse', dir = 'r', t = t,
      robe_hl = 'BaDashArt3', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt4',
      step = (math.floor((i - 1) / 2) % 2 == 1),
    }, 420)
  end

  push({ active = false }, 14000)
  return { states = states, intervals = intervals }
end

local BRIDGE_STROLL = build_bridge_stroll_timeline()
local GION_STROLL = build_gion_stroll_timeline()

--- Draw a graceful pure-ASCII Kyoto heron (aosagi / white egret) gliding, landing, wading, or catching fish.
--- `x` is the center of the bird's body, `foot_y` is the shallow canal water row.
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param foot_y integer
---@param st table heron state
local function draw_heron(canvas, x, foot_y, st)
  local pose = st.pose or 'stand'
  if pose == 'glide_up' then
    canvas:put(x - 5, foot_y - 3, ' \\       / ', 'BaDashDesc', true)
    canvas:put(x - 4, foot_y - 2, " '-<o)--' ",  'BaDashFooter', true)
    canvas:put(x - 1, foot_y - 2, '<o',          'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 2, '<',           'BaDashFrameAccent', true)
    canvas:put(x + 2, foot_y - 1, '\\',          'BaDashArt1', true)
  elseif pose == 'glide_flat' then
    canvas:put(x - 5, foot_y - 2, ' .--<o)--. ', 'BaDashFooter', true)
    canvas:put(x - 4, foot_y - 2, '.--',         'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 2, '<o',          'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 2, '<',           'BaDashFrameAccent', true)
    canvas:put(x + 2, foot_y - 1, '\\',          'BaDashArt1', true)
  elseif pose == 'flare' then
    canvas:put(x - 5, foot_y - 3, ' \\  <o  / ', 'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 3, '<',           'BaDashFrameAccent', true)
    canvas:put(x - 4, foot_y - 2, " '-/\\-' ",   'BaDashFooter', true)
    canvas:put(x - 2, foot_y - 1, ' | | ',       'BaDashArt1', true)
  elseif pose == 'splash' then
    canvas:put(x - 5, foot_y - 3, ' \\  <o  / ', 'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 3, '<',           'BaDashFrameAccent', true)
    canvas:put(x - 3, foot_y - 2, " '  \\  ' ",  'BaDashFooter', true)
    canvas:put(x,     foot_y - 2, '\\',          'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 1, ' (___> ',     'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 4, foot_y,     ' ~ *     * ~ ', 'BaDashDesc', true)
    canvas:put(x - 3, foot_y,     '~',           'BaDashArtDim', true)
    canvas:put(x,     foot_y,     '| |',         'BaDashArt1', true)
    canvas:put(x + 7, foot_y,     '~',           'BaDashArtDim', true)
  elseif pose == 'stand' or pose == 'one_leg' then
    canvas:put(x - 3, foot_y - 3, ' <o ',        'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 3, '<',           'BaDashFrameAccent', true)
    canvas:put(x - 1, foot_y - 2, ' \\ ',        'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 1, ' (___> ',     'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 2, foot_y,     '~     ~',     'BaDashArtDim', true)
    if pose == 'one_leg' then
      canvas:put(x + 1, foot_y, '|', 'BaDashArt1', true)
    else
      canvas:put(x, foot_y, '| |', 'BaDashArt1', true)
    end
  elseif pose == 'crouch' then
    -- Low stalking crouch aimed at a silver fish glint in the shallow water
    canvas:put(x - 5, foot_y - 2, ' <o__ ',      'BaDashDesc', true)
    canvas:put(x - 4, foot_y - 2, '<',           'BaDashFrameAccent', true)
    canvas:put(x - 2, foot_y - 1, ' (___> ',     'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 6, foot_y,     ' ~.~       ~ ', 'BaDashArtDim', true)
    canvas:put(x - 5, foot_y,     '~.~',         'BaDashHeader', true) -- shimmering fish ripple
    canvas:put(x,     foot_y,     '| |',         'BaDashArt1', true)
  elseif pose == 'strike' then
    -- Lightning-fast plunge into the water with bright splash
    canvas:put(x - 3, foot_y - 2, ' _ ',         'BaDashDesc', true)
    canvas:put(x - 4, foot_y - 1, ' / (___> ',   'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 6, foot_y,     ' *v*       ~ ', 'BaDashDesc', true)
    canvas:put(x - 4, foot_y,     'v',           'BaDashFrameAccent', true)
    canvas:put(x,     foot_y,     '| |',         'BaDashArt1', true)
    canvas:put(x + 4, foot_y,     '~',           'BaDashArtDim', true)
  elseif pose == 'catch_a' or pose == 'catch_b' then
    -- Lifts head proudly with a wriggling silver fish held in its golden beak!
    local fish = (pose == 'catch_a') and '><>' or '<><'
    canvas:put(x - 6, foot_y - 3, ' ' .. fish .. '<o ', 'BaDashHeader', true)
    canvas:put(x - 2, foot_y - 3, '<o',          'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 3, '<',           'BaDashFrameAccent', true)
    canvas:put(x - 1, foot_y - 2, ' \\ ',        'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 1, ' (___> ',     'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 5, foot_y,     ' ~ ~      ~ ', 'BaDashArtDim', true)
    canvas:put(x,     foot_y,     '| |',         'BaDashArt1', true)
  elseif pose == 'swallow' then
    -- Tilts head skyward swallowing the fish
    canvas:put(x - 2, foot_y - 3, ' ^o ',        'BaDashDesc', true)
    canvas:put(x - 1, foot_y - 3, '^',           'BaDashFrameAccent', true)
    canvas:put(x - 1, foot_y - 2, ' \\ ',        'BaDashDesc', true)
    canvas:put(x - 2, foot_y - 1, ' (___> ',     'BaDashDesc', true)
    canvas:put(x + 3, foot_y - 1, '>',           'BaDashFooter', true)
    canvas:put(x - 2, foot_y,     '~     ~',     'BaDashArtDim', true)
    canvas:put(x,     foot_y,     '| |',         'BaDashArt1', true)
  end
end

--- Build a long, meditative timeline for a Kyoto heron gliding down to the Shirakawa canal,
--- staying motionless for ~90s while occasionally catching fish, then lifting back into the sky.
---@return { states: table[], intervals: integer[] }
local function build_heron_timeline()
  local states, intervals = {}, {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end

  -- 1. Calm open canal on launch before the heron glides down
  push({ active = false }, 6000)

  -- 2. Graceful glide down from the upper-right spring sky to the shallow canal
  local glide_steps = {
    { dx = 22, dy = -12, pose = 'glide_up'   },
    { dx = 18, dy = -10, pose = 'glide_flat' },
    { dx = 14, dy = -8,  pose = 'glide_up'   },
    { dx = 10, dy = -6,  pose = 'glide_flat' },
    { dx = 7,  dy = -4,  pose = 'glide_up'   },
    { dx = 4,  dy = -3,  pose = 'glide_flat' },
    { dx = 2,  dy = -2,  pose = 'flare'      },
    { dx = 0,  dy = -1,  pose = 'flare'      },
    { dx = 0,  dy = 0,   pose = 'splash'     },
  }
  for i, gs in ipairs(glide_steps) do
    push({ active = true, dx = gs.dx, dy = gs.dy, pose = gs.pose }, (i >= 7) and 480 or 420)
  end

  -- 3. Long serene motionless stay in the sparkling canal (~25s)
  push({ active = true, dx = 0, dy = 0, pose = 'stand'   }, 14000)
  push({ active = true, dx = 0, dy = 0, pose = 'one_leg' }, 11000)

  -- 4. First fish catch: tense crouch -> lightning strike -> wriggling silver fish -> swallow
  push({ active = true, dx = 0, dy = 0, pose = 'stand'   }, 1400)
  push({ active = true, dx = 0, dy = 0, pose = 'crouch'  }, 2400)
  push({ active = true, dx = 0, dy = 0, pose = 'strike'  }, 450)
  push({ active = true, dx = 0, dy = 0, pose = 'catch_a' }, 950)
  push({ active = true, dx = 0, dy = 0, pose = 'catch_b' }, 950)
  push({ active = true, dx = 0, dy = 0, pose = 'swallow' }, 950)

  -- 5. Another long meditative stay (~34s)
  push({ active = true, dx = 0, dy = 0, pose = 'stand'   }, 16000)
  push({ active = true, dx = 0, dy = 0, pose = 'one_leg' }, 18000)

  -- 6. Second fish catch
  push({ active = true, dx = 0, dy = 0, pose = 'stand'   }, 1400)
  push({ active = true, dx = 0, dy = 0, pose = 'crouch'  }, 2400)
  push({ active = true, dx = 0, dy = 0, pose = 'strike'  }, 450)
  push({ active = true, dx = 0, dy = 0, pose = 'catch_a' }, 950)
  push({ active = true, dx = 0, dy = 0, pose = 'catch_b' }, 950)
  push({ active = true, dx = 0, dy = 0, pose = 'swallow' }, 950)

  -- 7. Calm resting stretch before lifting off (~24s)
  push({ active = true, dx = 0, dy = 0, pose = 'stand'   }, 24000)

  -- 8. Takeoff back into the sunlit spring sky
  local lift_steps = {
    { dx = 0,  dy = 0,   pose = 'splash'     },
    { dx = -1, dy = -1,  pose = 'flare'      },
    { dx = -3, dy = -3,  pose = 'glide_up'   },
    { dx = -6, dy = -5,  pose = 'glide_flat' },
    { dx = -10, dy = -7, pose = 'glide_up'   },
    { dx = -14, dy = -9, pose = 'glide_flat' },
    { dx = -19, dy = -12, pose = 'glide_up'  },
  }
  for i, ls in ipairs(lift_steps) do
    push({ active = true, dx = ls.dx, dy = ls.dy, pose = ls.pose }, (i <= 2) and 480 or 420)
  end

  -- 9. Peaceful empty river before the heron returns
  push({ active = false }, 20000)

  return { states = states, intervals = intervals }
end

local HERON_TIMELINE = build_heron_timeline()

---@type BA.dashboard.Theme
return {
  id = 'kyoto_sakura',
  label = 'KYOTO // HANAMI',

  -- Crisp sunlit Kyoto April afternoon: clear spring sky blue, bright sakura pink, ceremonial matcha green & warm cedar
  palette = {
    Normal       = { fg = '#eef2f5', bg = '#1a2d3d', ctermfg = 255, ctermbg = 236, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#a87d56',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    FrameGrain   = { fg = '#3f5c73',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#f7d16a', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#fff7fa', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#ffb3c6',                 ctermfg = 218,                cterm16_fg = 'Magenta' },
    Icon         = { fg = '#7ad16b',                 ctermfg = 113,                cterm16_fg = 'Green' },
    Key          = { fg = '#f7d16a', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#f7f4ee',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#7ad16b', bold = true,    ctermfg = 113,                cterm16_fg = 'Green' },
    Dir          = { fg = '#6f8fa6',                 ctermfg = 67,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#ebf0f5',                 ctermfg = 254,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#9cb6c9',                 ctermfg = 109,                cterm16_fg = 'Grey' },
    Special      = { fg = '#7ad16b', bold = true,    ctermfg = 113,                cterm16_fg = 'Green' },
    Art1         = { fg = '#bd8b5e',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#7ad16b', bold = true,    ctermfg = 113,                cterm16_fg = 'Green' },
    Art3         = { fg = '#ffb0c4', bold = true,    ctermfg = 218,                cterm16_fg = 'Magenta' },
    Art4         = { fg = '#e35d67', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#72d0e0',                 ctermfg = 80,                 cterm16_fg = 'Cyan' },
    KimonoIndigo = { fg = '#8fa8f2', bold = true,    ctermfg = 111,                cterm16_fg = 'Blue' },
  },

  -- Clean pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashTitle' } },
  },

  subtitle = {
    { '* ', hl = 'BaDashArt3' },
    { 'gion shirakawa // spring matcha & sakura', hl = 'BaDashFooter' },
    { ' *', hl = 'BaDashArt2' },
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
    'warm spring sun, frothy green matcha by the shirakawa',
    'petals drift across sparkling water under tatsumi bridge',
    'swallows glide past yasaka pagoda in the april breeze',
    'hanami dango, open wagasa parasol, and weeping sakura',
    'five petals per second along the sunlit stone canal',
  },

  -- Ambient togglable weather: sunlit fluttering pink & blush cherry blossom petals
  weather = {
    kind = 'leaves',
    interval_ms = 430,
    max_particles = 10,
    spawn_chance = 0.30,
    glyphs = { ',', '`', "'", '*', '.' },
    hls = { 'BaDashArt3', 'BaDashDesc', 'BaDashArt3', 'BaDashHeader' },
  },

  -- Sunlit cedar & sakura blossom outer frame anchored near the window borders
  frame = {
    style = 'kyoto_hanami',
    anchor = 'window',
    top_label = 'KYOTO // HANAMI',
    bottom_label = 'shirakawa canal // spring matcha & sakura',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', ':', ',', '|' }
      return {
        rail_width = 3,
        top = kyoto_beam(ctx.width, '+==', '==+', ctx.top_label),
        bottom = kyoto_beam(ctx.width, '+==', '==+', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = (ch == ',') and 'BaDashArt3' or 'BaDashFrameGrain'
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = (ch == ',') and 'BaDashArt3' or 'BaDashFrameGrain'
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE DAYTIME KYOTO SPRING HANAMI SCENE WITH 3 DEPTH PLANES:
  --   1. Background: Clear spring sun, puffy drifting clouds & gliding swallows; ancient weeping sakura + Tatsumi bridge (left);
  --                  sunlit Yasaka Pagoda rising behind Gion plaster-and-cedar machiya townhouses (right).
  --   2. Midground:  Sparkling turquoise Kyoto Shirakawa canal with drifting hanaikada petal rafts & sunlit glints.
  --   3. Foreground: Woven hanami picnic mat spanning the bottom bank with steaming green matcha chawan, bamboo whisk,
  --                  3-color hanami dango skewers, lacquered jubako bento & leaning crimson Kyoto wagasa parasol!
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Weeping cherry blossom strands swaying gently in the warm April breeze (~2.2s)
      boughs = {
        interval_ms = 2200,
        initial_delay_ms = 1200,
        states = { 1, 2, 3, 2 },
      },
      -- Sparkling turquoise canal ripples & drifting pink hanaikada petal rafts (~1.9s)
      canal = {
        interval_ms = 1900,
        initial_delay_ms = 1400,
        states = { 0, 2, 4, 6, 8, 10, 12, 14 },
      },
      -- Drifting white spring clouds, gliding swallows & gentle sunlit shimmer (~3.4s)
      sky = {
        interval_ms = 3400,
        initial_delay_ms = 1800,
        states = {
          { drift = 0, bird1 = 'v',   bird2 = '~v~', ray = '|' },
          { drift = 2, bird1 = '~v~', bird2 = 'v',   ray = ':' },
          { drift = 4, bird1 = 'v',   bird2 = '~v~', ray = '|' },
          { drift = 2, bird1 = '~v~', bird2 = 'v',   ray = ':' },
        },
      },
      -- Delicate hot steam curling up from the green matcha chawan bowl (~1.6s)
      matcha = {
        interval_ms = 1600,
        initial_delay_ms = 900,
        states = {
          { s1 = '  (  )  ', s2 = '   )  ( ' },
          { s1 = '   )  ( ', s2 = '  (  )  ' },
          { s1 = '  ( )   ', s2 = '   ) (  ' },
          { s1 = '   ) (  ', s2 = '  ( )   ' },
        },
      },
      -- Kimono strollers gracefully crossing arched Tatsumi Bridge (left flank)
      stroll_l = {
        interval_ms = BRIDGE_STROLL.intervals,
        initial_delay_ms = BRIDGE_STROLL.intervals[1],
        states = BRIDGE_STROLL.states,
      },
      -- Kimono strollers & couples along the Gion machiya canal promenade (right flank)
      stroll_r = {
        interval_ms = GION_STROLL.intervals,
        initial_delay_ms = GION_STROLL.intervals[1],
        states = GION_STROLL.states,
      },
      -- Kyoto heron (aosagi) gliding down into the Shirakawa canal, staying ~90s & catching fish
      heron = {
        interval_ms = HERON_TIMELINE.intervals,
        initial_delay_ms = HERON_TIMELINE.intervals[1],
        states = HERON_TIMELINE.states,
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local bphase = s.boughs or 1
      local cshift = s.canal or 0
      local sky = s.sky or { drift = 0, bird1 = 'v', bird2 = '~v~', ray = '|' }
      local sway = (bphase == 1 and 0) or (bphase == 2 and 1) or (bphase == 3 and 0) or -1

      local left_space = mask and (mask.left - 3) or math.floor(W * 0.26)
      local right_start = mask and (mask.right + 4) or math.floor(W * 0.74)
      local right_space = W - right_start + 1

      local picnic_top = H - 4
      local river_bot = picnic_top - 2
      local river_top = math.max(18, river_bot - 5)

      -- 0. BRIGHT SPRING AFTERNOON SKY: Radiant Sun, Drifting White Cumulus Clouds & Gliding Swallows!
      if H >= 22 and W >= 80 then
        -- Soft drifting white spring cumulus cloud above the center-right sky
        local cx = math.floor(W * 0.48) + sky.drift
        if cx + 14 < W - 20 then
          canvas:put(cx + 2, 1, '.--~~~--.', 'BaDashDesc')
          canvas:put(cx,     2, '(   ~   ~  )', 'BaDashDesc')
          canvas:put(cx + 1, 3, '\'---~~~---\'', 'BaDashFooter')
        end
        -- Second smaller puff cloud drifting above the far right
        local cx2 = math.min(W - 22, right_start + 3 + math.floor(sky.drift / 2))
        if cx2 > cx + 16 then
          canvas:put(cx2 + 1, 2, '.-~~-.', 'BaDashDesc')
          canvas:put(cx2,     3, '(  ~  )', 'BaDashDesc')
          canvas:put(cx2 + 1, 4, '\'----\'', 'BaDashFooter')
        end
        -- Warm radiant April sun glowing softly in the upper-right sky
        local sun_x = W - 10
        canvas:put(sun_x + 1, 1, '\\ ' .. sky.ray .. ' /', 'BaDashFrameAccent', true)
        canvas:put(sun_x,     2, '-( O )-', 'BaDashFrameAccent', true)
        canvas:put(sun_x + 1, 3, '/ ' .. sky.ray .. ' \\', 'BaDashFrameAccent', true)
        -- Two tiny spring swallows gliding gracefully through the sunny sky
        canvas:put(right_start + 5 + sky.drift, 7, sky.bird1, 'BaDashFooter')
        canvas:put(right_start + 9 + sky.drift, 6, sky.bird2, 'BaDashFooter')
      end

      -- 1. LEFT BACKGROUND: GRAND SUNLIT WEEPING SAKURA TREE & ARCHED WOODEN TATSUMI FOOTBRIDGE!
      if left_space >= 24 and H >= 24 then
        -- Thick gnarled warm cherry trunk rooted solidly on the grassy far-left embankment
        local tr_bot = river_top - 2
        for y = 7, tr_bot - 1 do
          local bend = (y < 11) and 2 or ((y < 16) and 1 or 0)
          local bark = (y % 2 == 0) and '|::|' or '| ||'
          canvas:put(2 + bend, y, bark, 'BaDashArt1', true)
        end
        canvas:put(1, tr_bot, '/|::|\\', 'BaDashArt1', true)

        -- Sweeping heavy main branch arching organically from trunk across the top-left spring sky!
        canvas:put(5,  6, '====----.__', 'BaDashArt1', true)
        canvas:put(14, 5, '---===---.__', 'BaDashArt1', true)
        canvas:put(24, 4, '--===--.', 'BaDashArt1', true)
        canvas:put(7,  8, '\\___---.__', 'BaDashArt1', true)

        -- Lush multi-layered sunlit sakura blossom canopy rooted on the sweeping branches
        local can_w = math.min(left_space + 10, 48)
        local row1 = '~~~**~*@*~~**~*~~**~~~*~~**~*~~**~~~*~~**~*~~**~'
        local row2 = '  **~~*  ***~~*  **~~*  ***~~*  **~~*  *~~*     '
        canvas:put(2, 1, row1:sub(1, can_w), 'BaDashArt3')
        canvas:put(2, 2, row2:sub(1, can_w), 'BaDashHeader')
        canvas:put(3, 3, ' *~**~   **~~*   *~**~   **~~*   *~*  ', 'BaDashArt3')
        canvas:put(5, 4, '  *~~**  *~~*   *~~**  *~~*   ', 'BaDashHeader')
        canvas:put(8, 5, '   **~~*   **~~*   *~* ', 'BaDashArt3')
        canvas:put(10, 6, '  *~~*   **~~*  *~*  ', 'BaDashHeader')
        canvas:put(12, 7, '   **~   *~~*   *   ', 'BaDashArt3')
        canvas:put(16, 8, '  *~~*   **~  ', 'BaDashArt3')

        -- Graceful weeping sakura blossom curtains swaying in the sunny April breeze
        local strands = {
          { x = 11, y0 = 9,  len = 8 },
          { x = 16, y0 = 9,  len = 7 },
          { x = 22, y0 = 8,  len = 8 },
          { x = 28, y0 = 6,  len = 9 },
          { x = 33, y0 = 5,  len = 7 },
        }
        for _, st in ipairs(strands) do
          if st.x <= left_space - 2 then
            for k = 0, st.len - 1 do
              local sy = st.y0 + k
              if sy < river_top - 4 then
                local sx = st.x + math.floor((k * sway) / 3)
                if sx >= 2 and sx <= left_space - 1 then
                  local ch = (k % 3 == 0) and '*' or ((k % 3 == 1) and ',' or "'")
                  local hl = (k % 2 == 0) and 'BaDashArt3' or 'BaDashHeader'
                  canvas:put(sx, sy, ch, hl)
                end
              end
            end
          end
        end

        -- Iconic Sunlit Arched Wooden Kyoto Footbridge (Gion Tatsumi Bridge) with bronze giboshi finials!
        local br_x = math.max(9, left_space - 26)
        local br_w = math.min(25, left_space - br_x)
        local br_y = river_top - 4
        if br_w >= 25 and br_y >= 16 then
          -- Sunlit arched cedar handrail (21 cols) with brass giboshi post caps, balusters (23) & bridge deck (25)
          canvas:put(br_x + 2, br_y,     'o----.=========.----o', 'BaDashArt1', true)
          canvas:put(br_x + 2, br_y,     'o', 'BaDashFrameAccent', true)
          canvas:put(br_x + 22, br_y,    'o', 'BaDashFrameAccent', true)
          canvas:put(br_x + 1, br_y + 1, '| |  | | | | | | |  | |', 'BaDashArt1', true)
          canvas:put(br_x,     br_y + 2, '/' .. string.rep('=', 23) .. '\\', 'BaDashFrame', true)
          -- Wooden pilings resting in the clear shallow canal
          canvas:put(br_x + 3,  br_y + 3, '||', 'BaDashFrameGrain', true)
          canvas:put(br_x + 11, br_y + 3, '||', 'BaDashFrameGrain', true)
          canvas:put(br_x + 20, br_y + 3, '||', 'BaDashFrameGrain', true)

          -- Kimono stroller crossing Tatsumi Bridge (clips cleanly within the left flank)
          local sl = s.stroll_l
          if sl and sl.active then
            local x0 = math.max(7, br_x - 4)
            local x1 = left_space - 1
            local sx = math.floor(x0 + (x1 - x0) * (sl.t or 0) + 0.5)
            if sx >= 6 and sx <= left_space - 1 then
              -- Follow the gentle arch of Tatsumi Bridge (feet on deck; slight 1-row lift at center crest)
              local on_bridge = (sx >= br_x and sx <= br_x + 24)
              local on_crest = (sx >= br_x + 5 and sx <= br_x + 19)
              local foot_y = on_crest and (br_y + 1) or (on_bridge and (br_y + 2) or (river_top - 2))
              draw_kimono_person(canvas, sx, foot_y, {
                robe_hl = sl.robe_hl,
                obi_hl = sl.obi_hl,
                parasol_hl = sl.parasol_hl,
                dir = sl.dir,
                step = sl.step,
              })
            end
          end
        end
      end

      -- 2. RIGHT BACKGROUND: SUNLIT YASAKA PAGODA RISING BEHIND DAYTIME GION MACHIYA TOWNHOUSES!
      if right_space >= 24 and H >= 24 then
        local bank_y = river_top - 1
        local mach_top = bank_y - 7

        -- 2a. Sunlit 5-tier Yasaka Pagoda (Hokan-ji) rising warmly behind the tiled Gion roofs
        local px = right_start + math.max(10, math.floor((right_space - 17) * 0.62))
        px = math.min(px, W - 18)
        local py = math.max(4, mach_top - 11)
        if px >= right_start + 4 and mach_top - py >= 10 then
          canvas:put(px + 8, py,     '+', 'BaDashFrameAccent', true)
          canvas:put(px + 8, py + 1, '|', 'BaDashFrameAccent', true)
          canvas:put(px + 7, py + 2, '/^\\', 'BaDashArt1', true)
          canvas:put(px + 5, py + 3, '/=====\\', 'BaDashArt1', true)
          canvas:put(px + 6, py + 4, '|:::|', 'BaDashDesc', true)
          canvas:put(px + 4, py + 5, '/=======\\', 'BaDashArt1', true)
          canvas:put(px + 5, py + 6, '|  :  |', 'BaDashDesc', true)
          canvas:put(px + 3, py + 7, '/=========\\', 'BaDashArt1', true)
          canvas:put(px + 4, py + 8, '|  :::  |', 'BaDashDesc', true)
          canvas:put(px + 2, py + 9, '/===========\\', 'BaDashArt1', true)
          canvas:put(px + 3, py + 10, '|  _   _  |', 'BaDashDesc', true)
          canvas:put(px + 1, py + 11, '/=============\\', 'BaDashArt1', true)
        end

        -- 2b. Daytime Gion Machiya Townhouses: sunlit clay roofs, crisp white shikkui plaster & shaded cedar lattice!
        local mx1 = right_start + 2
        local mw = math.min(36, W - mx1 - 1)
        if mw >= 24 then
          -- Sunlit cherry blossom cluster peeking over the courtyard garden wall beside the machiya
          canvas:put(mx1 - 1, mach_top + 1, '.--**-.', 'BaDashArt3')
          canvas:put(mx1 - 2, mach_top + 2, '(*  * *)', 'BaDashHeader')

          -- Left Machiya Tea-House (exact 18 cols: m1 .. m1 + 17)
          local m1 = mx1 + 2
          canvas:put(m1 + 1, mach_top,     '.--------------.', 'BaDashFooter', true)
          canvas:put(m1,     mach_top + 1, '/================\\', 'BaDashFooter', true)
          -- White traditional shikkui plaster 2nd-floor wall + cedar window vents
          canvas:put(m1 + 1, mach_top + 2, '|  [==]   [==]  |', 'BaDashDesc', true)
          canvas:put(m1 + 4, mach_top + 2, '[==]', 'BaDashFrameGrain', true)
          canvas:put(m1 + 11, mach_top + 2, '[==]', 'BaDashFrameGrain', true)
          canvas:put(m1,     mach_top + 3, '/================\\', 'BaDashFooter', true)
          -- 1st floor: warm sunlit cedar siding, shaded koushi lattice & fluttering crimson Kyoto noren!
          canvas:put(m1 + 1, mach_top + 4, '| |::::| ====   |', 'BaDashArt1', true)
          canvas:put(m1 + 4, mach_top + 4, '::::', 'BaDashFrameGrain', true)
          canvas:put(m1 + 10, mach_top + 4, '====', 'BaDashArt4', true)
          canvas:put(m1 + 1, mach_top + 5, '| |::::| |  |   |', 'BaDashArt1', true)
          canvas:put(m1 + 4, mach_top + 5, '::::', 'BaDashFrameGrain', true)
          canvas:put(m1 + 10, mach_top + 5, (bphase % 2 == 0) and '|  |' or '/  /', 'BaDashArt4', true)
          canvas:put(m1 + 1, mach_top + 6, '| |____| |  |   |', 'BaDashArt1', true)

          -- Right Machiya House (exact 16 cols: m2 .. m2 + 15)
          local m2 = m1 + 18
          if m2 + 15 <= W - 1 then
            canvas:put(m2 + 1, mach_top + 1, '.------------.', 'BaDashFooter', true)
            canvas:put(m2,     mach_top + 2, '/==============\\', 'BaDashFooter', true)
            canvas:put(m2 + 1, mach_top + 3, '| [==]   [==] |', 'BaDashDesc', true)
            canvas:put(m2 + 3, mach_top + 3, '[==]', 'BaDashFrameGrain', true)
            canvas:put(m2 + 10, mach_top + 3, '[==]', 'BaDashFrameGrain', true)
            canvas:put(m2,     mach_top + 4, '/==============\\', 'BaDashFooter', true)
            canvas:put(m2 + 1, mach_top + 5, '|  |:::| |::| |', 'BaDashArt1', true)
            canvas:put(m2 + 5, mach_top + 5, ':::', 'BaDashFrameGrain', true)
            canvas:put(m2 + 11, mach_top + 5, '::', 'BaDashFrameGrain', true)
            canvas:put(m2 + 1, mach_top + 6, '|  |___| |__| |', 'BaDashArt1', true)
          end

          -- Kimono strollers & couples walking along the sunlit Gion machiya canal promenade
          local sr = s.stroll_r
          if sr and sr.active then
            local prom_l = right_start + 2
            local prom_r = W - 3
            local door_x = m1 + 11 -- crimson noren teahouse entrance
            local foot_y = bank_y - 1 -- standing cleanly on top of the stone canal embankment
            local function draw_clipped(px_k, opts_k)
              if px_k >= prom_l + 1 and px_k <= prom_r - 1 then
                draw_kimono_person(canvas, px_k, foot_y, opts_k)
              end
            end

            if sr.kind == 'couple' then
              local gx = math.floor(prom_l + (prom_r - prom_l) * (sr.t or 0) + 0.5)
              -- Woman in sakura-pink kimono with crimson parasol + companion in indigo kimono beside her
              draw_clipped(gx, {
                robe_hl = 'BaDashArt3', obi_hl = 'BaDashFrameAccent', parasol_hl = 'BaDashArt4',
                dir = sr.dir, step = sr.step,
              })
              draw_clipped(gx + 6, {
                robe_hl = 'BaDashKimonoIndigo', obi_hl = 'BaDashFrameAccent',
                dir = sr.dir, step = not sr.step,
              })
            elseif sr.kind == 'to_teahouse' then
              local gx = math.floor(prom_l + (door_x - prom_l) * (sr.t or 0) + 0.5)
              draw_clipped(gx, {
                robe_hl = sr.robe_hl, obi_hl = sr.obi_hl, parasol_hl = sr.parasol_hl,
                dir = sr.dir, step = sr.step,
              })
            elseif sr.kind == 'from_teahouse' then
              local gx = math.floor(door_x + (prom_r - door_x) * (sr.t or 0) + 0.5)
              draw_clipped(gx, {
                robe_hl = sr.robe_hl, obi_hl = sr.obi_hl, parasol_hl = sr.parasol_hl,
                dir = sr.dir, step = sr.step,
              })
            end
          end
        end
      end

      -- 3. MIDGROUND: SPARKLING DAYTIME KYOTO SHIRAKAWA CANAL (turquoise water + sunlit glints + pink petal rafts!)
      local mon_l = mask and (mask.left - 1) or nil
      local mon_r = mask and (mask.right + 1) or nil
      local mon_bot = mask and mask.bottom or 0
      ---@param y integer
      ---@param fn fun(x: integer)
      local function river_row_iter(y, fn)
        for x = 1, W do
          if not (mon_l and mon_r and y <= mon_bot and x >= mon_l and x <= mon_r) then
            fn(x)
          end
        end
      end

      -- Sunlit stone canal embankment wall right beneath Tatsumi bridge & Gion machiya townhouses
      river_row_iter(river_top - 1, function(x)
        local ch = (x % 4 == 0) and '+' or '='
        canvas:put(x, river_top - 1, ch, 'BaDashFooter', true)
      end)

      -- Sparkling clear daytime turquoise river carrying pink hanaikada petal rafts & sunny white glints
      local water_pats = {
        '  ~~~   *,*   ~~~~   .   ~~~  ',
        ' ~~~  ,   ~~~  *,*   ~~~   .  ',
        '   ~~~~   *  ~~~   ,,   ~~~~  ',
        '  ~~   *,*   ~~~   .   ~~~    ',
        ' ~~~   ,   ~~~~   *   ~~   .  ',
      }
      for ry = river_top, river_bot do
        local pat = water_pats[((ry - river_top) % #water_pats) + 1]
        local row_off = cshift + (ry - river_top) * 5
        river_row_iter(ry, function(x)
          local ch = pat:sub(((x - 1 + row_off) % #pat) + 1, ((x - 1 + row_off) % #pat) + 1)
          if ch ~= ' ' then
            local hl = (ch == '*' or ch == ',') and 'BaDashArt3'
              or (ch == '.' and 'BaDashDesc' or 'BaDashArtDim')
            canvas:put(x, ry, ch, hl)
          end
        end)
      end

      -- Fresh spring green grassy embankment & sunlit stone coping right behind the foreground picnic mat!
      local near_bank_y = river_bot + 1
      river_row_iter(near_bank_y, function(x)
        local ch = (x % 5 == 0) and ',' or ((x % 3 == 0) and '.' or '=')
        local hl = (ch == '=') and 'BaDashFooter' or 'BaDashArt2'
        canvas:put(x, near_bank_y, ch, hl, true)
      end)

      -- 3B. KYOTO HERON (AOSAGI): Glides down into the sparkling right-flank canal, stands still & catches fish!
      local hs = s.heron
      if hs and hs.active and right_space >= 24 and H >= 24 then
        local base_x = right_start + math.max(9, math.min(16, math.floor(right_space * 0.34)))
        local base_y = river_bot - 1
        local hx = base_x + (hs.dx or 0)
        local hy = base_y + (hs.dy or 0)
        if hx >= right_start + 5 and hx <= W - 6 and hy >= 4 and hy <= river_bot then
          draw_heron(canvas, hx, hy, hs)
        end
      end

      -- 4. FOREGROUND: SUNLIT WOVEN HANAMI PICNIC MAT UNDER THE SAKURA (cleanly below the menu!)
      river_row_iter(picnic_top, function(x)
        canvas:put(x, picnic_top, '=', 'BaDashArt4', true)
      end)
      for py = picnic_top + 1, H do
        local pat = (py % 2 == 0) and '---===---===---===---===---===' or '  .    ,     .      *    .    '
        river_row_iter(py, function(x)
          local ch = pat:sub(((x - 1 + py * 3) % #pat) + 1, ((x - 1 + py * 3) % #pat) + 1)
          local hl = (ch == '*' or ch == ',') and 'BaDashArt3' or 'BaDashFrameGrain'
          canvas:put(x, py, ch, hl, true)
        end)
      end

      -- 4a. LEFT FOREGROUND PICNIC: STEAMING GREEN MATCHA CHAWAN + BAMBOO CHASEN WHISK + 3-COLOR HANAMI DANGO!
      if left_space >= 24 and H >= 24 then
        local tray_x = 3
        local tray_y = H - 1
        local tray_w = math.min(33, left_space - 3)
        if tray_w >= 26 then
          local bx = tray_x + 2
          local by = tray_y - 4
          for cy = by + 1, tray_y - 1 do
            canvas:put(tray_x, cy, string.rep(' ', tray_w), 'BaDashNormal', true)
          end
          -- Warm cedar tea tray resting cleanly on the woven hanami picnic mat
          canvas:put(tray_x,     tray_y,     '.' .. string.rep('-', tray_w - 2) .. '.', 'BaDashArt1', true)
          canvas:put(tray_x - 1, tray_y + 1, '/' .. string.rep('=', tray_w) .. '\\', 'BaDashArt1', true)

          -- Delicate curling hot matcha steam rising above the bowl
          canvas:put(bx + 2, by - 2, s.matcha.s1, 'BaDashFooter', true)
          canvas:put(bx + 2, by - 1, s.matcha.s2, 'BaDashDesc', true)
          -- Hand-thrown stoneware CHAWAN bowl filled with vibrant frothy GREEN MATCHA!
          canvas:put(bx + 1, by,     '.---------.', 'BaDashDesc', true)
          canvas:put(bx,     by + 1, '/ ~~~~~~~~~ \\', 'BaDashDesc', true)
          canvas:put(bx + 2, by + 1, '~~~~~~~~~', 'BaDashArt2', true) -- VIBRANT CEREMONIAL GREEN MATCHA!
          canvas:put(bx,     by + 2, '|  ~~~~~~~  |', 'BaDashFooter', true)
          canvas:put(bx + 3, by + 2, '~~~~~~~', 'BaDashArt2', true)
          canvas:put(bx + 1, by + 3, '\\_________/', 'BaDashFooter', true)
          canvas:put(bx + 2, by + 4, '\'=======\'', 'BaDashArt1', true)

          -- Traditional bamboo CHASEN (matcha tea whisk) resting right beside the matcha bowl!
          local wx = bx + 14
          canvas:put(wx,     by + 1, '\\|/', 'BaDashFrameAccent', true)
          canvas:put(wx,     by + 2, '|||', 'BaDashArt1', true)
          canvas:put(wx,     by + 3, '|-|', 'BaDashArt1', true)
          canvas:put(wx,     by + 4, '\'-\'', 'BaDashFrame', true)

          -- Iconic 3-color HANAMI DANGO skewers (pink sakura, snow-white, matcha-green!) on a small ceramic plate!
          local dx = wx + 5
          if dx + 10 <= tray_x + tray_w - 1 then
            canvas:put(dx,     by + 2, '(o)(o)(o)--', 'BaDashArt1', true)
            canvas:put(dx,     by + 2, '(o)', 'BaDashArt3', true) -- pink sakura dango
            canvas:put(dx + 3, by + 2, '(o)', 'BaDashDesc', true) -- white dango
            canvas:put(dx + 6, by + 2, '(o)', 'BaDashArt2', true) -- green matcha dango!
            canvas:put(dx,     by + 3, '(o)(o)(o)--', 'BaDashArt1', true)
            canvas:put(dx,     by + 3, '(o)', 'BaDashArt3', true)
            canvas:put(dx + 3, by + 3, '(o)', 'BaDashDesc', true)
            canvas:put(dx + 6, by + 3, '(o)', 'BaDashArt2', true)
            canvas:put(dx - 1, by + 4, '.----------.', 'BaDashDesc', true)
          end
        end
      end

      -- 4b. RIGHT FOREGROUND PICNIC: STACKED LACQUERED JUBAKO BENTO BOX + OPEN VERMILION KYOTO WAGASA PARASOL!
      if right_space >= 24 and H >= 24 then
        local fx = right_start + 3
        local fy = H - 1

        -- Stacked traditional Kyoto lacquered JUBAKO picnic bento box + chopsticks
        if fx + 14 < W - 15 then
          for cy = fy - 3, fy do
            canvas:put(fx - 1, cy, string.rep(' ', 14), 'BaDashNormal', true)
          end
          canvas:put(fx + 1, fy - 4, '.----------.', 'BaDashArt4', true)
          canvas:put(fx,     fy - 3, '|====++====|', 'BaDashArt4', true)
          canvas:put(fx + 5, fy - 3, '++', 'BaDashFrameAccent', true) -- gold silk ribbon knot
          canvas:put(fx,     fy - 2, '|----||----|', 'BaDashFooter', true)
          canvas:put(fx + 5, fy - 2, '||', 'BaDashFrameAccent', true)
          canvas:put(fx,     fy - 1, '|====||====|', 'BaDashArt4', true)
          canvas:put(fx + 5, fy - 1, '||', 'BaDashFrameAccent', true)
          canvas:put(fx,     fy,     '\'----------\'', 'BaDashFooter', true)
          canvas:put(fx + 1, fy + 1, '==========', 'BaDashArt1', true)
        end

        -- Open sunlit vermilion Kyoto WAGASA paper parasol leaning gracefully on the right corner of the picnic mat!
        local ux = W - 18
        local uy = H - 6
        if ux >= right_start + 15 then
          canvas:put(ux + 7, uy,     '.---.', 'BaDashFrameAccent', true)
          canvas:put(ux + 3, uy + 1, '.--\' / | \\ \'--.', 'BaDashArt4', true)
          canvas:put(ux + 1, uy + 2, '.\'  /  | |  \\  \'.', 'BaDashArt4', true)
          canvas:put(ux,     uy + 3, '\'---+--+--+--+---\'', 'BaDashArt4', true)
          canvas:put(ux + 4, uy + 3, '+', 'BaDashFrameAccent', true)
          canvas:put(ux + 7, uy + 3, '+', 'BaDashFrameAccent', true)
          canvas:put(ux + 10, uy + 3, '+', 'BaDashFrameAccent', true)
          canvas:put(ux + 13, uy + 3, '+', 'BaDashFrameAccent', true)
          -- Slender bamboo parasol handle leaning gently onto the woven picnic mat
          canvas:put(ux + 9,  uy + 4, '\\', 'BaDashArt1', true)
          canvas:put(ux + 10, uy + 5, '\\', 'BaDashArt1', true)
          canvas:put(ux + 11, uy + 6, '\\_', 'BaDashArt1', true)
        end
      end
    end,
  },
}
