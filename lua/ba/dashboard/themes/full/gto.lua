-- Full-Canvas Theme: GTO // Great Teacher Onizuka (1999 Cel-Anime Key Visual // Holy Forest Academy)
-- Single unified 1999 anime summer cerulean sky background (#2f6ea4 — ZERO multicolor bg patches!),
-- sculpted directly from the iconic Studio Pierrot GTO key visual composition:
--   - Upper Sky: Towering multi-layered pure-white & warm-cream summer cumulus clouds with cel-blue
--     shaded undersides, drifting cirrus wisps, and an overhanging summer tree canopy in the top-right
--   - Midground: Wide sunlit cream-and-terracotta Holy Forest Academy (Kissho Gakuen) with rooftop
--     chain-link fence, tall terracotta brick central clock tower, columned entrance portico, and
--     3 compact floors of shimmering blue-glass windows with fluttering white curtains
--   - Left Foreground: Lush emerald campus tree, terracotta brick school gate wall & wrought-iron fence,
--     and continuous sunlit courtyard paving & curb sweeping across the entire bottom of the screen
--   - Right Foreground Hero (3/4 view): Eikichi Onizuka (spiky bleached-blonde hair, dark cool shades
--     with sparkle glint, crooked grin, smoking cigarette with curling white smoke ribbon, crisp pure-white
--     GTO suit, dark shirt & crimson tie) straddling his massive Fireball crimson-and-tangerine
--     Kawasaki ZII (Z750RS) with round chrome headlight, sculpted 4-cyl headers, dual chrome megaphone
--     mufflers, and detailed spoked wheels!
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a stylish 1999 GTO anime frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function gto_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '====--====!'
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
      local hl = ch == '!' and 'BaDashArt4' or (ch == '-' and 'BaDashArt3' or 'BaDashFrame')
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
    out[#out + 1] = { plaque, hl = 'BaDashArt3' }
    vim.list_extend(out, fill(right_n, left_n))
  else
    vim.list_extend(out, fill(inner, 0))
  end
  out[#out + 1] = { right_cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Draw a realistic compact Holy Forest Academy classroom window bay (`7 cols x 3 rows`)
--- `kind`: 'glare' | 'curtain' | 'students' | 'plain'
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param y integer
---@param kind string
---@param phase integer
local function draw_school_bay(canvas, x, y, kind, phase)
  canvas:put(x, y,     '+=====+', 'BaDashInk', true)
  canvas:put(x, y + 1, '|', 'BaDashInk', true)
  canvas:put(x + 6, y + 1, '|', 'BaDashInk', true)
  canvas:put(x, y + 2, '+-----+', 'BaDashCream', true)

  if kind == 'curtain' then
    local c = (phase % 2 == 0) and '~~' or '~ '
    canvas:put(x + 1, y + 1, c .. '|#/', 'BaDashGlass', true)
    canvas:put(x + 1, y + 1, c, 'BaDashCloud', true)
    canvas:put(x + 3, y + 1, '|', 'BaDashInk', true)
    canvas:put(x + 5, y + 1, '/', 'BaDashCloud', true)
  elseif kind == 'students' then
    local s = (phase % 2 == 0) and '\\o|o/' or ' o|o '
    canvas:put(x + 1, y + 1, s, 'BaDashArt3', true)
    canvas:put(x + 3, y + 1, '|', 'BaDashInk', true)
  elseif kind == 'glare' then
    canvas:put(x + 1, y + 1, '#/|#/', 'BaDashGlass', true)
    canvas:put(x + 2, y + 1, '/', 'BaDashCloud', true)
    canvas:put(x + 3, y + 1, '|', 'BaDashInk', true)
    canvas:put(x + 5, y + 1, '/', 'BaDashCloud', true)
  else
    canvas:put(x + 1, y + 1, '##|##', 'BaDashGlass', true)
    canvas:put(x + 3, y + 1, '|', 'BaDashInk', true)
  end
end

---@type BA.dashboard.Theme
return {
  id = 'gto',
  label = 'GTO // HOLY FOREST ACADEMY',

  -- ICONIC 1999 GTO CEL-ANIME KEY VISUAL PALETTE:
  -- Single unified summer cerulean sky background (#2f6ea4 — ZERO multicolor bg patches!),
  -- calibrated so BOTH glowing pure-white/cream/blonde highlights AND dark cel-ink outlines pop crisply!
  palette = {
    Normal       = { fg = '#f7f9fc', bg = '#2f6ea4', ctermfg = 231, ctermbg = 25,  cterm16_fg = 'White',      cterm16_bg = 'Blue' },
    Frame        = { fg = '#c4e0f7', bold = true,    ctermfg = 153,                cterm16_fg = 'Cyan' },
    FrameGrain   = { fg = '#6ea8d9',                 ctermfg = 74,                 cterm16_fg = 'Cyan' },
    FrameAccent  = { fg = '#ff4d2e', bold = true,    ctermfg = 203,                cterm16_fg = 'Red' },
    Header       = { fg = '#ff4d2e', bold = true,    ctermfg = 203,                cterm16_fg = 'Red' },
    HeaderAccent = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Icon         = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#ffffff', bold = true,    ctermfg = 231,                cterm16_fg = 'White' },
    Title        = { fg = '#ff9248', bold = true,    ctermfg = 209,                cterm16_fg = 'Yellow' },
    Dir          = { fg = '#b8dcf7',                 ctermfg = 153,                cterm16_fg = 'Cyan' },
    File         = { fg = '#ffffff',                 ctermfg = 231,                cterm16_fg = 'White' },
    Footer       = { fg = '#d6ecfc',                 ctermfg = 195,                cterm16_fg = 'White' },
    Special      = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#ff8533', bold = true,    ctermfg = 208,                cterm16_fg = 'Yellow' },
    Art2         = { fg = '#90c7f2', bold = true,    ctermfg = 117,                cterm16_fg = 'Cyan' },
    Art3         = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#ff3824', bold = true,    ctermfg = 196,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#3da844', bold = true,    ctermfg = 71,                 cterm16_fg = 'Green' },

    -- Pure-foreground 1999 cel-anime color tokens (ALL inherit Normal.bg — ZERO bg patches!)
    Cloud        = { fg = '#ffffff', bold = true,    ctermfg = 231,                cterm16_fg = 'White' },
    CloudWarm    = { fg = '#fff1c9', bold = true,    ctermfg = 230,                cterm16_fg = 'Yellow' },
    CloudShade   = { fg = '#8ec5f0',                 ctermfg = 117,                cterm16_fg = 'Cyan' },
    Cream        = { fg = '#f5dfb3', bold = true,    ctermfg = 223,                cterm16_fg = 'Yellow' },
    Skin         = { fg = '#f2b89b', bold = true,    ctermfg = 216,                cterm16_fg = 'White' },
    Sand         = { fg = '#e3be86',                 ctermfg = 180,                cterm16_fg = 'Yellow' },
    Brick        = { fg = '#e87e48', bold = true,    ctermfg = 173,                cterm16_fg = 'Red' },
    BrickDark    = { fg = '#b55028', bold = true,    ctermfg = 130,                cterm16_fg = 'DarkRed' },
    Chrome       = { fg = '#dcecf7', bold = true,    ctermfg = 195,                cterm16_fg = 'White' },
    Glass        = { fg = '#153a5e', bold = true,    ctermfg = 17,                 cterm16_fg = 'DarkBlue' },
    Ink          = { fg = '#0b141e', bold = true,    ctermfg = 232,                cterm16_fg = 'Black' },
    Shades       = { fg = '#ffaa22', bold = true,    ctermfg = 214,                cterm16_fg = 'Yellow' },
    LeafBright   = { fg = '#78e05c', bold = true,    ctermfg = 113,                cterm16_fg = 'Green' },
    LeafDark     = { fg = '#1e6e30', bold = true,    ctermfg = 22,                 cterm16_fg = 'DarkGreen' },
    Tangerine    = { fg = '#ff7b29', bold = true,    ctermfg = 208,                cterm16_fg = 'Yellow' },
  },

  -- Bold 1999 GTO anime title-card NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____  _____  _   _  ___  __   __       ', hl = 'BaDashArt4' } },
    { { '| \\ | || ____|/  _  \\| | | ||_ _||  \\ /  |      ', hl = 'BaDashTangerine' } },
    { { '|  \\| ||  _|  | | | || | | | | | | |\\ /| |      ', hl = 'BaDashArt3' } },
    { { '| |\\  || |___ | |_| |\\ \\_/ /_| |_| | v | |      ', hl = 'BaDashCloudWarm' } },
    { { '|_| \\_||_____|\\_____/ \\___/|_____|_|   |_|      ', hl = 'BaDashCloud' } },
  },

  subtitle = {
    { '/// ', hl = 'BaDashArt4' },
    { 'GREAT TEACHER ONIZUKA', hl = 'BaDashCloud' },
    { ' // ', hl = 'BaDashTangerine' },
    { 'LESSON 01', hl = 'BaDashArt3' },
    { ' ///', hl = 'BaDashArt4' },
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
    weather  = '~',
  },

  startup_icon = '! ',

  quotes = {
    'onizuka, 22 years old, single. nice to meet you!',
    'class 3-4 is in session -- ship clean code!!',
    'never give up on a broken build!!',
    'late for homeroom again -- full throttle on the z2',
    'a great teacher teaches by doing',
  },

  -- Ambient togglable weather: warm summer breeze wisps & sunlit leaves
  weather = {
    kind = 'wind',
    interval_ms = 460,
    max_particles = 5,
    spawn_chance = 0.14,
    glyphs = { '~', '-', '.' },
    hls = { 'BaDashCloud', 'BaDashCloudShade', 'BaDashLeafBright' },
  },

  -- Bold 1999 GTO anime graphic frame
  frame = {
    style = 'gto_1999',
    anchor = 'window',
    top_label = 'GTO // HOLY FOREST ACADEMY',
    bottom_label = 'E. ONIZUKA, 22 // KAWASAKI ZII',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', '#', '|', '=' }
      return {
        rail_width = 3,
        top = gto_beam(ctx.width, '[GTO]', '[3-4]', ctx.top_label),
        bottom = gto_beam(ctx.width, '[ZII]', '[GTO]', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = ch == '=' and 'BaDashArt4' or (ch == '#' and 'BaDashArt3' or 'BaDashFrameGrain')
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = ch == '=' and 'BaDashArt4' or (ch == '#' and 'BaDashArt3' or 'BaDashFrameGrain')
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- 1999 GTO KEY VISUAL SCENE:
  -- Towering summer cumulus clouds, Holy Forest Academy midground, brick school gate,
  -- overhanging summer foliage, sunlit courtyard, and BIG foreground Onizuka on his Kawasaki ZII!
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Calm, unhurried Onizuka character animation (~71s loop, >80% chill idle!):
      --   idle -> reach & drag -> tilt head up & exhale smoke while holding cig in hand ->
      --   casual ash flick -> put cig back -> long idle -> anime shades push-up -> long idle ->
      --   second relaxed smoke beat -> idle
      onizuka = (function()
        local intervals = {
          14000, -- 1: calm idle
          650,   -- 2: reach hand up to cig
          1250,  -- 3: slow drag (ember flares bright)
          1100,  -- 4: tilt head up & exhale 1 (hand holds cig at chest)
          1100,  -- 5: head up & exhale 2
          1100,  -- 6: head up & exhale 3
          1050,  -- 7: head up & exhale 4 (smoke fades)
          550,   -- 8: head lowers, flick ash (dot 1)
          550,   -- 9: ash drifts down (dot 2)
          650,   -- 10: return cig to mouth
          17500, -- 11: long chill idle
          550,   -- 12: hand rises toward temple
          1150,  -- 13: classic anime shades push-up + glint!
          550,   -- 14: hand lowers back to pocket
          15000, -- 15: long chill idle
          600,   -- 16: reach hand up
          1150,  -- 17: slow drag
          1100,  -- 18: head up & exhale 1
          1100,  -- 19: head up & exhale 2
          1050,  -- 20: head up & exhale 3
          650,   -- 21: return cig to mouth
          9500,  -- 22: chill idle before loop
        }
        local states = {
          { pose = 'idle' },
          { pose = 'reach' },
          { pose = 'drag' },
          { pose = 'exhale', step = 1 },
          { pose = 'exhale', step = 2 },
          { pose = 'exhale', step = 3 },
          { pose = 'exhale', step = 4 },
          { pose = 'ash',    step = 1 },
          { pose = 'ash',    step = 2 },
          { pose = 'reach' },
          { pose = 'idle' },
          { pose = 'shades_pre' },
          { pose = 'shades_up' },
          { pose = 'shades_pre' },
          { pose = 'idle' },
          { pose = 'reach' },
          { pose = 'drag' },
          { pose = 'exhale', step = 1 },
          { pose = 'exhale', step = 2 },
          { pose = 'exhale', step = 4 },
          { pose = 'reach' },
          { pose = 'idle' },
        }
        return {
          interval_ms = intervals,
          initial_delay_ms = intervals[1],
          states = states,
        }
      end)(),
      -- Onizuka's subtle ember pulse & sparse rising wisps (~1.3s)
      smoke = {
        interval_ms = { 1300, 1200, 1200, 950, 1100, 1300 },
        initial_delay_ms = 750,
        states = {
          { ember = '*', e_hl = 'BaDashArt4',      drift = 0,  s1 = '~', s2 = '(', s3 = ')', s4 = '(', s5 = ')', s6 = '.' },
          { ember = '+', e_hl = 'BaDashArt3',      drift = -1, s1 = '~', s2 = ')', s3 = '(', s4 = ')', s5 = '(', s6 = '~' },
          { ember = '*', e_hl = 'BaDashArt4',      drift = 0,  s1 = '(', s2 = ')', s3 = '(', s4 = ')', s5 = '.', s6 = ' ' },
          { ember = '#', e_hl = 'BaDashArt4',      drift = -1, s1 = '~', s2 = '(', s3 = ')', s4 = '(', s5 = '~', s6 = '.' },
          { ember = '*', e_hl = 'BaDashTangerine', drift = -1, s1 = ')', s2 = '(', s3 = ')', s4 = '(', s5 = '~', s6 = '.' },
          { ember = 'o', e_hl = 'BaDashTangerine', drift = 0,  s1 = '~', s2 = ')', s3 = '(', s4 = ')', s5 = '.', s6 = ' ' },
        },
      },
      -- Rare shades glint, summer breeze sway, classroom curtains & occasional ZII throttle blip (~28s cycle)
      campus = {
        interval_ms = { 8500, 550, 9200, 380, 460, 580, 7800 },
        initial_delay_ms = 2400,
        states = {
          { glint = false, puff = '  ', rumble = '     ', blip = false, phase = 0 },
          { glint = true,  puff = '~ ', rumble = 'vrm..', blip = false, phase = 1 },
          { glint = false, puff = '  ', rumble = '     ', blip = false, phase = 0 },
          { glint = false, puff = '~ ', rumble = 'VRM!!', blip = true,  phase = 1 },
          { glint = false, puff = 'o~', rumble = 'BRAAP', blip = true,  phase = 1 },
          { glint = false, puff = ' ~', rumble = 'vrm..', blip = false, phase = 0 },
          { glint = false, puff = '  ', rumble = '     ', blip = false, phase = 1 },
        },
      },
      -- Continuous free-drifting summer sky clouds (gliding smoothly across the entire width!)
      clouds = {
        interval_ms = 650,
        initial_delay_ms = 400,
        states = (function()
          local st = {}
          for i = 0, 239 do
            st[#st + 1] = { shift = i }
          end
          return st
        end)(),
      },
      -- Rare long-distance flying baseball from the left courtyard soaring all the way right (~6.5s calm!)
      baseball = {
        interval_ms = { 6500, 320, 300, 260, 260, 260, 260, 260, 260, 280, 320 },
        initial_delay_ms = 2200,
        states = {
          { step = 0 },  -- calm idle in the left courtyard
          { step = 1 },  -- wind-up
          { step = 2 },  -- throw / launch to the right!
          { step = 3 },  -- rocketing up from courtyard
          { step = 4 },  -- rising past clock tower
          { step = 5 },  -- clearing roofline into blue sky
          { step = 6 },  -- soaring above NEOVIM (left-center)
          { step = 7 },  -- apex high in summer clouds
          { step = 8 },  -- gliding across right summer sky
          { step = 9 },  -- sailing far over right wing
          { step = 10 }, -- distant dot fading into the right sky
        },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local oz = s.onizuka or { pose = 'idle' }
      local sm = s.smoke or { ember = '*', e_hl = 'BaDashArt4', drift = 0, s1 = '~', s2 = '(', s3 = ')', s4 = '(', s5 = ')', s6 = '.' }
      local cp = s.campus or { glint = false, puff = '  ', rumble = '     ', blip = false, phase = 0 }
      local cl = s.clouds or { shift = 0 }
      local bb = s.baseball or { step = 0 }

      local left_end = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local full_scene = (left_end >= 32 and right_space >= 38 and H >= 32)

      local cshift = cl.shift or 0

      if not full_scene then
        if W >= 40 and H >= 6 then
          local c1 = ((4 + cshift) % (W + 12)) - 8
          local c2 = ((math.floor(W * 0.6) + cshift * 2) % (W + 14)) - 10
          if c1 >= 1 and c1 + 7 <= W then canvas:put(c1, 1, '.-~~~-.', 'BaDashCloud', true) end
          if c2 >= 1 and c2 + 8 <= W then canvas:put(c2, 2, '.-~~~~-.', 'BaDashCloud', true) end
        end
        return
      end

      -- =========================================================================
      -- 0. PROPER PERSPECTIVE ANCHORS:
      --    - Midground Sky, Holy Forest Academy & Brick Gate stay UP at `y = 1..35`
      --      for true 3D depth & proper scale relative to foreground Onizuka!
      --    - Foreground Road expands WIDE/DEEP (`curb_y .. H`) right under the menu
      --      all the way down to the bottom & across to the Kawasaki ZII's tires!
      -- =========================================================================
      local sc_roof  = 14
      local sc_base  = 28

      -- Unbroken full-width sidewalk curb directly below BOTH the brick gate and dashboard quote!
      local curb_y   = math.min(H - 3, math.max(36, mask and (mask.bottom + 1) or 36))
      -- Reduce oversized sidewalk apron by 2 rows on tall terminals (`180x50`, `210x55`)
      -- to double the right schoolyard baseball field (`2 -> 4` rows) & open the left courtyard!
      local gate_shift = math.min(2, math.max(0, curb_y - 36))
      local gate_top = 26 + gate_shift
      local gate_bot = 35 + gate_shift

      local road_h   = H - curb_y -- 3 rows on 156x43, 8-10 rows on 180x50 / 210x55
      local road_mid = math.min(H - 1, curb_y + math.max(2, math.floor(road_h * 0.55)))
      local road_bot = H

      -- Clock tower anchors right next to the left edge of the menu (`left_end`)
      local tx = math.max(19, left_end - 13)
      -- Brick gate pillar & wall scale cleanly in front of the left wing
      local gate_x1  = 11
      local pillar_x = math.min(tx - 8, 22)
      if pillar_x < 17 then pillar_x = 17 end
      local gate_w = pillar_x - gate_x1
      local rsx = right_start + 2

      -- Bike anchors cleanly in close right foreground (tires at `H - 2`, shadow at `H - 1`)
      local bz_w = 43
      local bz_x = math.max(right_start - 2, W - bz_w)
      local bz_y = H - 27

      local function put_y(x, y, text, hl)
        if y >= 1 and y <= H then
          canvas:put(x, y, text, hl, true)
        end
      end

      -- Clipped sky helper so freely drifting clouds glide smoothly past `1..W`, behind
      -- Holy Forest Academy, behind the clock tower & behind the top-right tree canopy!
      local function put_sky(x, y, text, hl)
        if y < 1 or y >= sc_roof then return end
        local len = #text
        local x1 = math.max(1, x)
        local x2 = math.min(W, x + len - 1)
        if x1 > x2 then return end
        local slice = text:sub(x1 - x + 1, x2 - x + 1)
        canvas:put(x1, y, slice, hl, true)
      end

      -- =========================================================================
      -- 1. FREELY DRIFTING 1999 ANIME SUMMER CUMULUS CLOUDS & PARALLAX CIRRUS
      --    (Gliding continuously across the entire sky width `1..W`, wrapping smoothly!)
      -- =========================================================================
      local cb = sc_roof - 2 -- y = 12
      local sky_span = W + 44
      local function wrap_x(base_x, speed)
        return ((base_x + math.floor(cshift * speed) + 34) % sky_span) - 34
      end

      -- 1a. Towering sculpted summer thunderhead drifting steadily across the sky (`speed = 1.0`)
      local cx = wrap_x(math.max(11, math.floor(tx * 0.52)), 1.0)
      put_sky(cx + 5,  cb - 11, '.-~~~~-.', 'BaDashCloud')
      put_sky(cx + 2,  cb - 10, '.-~        ~-.', 'BaDashCloud')
      put_sky(cx + 4,  cb - 10, '........', 'BaDashCloudWarm')
      put_sky(cx,      cb - 9,  '.~              ~-.', 'BaDashCloud')
      put_sky(cx + 3,  cb - 9,  '::::::::', 'BaDashCloudWarm')
      put_sky(cx + 12, cb - 9,  '::::', 'BaDashCloudShade')
      put_sky(cx - 2,  cb - 8,  '(                  ~-.', 'BaDashCloud')
      put_sky(cx + 1,  cb - 8,  ':::::::', 'BaDashCloudWarm')
      put_sky(cx + 10, cb - 8,  '~~~~~~', 'BaDashCloudShade')
      put_sky(cx - 4,  cb - 7,  '.-~                     ~-.', 'BaDashCloud')
      put_sky(cx,      cb - 7,  ':::::::::', 'BaDashCloudWarm')
      put_sky(cx + 11, cb - 7,  '~~~~~~~~~', 'BaDashCloudShade')
      put_sky(cx - 5,  cb - 6,  '(  ::::::::::  ~~~~~~~~~~~~~)', 'BaDashCloud')
      put_sky(cx - 2,  cb - 6,  '::::::::::', 'BaDashCloudWarm')
      put_sky(cx + 10, cb - 6,  '~~~~~~~~~~~~~', 'BaDashCloudShade')
      put_sky(cx - 6,  cb - 5,  '(~~~~:::::::::~~~~~~~~~~~~~~~~~~)', 'BaDashCloud')
      put_sky(cx - 1,  cb - 5,  ':::::::::', 'BaDashCloudWarm')
      put_sky(cx + 8,  cb - 5,  '~~~~~~~~~~~~~~~~~~', 'BaDashCloudShade')
      put_sky(cx - 5,  cb - 4,  '~~~~~=====~~~~~~~~~~~~~~~~~~~~~=~', 'BaDashCloudShade')
      put_sky(cx,      cb - 3,  '.-~~~~~~-.   .-~~~~-.', 'BaDashCloudWarm')
      put_sky(cx - 2,  cb - 2,  '(  ::::::  )-(  ::::  )', 'BaDashCloudWarm')
      put_sky(cx - 3,  cb - 1,  '~~~~====~~~~~~~~====~~~~', 'BaDashCloudShade')

      -- 1b. Secondary puffy cumulus cloud drifting freely at its own pace (`speed = 0.7`)
      local lcx = wrap_x(2, 0.7)
      put_sky(lcx + 2, cb - 7, '.-~~~-.', 'BaDashCloud')
      put_sky(lcx,     cb - 6, '(  ::::  ~-.', 'BaDashCloud')
      put_sky(lcx + 3, cb - 6, '::::', 'BaDashCloudWarm')
      put_sky(lcx,     cb - 5, '(   ~~~~~~~~)', 'BaDashCloud')
      put_sky(lcx + 4, cb - 5, '~~~~~~~~', 'BaDashCloudShade')
      put_sky(lcx + 1, cb - 4, '~~~~~~~~~~~', 'BaDashCloudShade')
      put_sky(lcx + 2, cb - 3, '.--~~~~~~~--.', 'BaDashCloudWarm')
      put_sky(lcx + 1, cb - 2, '~~~~~~~~~~~~~~~', 'BaDashCloudShade')

      -- 1c. Right-side sunlit cumulus bank drifting across the sky (`speed = 0.85`)
      local rcx = wrap_x(rsx, 0.85)
      put_sky(rcx + 2, 5,  '---~~===~~---', 'BaDashCloud')
      put_sky(rcx,     6,  '~~~           ~~~', 'BaDashCloudShade')
      put_sky(rcx + 2, 9,  '.-~~~~-.', 'BaDashCloudWarm')
      put_sky(rcx,     10, '(  ::::  ~-.', 'BaDashCloudWarm')
      put_sky(rcx,     11, '~~~~~~~~~~~~~~~', 'BaDashCloudShade')
      put_sky(rcx,     12, '=======~~~~~~~~~~~', 'BaDashCloudWarm')

      -- 1d. Faster high-altitude summer cirrus wisps gliding across the top sky (`speed = 1.5`)
      local mid_x = math.floor(W / 2)
      local top_c1 = wrap_x(math.max(left_end + 1, mid_x - 28), 1.5)
      put_sky(top_c1,     1, '.-~~~~-.         .-~~~-.', 'BaDashCloud')
      put_sky(top_c1 - 2, 2, '(  ::::  ~-._   (  :::  ~-.', 'BaDashCloud')
      put_sky(top_c1 + 1, 2, '::::', 'BaDashCloudWarm')
      put_sky(top_c1 + 17, 2, ':::', 'BaDashCloudWarm')
      put_sky(top_c1,     3, '~~~~~~~~~~~     ~~~~~~~~~~~', 'BaDashCloudShade')

      local top_c2 = wrap_x(math.min(W - 46, mid_x + 12), 1.3)
      put_sky(top_c2 + 4, 1, '---~~~===---', 'BaDashCloud')
      put_sky(top_c2,     2, '.-~~~         ~~~-.', 'BaDashCloudWarm')
      put_sky(top_c2 + 2, 3, '~~~~~~~~~~~~~~~~~', 'BaDashCloudShade')

      -- Soft distant summer horizon haze along the roofline
      put_sky(1, cb, string.rep('~', tx - 1), 'BaDashCloudShade')

      -- Distant soaring summer birds gliding gently across the upper sky
      local b1 = wrap_x(8, 1.2)
      local b2 = wrap_x(rsx + 4, 0.9)
      put_sky(b1,     2, 'v', 'BaDashInk')
      put_sky(b1 + 3, 3, '^', 'BaDashInk')
      put_sky(b2,     3, 'v', 'BaDashInk')

      -- =========================================================================
      -- 2. OVERHANGING LUSH SUMMER TREE CANOPY IN TOP-RIGHT CORNER (`y = 1..9`)
      -- =========================================================================
      local tr_x = W - 27
      put_y(tr_x + 4,  1, '@@@###%%%@@@###%%%@@@###', 'BaDashLeafDark')
      put_y(tr_x + 6,  1, '%%%   ###   %%%   ###', 'BaDashLeafBright')
      put_y(tr_x + 1,  2, '@@##%%%@@@###%%%@@@###%%%@@', 'BaDashLeafDark')
      put_y(tr_x + 3,  2, '%%  @@@  %%%  ###  %%%  @@', 'BaDashLeafBright')
      put_y(tr_x + 5,  3, '@@@###%%%@@\\  /@@###%%%@@', 'BaDashArtDim')
      put_y(tr_x + 7,  3, '###   %%%   \\/', 'BaDashLeafBright')
      put_y(tr_x + 16, 3, '\\  /', 'BaDashInk')
      put_y(tr_x + 10, 4, '@@###%%%@\\ /@@###%%%', 'BaDashLeafDark')
      put_y(tr_x + 12, 4, '###  %%%', 'BaDashLeafBright')
      put_y(tr_x + 19, 4, '\\ /', 'BaDashInk')
      put_y(tr_x + 14, 5, '@@###%%%/@@###%%%', 'BaDashArtDim')
      put_y(tr_x + 21, 5, '//', 'BaDashInk')
      put_y(tr_x + 16, 5, '###', 'BaDashLeafBright')
      put_y(tr_x + 18, 6, '@@###%%%@@###', 'BaDashLeafDark')
      put_y(tr_x + 20, 6, '###  %%%', 'BaDashLeafBright')
      put_y(tr_x + 21, 7, '@@###%%%@@', 'BaDashArtDim')
      put_y(tr_x + 23, 7, '###  %%%', 'BaDashLeafBright')
      put_y(tr_x + 24, 8, '@@###%%', 'BaDashLeafDark')
      put_y(tr_x + 25, 8, '###%%', 'BaDashLeafBright')
      put_y(tr_x + 26, 9, '@@@', 'BaDashArtDim')

      -- =========================================================================
      -- 3. MIDGROUND: HOLY FOREST ACADEMY (KISSHO GAKUEN) — DYNAMICALLY TILED!
      --    Left Wing (1 .. tx-1) + Tall Brick Clock Tower (tx .. tx+12)
      --    + Right Wing continuing behind Onizuka (rsx .. W)
      -- =========================================================================
      local lw_w = tx - 1

      -- 3a. LEFT WING (`x = 1 .. tx - 1`, `y = sc_roof - 1 .. sc_base`)
      put_y(1, sc_roof - 1, string.rep('x|', math.floor(lw_w / 2)), 'BaDashFrame')
      put_y(1, sc_roof, string.rep('=', lw_w), 'BaDashCream')
      for y = sc_roof + 1, sc_base - 1 do
        put_y(1, y, string.rep(':', lw_w), 'BaDashSand')
      end
      -- Dynamic classroom bays & vertical structural pilasters across full left wing!
      local bay_i = 0
      for bx = 1, tx - 8, 9 do
        bay_i = bay_i + 1
        local k3 = (bay_i % 2 == 0) and 'curtain' or 'glare'
        local k2 = (bay_i == 3) and 'students' or ((bay_i % 2 == 0) and 'curtain' or 'glare')
        local k1 = (bay_i == 1) and 'plain' or 'glare'
        draw_school_bay(canvas, bx, sc_roof + 1, k3, cp.phase)
        draw_school_bay(canvas, bx, sc_roof + 5, k2, cp.phase)
        draw_school_bay(canvas, bx, sc_roof + 9, k1, cp.phase)
        if bx + 8 <= lw_w then
          for y = sc_roof + 1, sc_base - 1 do
            put_y(bx + 7, y, '||', 'BaDashCream')
          end
        end
      end
      put_y(1, sc_roof + 4,  string.rep('=', lw_w), 'BaDashCream')
      put_y(1, sc_roof + 8,  string.rep('=', lw_w), 'BaDashCream')
      put_y(1, sc_roof + 12, string.rep('=', lw_w), 'BaDashSand')

      -- 3b. TALL TERRACOTTA BRICK CENTRAL CLOCK TOWER (`tx .. tx+12`, `sc_roof-3 .. sc_base`)
      put_y(tx, sc_roof - 3, '+===========+', 'BaDashCream')
      for y = sc_roof - 2, sc_base - 4 do
        put_y(tx, y, '|###########|', 'BaDashBrick')
        put_y(tx, y, '|', 'BaDashCream')
        put_y(tx + 12, y, '|', 'BaDashCream')
      end
      -- Crisp white circular clock face at the top of the brick tower
      put_y(tx + 4, sc_roof - 2, '.---.', 'BaDashCloud')
      put_y(tx + 4, sc_roof - 1, '( | )', 'BaDashCloud')
      put_y(tx + 6, sc_roof - 1, '/', 'BaDashInk')
      put_y(tx + 4, sc_roof,     '\'---\'', 'BaDashCloud')
      put_y(tx + 1, sc_roof + 1, '===========', 'BaDashCream')
      -- Vertical tall stairwell windows
      for wy = sc_roof + 2, sc_base - 6 do
        if wy == sc_roof + 5 then
          put_y(tx + 2, wy, '=========', 'BaDashCream')
        else
          put_y(tx + 3, wy, '|#|#|#|', 'BaDashGlass')
          put_y(tx + 3, wy, '|', 'BaDashCream')
          put_y(tx + 5, wy, '|', 'BaDashCream')
          put_y(tx + 7, wy, '|', 'BaDashCream')
          put_y(tx + 9, wy, '|', 'BaDashCream')
        end
      end
      -- Flat-roofed columned main entrance portico (`sc_base - 4 .. sc_base`)
      put_y(tx - 1, sc_base - 4, '+=============+', 'BaDashCloud')
      put_y(tx - 1, sc_base - 3, '|===KISSHO====|', 'BaDashCream')
      put_y(tx + 3, sc_base - 3, 'KISSHO', 'BaDashBrickDark')
      put_y(tx,     sc_base - 2, '|| |##|##| ||', 'BaDashCream')
      put_y(tx + 4, sc_base - 2, '##|##', 'BaDashGlass')
      put_y(tx,     sc_base - 1, '|| |##|##| ||', 'BaDashCream')
      put_y(tx + 4, sc_base - 1, '##|##', 'BaDashGlass')
      put_y(tx - 1, sc_base,     '/=============\\', 'BaDashCloud')

      -- 3c. RIGHT WING OF HOLY FOREST ACADEMY (dynamically tiled behind Onizuka, `rsx .. W`)
      local rw_w = W - rsx + 1
      put_y(rsx, sc_roof - 1, string.rep('x|', math.floor(rw_w / 2)), 'BaDashFrame')
      put_y(rsx, sc_roof, string.rep('=', rw_w), 'BaDashCream')
      for y = sc_roof + 1, sc_base - 1 do
        put_y(rsx, y, string.rep(':', rw_w), 'BaDashSand')
      end
      local rbi = 0
      for bx = rsx + 1, W - 11, 9 do
        rbi = rbi + 1
        draw_school_bay(canvas, bx, sc_roof + 1, (rbi == 2) and 'curtain' or 'glare', cp.phase)
        draw_school_bay(canvas, bx, sc_roof + 5, (rbi == 1) and 'glare' or 'plain', cp.phase)
        draw_school_bay(canvas, bx, sc_roof + 9, 'plain', cp.phase)
      end
      put_y(rsx, sc_roof + 4,  string.rep('=', rw_w), 'BaDashCream')
      put_y(rsx, sc_roof + 8,  string.rep('=', rw_w), 'BaDashCream')
      put_y(rsx, sc_roof + 12, string.rep('=', rw_w), 'BaDashSand')

      -- Far-right brick wing corner & campus tree
      if W - 5 >= rsx + 26 then
        for y = sc_roof + 2, sc_base - 2 do
          put_y(W - 5, y, '######', 'BaDashBrickDark')
        end
        put_y(W - 6, sc_base - 7, '.@@@@.', 'BaDashLeafBright')
        put_y(W - 6, sc_base - 6, '@#%%#@', 'BaDashArtDim')
        put_y(W - 6, sc_base - 5, '@@##@@', 'BaDashLeafDark')
        put_y(W - 5, sc_base - 4, ' || ', 'BaDashInk')
        put_y(W - 5, sc_base - 3, ' || ', 'BaDashInk')
        put_y(W - 5, sc_base - 2, ' || ', 'BaDashInk')
      end

      -- =========================================================================
      -- 3d. RIGHT SCHOOLYARD: MATCHING FULL-HEIGHT CAMPUS FENCE (`gate_top..gate_bot`)
      --     & MATCHING RIGHT-SIDE SUNLIT SIDEWALK APRON!
      -- =========================================================================
      local rf_top = gate_top + 1 -- EXACT SAME HEIGHT as the left wrought-iron fence (`gate_top + 1 .. gate_bot`)!
      put_y(rsx, sc_base, string.rep('=', rw_w), 'BaDashSand')

      -- Full-height right wrought-iron fence & low terracotta brick base (`gate_top + 1 .. gate_bot`)!
      put_y(rsx, rf_top, string.rep('=', rw_w), 'BaDashInk')
      for fy = rf_top + 1, gate_bot - 3 do
        put_y(rsx, fy, string.rep('| ', math.floor(rw_w / 2)), 'BaDashInk')
      end
      put_y(rsx, gate_bot - 2, string.rep('##=', math.ceil(rw_w / 3)):sub(1, rw_w), 'BaDashBrick')
      put_y(rsx, gate_bot - 1, string.rep('=', rw_w), 'BaDashSand')
      put_y(rsx, gate_bot,     string.rep('_', rw_w), 'BaDashCream')

      -- Matching full-height terracotta brick end-pillar (`gate_top .. gate_bot`, IDENTICAL to left gate pillar!)
      put_y(rsx, gate_top, '+==+', 'BaDashCream')
      for py = gate_top + 1, gate_bot - 2 do
        put_y(rsx, py, '|##|', 'BaDashBrick')
        put_y(rsx, py, '|', 'BaDashBrickDark')
        put_y(rsx + 3, py, '|', 'BaDashBrickDark')
      end
      put_y(rsx, gate_bot - 1, '+==+', 'BaDashSand')
      put_y(rsx, gate_bot,     '|__|', 'BaDashCream')

      -- MATCHING RIGHT-SIDE SUNLIT SIDEWALK APRON (`gate_bot + 1 .. curb_y - 1`, mirroring left sidewalk!)
      for ay = gate_bot + 1, curb_y - 1 do
        put_y(rsx, ay, string.rep('-', rw_w), 'BaDashFrameGrain')
        for sx_p = rsx + 5, W - 3, 12 do
          put_y(sx_p, ay, '/', 'BaDashSand')
        end
      end

      -- =========================================================================
      -- 4. LEFT FOREGROUND CAMPUS TREE, TERRACOTTA BRICK GATE WALL & IRON FENCE
      --    (Tree stays anchored to the school facade; trunk extends cleanly to `gate_top`!)
      -- =========================================================================
      put_y(1, 16, '  .@@@@.  ', 'BaDashLeafBright')
      put_y(1, 17, ' (@@%%%@@)', 'BaDashLeafBright')
      put_y(1, 18, '(@@@###@@@)', 'BaDashArtDim')
      put_y(1, 19, '(@@%%%##@@)', 'BaDashLeafBright')
      put_y(1, 20, '(@@@###@@@)', 'BaDashLeafDark')
      put_y(1, 21, ' (@@###@@) ', 'BaDashArtDim')
      put_y(1, 22, '  \'@@@@@\'  ', 'BaDashLeafDark')
      for ty = 23, gate_top do
        put_y(4, ty, '|||', 'BaDashInk')
      end

      -- Secondary small bush peeking behind the brick wall
      put_y(12, gate_top - 2, ' .@@@. ', 'BaDashArtDim')
      put_y(11, gate_top - 1, '(@##%#@)', 'BaDashLeafBright')

      -- Wrought-iron campus fence (`x = 1..10`)
      put_y(1, gate_top + 1, '==========', 'BaDashInk')
      for fy = gate_top + 2, gate_bot - 3 do
        put_y(1, fy, '| | | | | ', 'BaDashInk')
      end
      put_y(1, gate_bot - 2, '==========', 'BaDashSand')

      -- Solid terracotta brick school gate wall (`gate_x1 .. pillar_x-1`) + tall brick gate pillar (`pillar_x .. pillar_x+7`)
      put_y(gate_x1,  gate_top + 2, '+' .. string.rep('=', gate_w - 1) .. '+', 'BaDashCream')
      put_y(pillar_x, gate_top,     '+======+', 'BaDashCream')
      put_y(pillar_x, gate_top + 1, '|######|', 'BaDashBrick')
      put_y(pillar_x, gate_top + 2, '|######|', 'BaDashBrick')
      put_y(pillar_x, gate_top + 2, '|', 'BaDashBrickDark')
      put_y(pillar_x + 7, gate_top + 2, '|', 'BaDashBrickDark')
      for by = gate_top + 3, gate_bot - 2 do
        local pat = (by % 2 == 0) and '##=' or '=##'
        local fill = string.rep(pat, math.ceil(gate_w / 3)):sub(1, gate_w - 1)
        put_y(gate_x1, by, '|' .. fill .. '|', 'BaDashBrick')
        put_y(gate_x1, by, '|', 'BaDashBrickDark')
        put_y(pillar_x, by, '|######|', 'BaDashBrick')
        put_y(pillar_x, by, '|', 'BaDashBrickDark')
        put_y(pillar_x + 7, by, '|', 'BaDashBrickDark')
      end
      if gate_w >= 8 then
        put_y(gate_x1 + 2, gate_top + 4, '[KISHO]', 'BaDashCream')
      end
      put_y(gate_x1, gate_bot - 1, '+' .. string.rep('=', gate_w - 1) .. '++======+', 'BaDashSand')
      put_y(gate_x1, gate_bot,     '|' .. string.rep('_', gate_w - 1) .. '||______|', 'BaDashCream')

      -- Lush foreground hedge & silver street guardrail on bottom-left (clamped cleanly above `curb_y`!)
      put_y(1, gate_bot - 3, '@@@@###@@@', 'BaDashLeafBright')
      put_y(1, gate_bot - 2, '@@###%%#@@@#', 'BaDashArtDim')
      put_y(1, gate_bot - 1, '@@@@###@@@##', 'BaDashLeafDark')
      put_y(1, gate_bot,     '+-----------+ ', 'BaDashChrome')
      if gate_bot + 1 < curb_y then
        put_y(1, gate_bot + 1, '|  |     |  | ', 'BaDashChrome')
        if gate_bot + 2 < curb_y then
          put_y(1, gate_bot + 2, '+===========+ ', 'BaDashSand')
        end
      else
        put_y(1, gate_bot + 1, '|  |     |  | ', 'BaDashChrome')
        put_y(1, gate_bot + 2, '+===========+ ', 'BaDashSand')
      end

      -- =========================================================================
      -- 5. CLEAN SCHOOL GATE & WIDE PERSPECTIVE JAPANESE ROAD (`curb_y .. H`)
      --    (School & gate stay UP in midground; road expands WIDE & DEEP under
      --     the menu from `curb_y` all the way down to `H` and across to `bz_x`!)
      -- =========================================================================
      -- Courtyard walkway lines sweeping from the `[KISSHO]` entrance portico
      put_y(tx,      sc_base + 1, '/', 'BaDashSand')
      put_y(tx + 13, sc_base + 1, '\\', 'BaDashSand')

      -- Single clean gate artifact: Onizuka's iconic sledgehammer leaning against the brick pillar
      local sh_x = pillar_x + 8
      put_y(sh_x,     gate_bot - 4, '\\', 'BaDashSand')
      put_y(sh_x + 1, gate_bot - 3, '\\', 'BaDashSand')
      put_y(sh_x + 2, gate_bot - 2, '\\', 'BaDashSand')
      put_y(sh_x + 3, gate_bot - 1, '\\', 'BaDashSand')
      put_y(sh_x + 2, gate_bot,     '[###]', 'BaDashInk')
      put_y(sh_x + 3, gate_bot,     '###', 'BaDashChrome')

      -- Properly scaled small midground baseball student on the FAR courtyard plane (`y = 29..30`),
      -- right in front of the `[KISSHO]` entrance doors (matching the 2-row door scale!) throwing right!
      local bstep = bb.step or 0
      local px = math.min(left_end - 4, math.max(pillar_x + 10, tx + 3))
      local kid_y = sc_base + 1 -- y = 29..30 (far midground school entrance depth plane!)
      local has_pitcher = (px >= pillar_x + 9 and px + 3 <= left_end)
      if has_pitcher then
        put_y(px, kid_y + 2, '===', 'BaDashSand') -- pitching rubber on far courtyard
        if bstep == 1 then
          put_y(px,     kid_y,     '\\o', 'BaDashSkin')
          put_y(px,     kid_y,     '\\', 'BaDashCloud')
          put_y(px + 1, kid_y + 1, '/\\', 'BaDashCloud')
        elseif bstep == 2 then
          put_y(px + 1, kid_y,     'o/', 'BaDashSkin')
          put_y(px + 2, kid_y,     '/', 'BaDashCloud')
          put_y(px + 3, kid_y,     '*', 'BaDashArt3')
          put_y(px + 1, kid_y + 1, '/\\', 'BaDashCloud')
        else
          put_y(px + 1, kid_y,     'o', 'BaDashSkin')
          put_y(px + 1, kid_y + 1, '/|', 'BaDashCloud')
        end
      end

      -- If terminal is tall (`curb_y > gate_bot + 1`), connect the brick gate smoothly down to `curb_y`
      -- with sunlit campus sidewalk apron paving on the left!
      for ay = gate_bot + 1, curb_y - 1 do
        local ax_start = (ay <= gate_bot + 2) and 15 or 1
        put_y(ax_start, ay, string.rep('-', math.max(8, left_end - ax_start + 1)), 'BaDashFrameGrain')
        for px = ax_start + 5, left_end - 2, 12 do
          put_y(px, ay, '/', 'BaDashSand')
        end
      end

      -- Full-width UNBROKEN sunlit sidewalk curb separating campus from the wide street (`curb_y`)!
      local curb_start = (curb_y <= gate_bot + 2) and 15 or 1
      put_y(curb_start, curb_y, string.rep('=', W - curb_start + 1), 'BaDashCream')
      for sx = curb_start + 7, W - 4, 16 do
        put_y(sx, curb_y, '/', 'BaDashSand')
      end

      -- Wide grounded asphalt road surface spanning ALL rows from `curb_y + 1` down to `H`!
      local road_end = bz_x + 2
      local road_x1 = (curb_y + 1 <= gate_bot + 2) and 15 or 1
      for ry = curb_y + 1, H - 1 do
        local step = (ry % 2 == 0) and 9 or 11
        local off = (ry % 2 == 0) and 2 or 5
        for rx = road_x1 + off, road_end, step do
          put_y(rx, ry, '.', 'BaDashFrameGrain')
        end
      end

      -- Foreground road gutter / bottom edge (`H`) spanning the full width to the ZII!
      put_y(1, road_bot, string.rep('-', math.max(10, road_end)), 'BaDashFrameGrain')
      for gx = 16, road_end - 4, 14 do
        put_y(gx, road_bot, '====', 'BaDashSand')
      end

      -- Deep angled white Japanese pedestrian crosswalk spanning the FULL height of the wide road!
      local cw_start = math.max(sh_x + 11, tx + 2)
      local skid_x = bz_x - 12
      local cone_x = bz_x - 7
      local cw_rows = math.min(6, math.max(2, H - curb_y - 1))
      if cw_start + 17 < skid_x - 24 then
        for _, off in ipairs({ 0, 7, 14 }) do
          for r_i = 0, cw_rows - 1 do
            local ry = curb_y + 1 + r_i
            local slant = math.floor((cw_rows - 1 - r_i) * 0.7)
            local cwx = cw_start + off + slant
            local hl = (r_i >= cw_rows - 1) and 'BaDashChrome' or 'BaDashCloud'
            put_y(cwx, ry, '////', hl)
          end
        end
      end

      -- Wide center road markings: bold `<<<  SCHOOL ZONE  >>>` + full dashed lane lines across the street!
      local road_l = cw_start + 21
      local road_r = skid_x - 3
      local road_cx = math.floor((road_l + road_r) / 2)
      local sz_x = road_cx - 10

      -- Dashed white center lane line left of the crosswalk
      for lx = math.max(20, road_x1 + 8), cw_start - 7, 11 do
        put_y(lx, road_mid, '=====', 'BaDashCloud')
      end

      if road_r - road_l >= 22 then
        -- Upper & lower white road lane framing lines when the road is tall (`road_h >= 6`)!
        if road_h >= 6 then
          put_y(road_l, curb_y + 1, string.rep('-', math.max(10, road_r - road_l)), 'BaDashSand')
          put_y(sz_x + 3, road_mid - 1, '---------------', 'BaDashSand')
          put_y(sz_x + 3, road_mid + 1, '---------------', 'BaDashSand')
        else
          put_y(sz_x + 3, road_mid - 1, '---------------', 'BaDashSand')
          if road_mid + 1 <= H then
            put_y(sz_x + 3, road_mid + 1, '---------------', 'BaDashSand')
          end
        end

        put_y(sz_x,     road_mid, '<<<  SCHOOL ZONE  >>>', 'BaDashCloud')
        put_y(sz_x + 5, road_mid, 'SCHOOL ZONE', 'BaDashArt3')

        -- Fill dashed white center lane stripes on BOTH sides of `SCHOOL ZONE` across the full width!
        for lx = road_l, sz_x - 8, 10 do
          put_y(lx, road_mid, '======', 'BaDashCloud')
        end
        for lx = sz_x + 24, road_r - 6, 10 do
          put_y(lx, road_mid, '======', 'BaDashCloud')
        end

        -- Animated fluttering Class 3-4 `[0!]` exam paper drifting across the wide asphalt!
        local p_dx = (cp.phase % 2 == 0) and 0 or 1
        local px = math.min(skid_x - 6, sz_x + 23)
        local py = math.max(curb_y + 1, road_mid - 1)
        if px >= sz_x + 21 then
          put_y(px + p_dx,     py, '[0!]', 'BaDashCloud')
          put_y(px + 1 + p_dx, py, '0!', 'BaDashArt4')
        end
      else
        for lx = road_l, road_r - 5, 9 do
          put_y(lx, road_mid, '=====', 'BaDashCloud')
        end
      end

      -- ZII curved burnt-rubber tire skid marks & knocked-over traffic cone (ALWAYS on road, glued to `bz_x`!)
      local tire_y = H - 2
      local cone_y = math.max(curb_y + 1, tire_y - 1)
      put_y(skid_x,     cone_y,     '~~~', 'BaDashInk')
      put_y(cone_x,     cone_y,     '<==|', 'BaDashTangerine')
      put_y(cone_x + 2, cone_y,     '=', 'BaDashCloud')
      put_y(skid_x,     math.max(curb_y + 2, tire_y), '~~~~=======', 'BaDashInk')
      put_y(skid_x - 2, math.min(H, math.max(curb_y + 3, tire_y + 1)), '~~~~~~=====', 'BaDashInk')

      -- Scattered fallen sunlit green summer leaves across the wide asphalt (never overwriting `SCHOOL ZONE`!)
      put_y(math.max(24, cw_start - 5), curb_y + 1, '~', 'BaDashLeafBright')
      if road_mid > curb_y + 1 then
        put_y(sz_x + 1, road_mid - 1, '~', 'BaDashLeafBright')
      end
      if road_mid + 1 < H then
        put_y(sz_x + 18, road_mid + 1, '~', 'BaDashLeafBright')
      end

      -- Soft afternoon dappled tree shadows on the far-left road edge
      put_y(3, math.min(H - 1, curb_y + 2), '~~~~~~~   ~~~~   ~~~~', 'BaDashInk')
      put_y(6, math.min(H, curb_y + 3),     '~~~~~~~~~~~', 'BaDashInk')
      if road_h >= 6 then
        put_y(4, H - 1, '~~~~~~~~~~~~   ~~~~~~', 'BaDashInk')
      end

      -- =========================================================================
      -- 6. FOREGROUND HERO: MASSIVE EIKICHI ONIZUKA IN CRISP WHITE GTO SUIT
      --    STRADDLING HIS LEGENDARY HEAVY KAWASAKI ZII (Z750RS) FIREBALL SUPERBIKE!
      --    (3/4 view facing left — 43 cols x 27 rows, anchored to `bz_x`, `bz_y = H - 27`!)
      -- =========================================================================

      -- Crisp silhouette occlusion mask (clean halo around Onizuka & low-slung ZII in front of the school!)
      local pose = oz.pose or 'idle'
      local head_dy = (pose == 'exhale') and -1 or 0
      local hero_clear = {
        [3]  = { 24, 12 },
        [4]  = { 22, 15 },
        [5]  = { 22, 16 },
        [6]  = { 21, 16 },
        [7]  = { 23, 14 },
        [8]  = { 23, 14 },
        [9]  = { 20, 18 },
        [10] = { 8,  30 },
        [11] = { 9,  30 },
        [12] = { 10, 30 },
        [13] = { 10, 29 },
        [14] = { 7,  31 },
        [15] = { 6,  32 },
        [16] = { 7,  34 },
        [17] = { 10, 32 },
        [18] = { 5,  37 },
        [19] = { 3,  40 },
        [20] = { 2,  41 },
        [21] = { 1,  42 },
        [22] = { 1,  42 },
        [23] = { 2,  41 },
        [24] = { 3,  39 },
        [25] = { 5,  37 },
        [26] = { 4,  38 },
      }
      if head_dy == -1 then
        hero_clear[2] = { 24, 11 }
      end
      for dy, span in pairs(hero_clear) do
        local py = bz_y + dy
        if py >= 1 and py <= H then
          canvas:put(bz_x + span[1], py, string.rep(' ', span[2]), 'BaDashNormal', true)
        end
      end

      -- 6a. Cigarette smoke: sparse 3-wisp drift at idle, OR rising upward exhale plume when head tilts up!
      local function put_smoke(dx, dy, ch, hl)
        local sy = bz_y + dy
        local sx = bz_x + dx
        if sy >= 2 and sx >= right_start and sx <= W then
          canvas:put(sx, sy, ch, hl, true)
        end
      end

      if pose == 'exhale' then
        local ex = oz.step or 1
        if ex == 1 then
          put_smoke(23, 4, '~', 'BaDashCloud')
          put_smoke(22, 3, '(', 'BaDashCloud')
        elseif ex == 2 then
          put_smoke(23, 4, '~', 'BaDashCloud')
          put_smoke(22, 3, '(', 'BaDashCloud')
          put_smoke(21, 2, ')', 'BaDashCloud')
          put_smoke(20, 1, '.', 'BaDashCloudShade')
        elseif ex == 3 then
          put_smoke(23, 4, '(', 'BaDashCloud')
          put_smoke(22, 3, ')', 'BaDashCloud')
          put_smoke(20, 2, '(', 'BaDashCloud')
          put_smoke(19, 1, '~', 'BaDashCloudShade')
          put_smoke(18, 0, '.', 'BaDashCloudShade')
        else
          put_smoke(21, 3, '.', 'BaDashCloud')
          put_smoke(20, 2, '~', 'BaDashCloudShade')
          put_smoke(19, 1, '\'', 'BaDashCloudShade')
          put_smoke(18, 0, '.', 'BaDashCloudShade')
        end
        -- Tiny faint ember wisp rising from the cigarette held in his hand at chest (`dx = 27, dy = 10`)
        put_smoke(26, 9, '.', 'BaDashCloudShade')
      elseif pose == 'ash' then
        put_smoke(26, 9, '~', 'BaDashCloud')
        put_smoke(25, 7, '.', 'BaDashCloudShade')
      else
        local sx0 = (pose == 'drag') and 22 or 24
        put_smoke(sx0 + sm.drift - 3, 0, '\'', 'BaDashCloudShade')
        put_smoke(sx0 + sm.drift - 2, 2, '.',  'BaDashCloud')
        put_smoke(sx0 - 1,            4, '~',  'BaDashCloud')
      end

      -- 6b. EIKICHI ONIZUKA (Option B: compact swept side-part bangs, equal 2-col pure-fg amber shades,
      --     animated smoking/head-tilt, hand-held cigarette, ash flick & shades push-up):
      local hy = bz_y + head_dy
      canvas:put(bz_x + 26, hy + 3, '.-----.', 'BaDashArt3', true)
      canvas:put(bz_x + 25, hy + 4, '/vvv/vvv\\', 'BaDashArt3', true)

      -- Equal-sized 2-col pure-foreground amber-gold lenses (`##  ##`, ZERO bg patch!) + sideburn & ear
      local show_glint = cp.glint or (pose == 'shades_up')
      canvas:put(bz_x + 24, hy + 5, '|', 'BaDashSkin', true)
      canvas:put(bz_x + 26, hy + 5, '##', 'BaDashShades', true)
      canvas:put(bz_x + 30, hy + 5, '##', 'BaDashShades', true)
      if show_glint then
        canvas:put(bz_x + 26, hy + 5, '/', 'BaDashCloud', true)
        canvas:put(bz_x + 30, hy + 5, '/+', 'BaDashCloud', true)
      end
      if pose == 'shades_up' then
        -- Right hand nudging the temple of his amber shades!
        canvas:put(bz_x + 33, hy + 5, '(o)', 'BaDashSkin', true)
      else
        canvas:put(bz_x + 33, hy + 5, '|)', 'BaDashSkin', true)
        canvas:put(bz_x + 33, hy + 5, '|', 'BaDashArt3', true)
      end

      -- Mouth row (`hy + 6`): varies cleanly by animation pose!
      if pose == 'drag' then
        -- Hand `(o)` pinching cigarette at lips as ember flares bright `#`
        canvas:put(bz_x + 22, hy + 6, '#', 'BaDashArt4', true)
        canvas:put(bz_x + 23, hy + 6, '--', 'BaDashCloud', true)
        canvas:put(bz_x + 25, hy + 6, '(o)', 'BaDashSkin', true)
        canvas:put(bz_x + 28, hy + 6, '--\'', 'BaDashCloud', true)
        canvas:put(bz_x + 33, hy + 6, '/', 'BaDashSkin', true)
      elseif pose == 'exhale' then
        -- Head tilted up blowing smoke `o` into the sky (cigarette held in right hand at chest!)
        canvas:put(bz_x + 24, hy + 6, '\\', 'BaDashSkin', true)
        canvas:put(bz_x + 27, hy + 6, 'o', 'BaDashCloud', true)
        canvas:put(bz_x + 33, hy + 6, '/', 'BaDashSkin', true)
      elseif pose == 'ash' then
        -- Relaxed smirk while right hand flicks ash at chest
        canvas:put(bz_x + 24, hy + 6, '\\', 'BaDashSkin', true)
        canvas:put(bz_x + 27, hy + 6, '`--\'', 'BaDashCloud', true)
        canvas:put(bz_x + 33, hy + 6, '/', 'BaDashSkin', true)
      else
        -- Default idle / reach / shades: short horizontal cigarette `*--` straight into smirk `` `--' ``
        canvas:put(bz_x + 24, hy + 6, sm.ember, sm.e_hl, true)
        canvas:put(bz_x + 25, hy + 6, '--', 'BaDashCloud', true)
        canvas:put(bz_x + 27, hy + 6, '`--\'', 'BaDashCloud', true)
        canvas:put(bz_x + 33, hy + 6, '/', 'BaDashSkin', true)
      end

      -- Clean unbroken chin (`'.___.'`) + lifted neck bridge when head tilts up
      canvas:put(bz_x + 26, hy + 7, '\'.___.\'', 'BaDashSkin', true)
      if head_dy == -1 then
        canvas:put(bz_x + 28, bz_y + 7, '| |', 'BaDashSkin', true)
      end

      -- 6c. CRISP PURE-WHITE GTO SUIT JACKET, BLACK SHIRT, CRIMSON TIE & ANIMATED RIGHT ARM!
      -- Full intact collar & neck (`dy = 8`)
      canvas:put(bz_x + 25, bz_y + 8, '.--| |--.', 'BaDashCloud', true)
      canvas:put(bz_x + 28, bz_y + 8, '| |', 'BaDashSkin', true)

      -- Right forearm raising up to temple during shades push-up (`dy = 6..8`)
      if pose == 'shades_up' then
        canvas:put(bz_x + 35, bz_y + 6, '/', 'BaDashCloud', true)
        canvas:put(bz_x + 35, bz_y + 7, '|', 'BaDashCloud', true)
        canvas:put(bz_x + 35, bz_y + 8, '|', 'BaDashCloud', true)
      elseif pose == 'shades_pre' then
        canvas:put(bz_x + 34, bz_y + 8, '(o)', 'BaDashSkin', true)
      end

      -- Broad 90s shoulders, peaked white lapels, black shirt collar & crimson tie knot (`dy = 9`)
      local right_active = (pose ~= 'idle')
      local r_sh = right_active and '\\  ' or '\'-.'
      canvas:put(bz_x + 22, bz_y + 9, '.-\'  /\\!/\\  ' .. r_sh, 'BaDashCloud', true)
      canvas:put(bz_x + 28, bz_y + 9, '\\!/', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 9, '!', 'BaDashArt4', true)

      -- Short angled mirror + left sleeve + tie + animated right arm (`dy = 10..14`)
      canvas:put(bz_x + 9,  bz_y + 10, '(_)', 'BaDashInk', true)
      canvas:put(bz_x + 10, bz_y + 10, '_', 'BaDashChrome', true)

      if pose == 'exhale' or pose == 'ash' then
        -- Right hand casually holding lit cigarette `*-(o)` at chest while exhaling / flicking ash!
        canvas:put(bz_x + 19, bz_y + 10, '.-\'   .\'        \\  \\', 'BaDashCloud', true)
        canvas:put(bz_x + 27, bz_y + 10, (pose == 'ash') and '+' or sm.ember, sm.e_hl, true)
        canvas:put(bz_x + 28, bz_y + 10, '-', 'BaDashCloud', true)
        canvas:put(bz_x + 29, bz_y + 10, '(o)', 'BaDashSkin', true)
      elseif pose == 'shades_up' or pose == 'shades_pre' then
        canvas:put(bz_x + 19, bz_y + 10, '.-\'   .\' |!|   |  /', 'BaDashCloud', true)
        canvas:put(bz_x + 28, bz_y + 10, '|!|', 'BaDashInk', true)
        canvas:put(bz_x + 29, bz_y + 10, '!', 'BaDashArt4', true)
      elseif pose == 'drag' then
        canvas:put(bz_x + 19, bz_y + 10, '.-\'   .\' |!|  /  \\', 'BaDashCloud', true)
        canvas:put(bz_x + 28, bz_y + 10, '|!|', 'BaDashInk', true)
        canvas:put(bz_x + 29, bz_y + 10, '!', 'BaDashArt4', true)
      else
        canvas:put(bz_x + 19, bz_y + 10, '.-\'   .\' |!|  \\   \\', 'BaDashCloud', true)
        canvas:put(bz_x + 28, bz_y + 10, '|!|', 'BaDashInk', true)
        canvas:put(bz_x + 29, bz_y + 10, '!', 'BaDashArt4', true)
      end

      -- Slanted mirror stem + left forearm + tie + right arm (`dy = 11`)
      canvas:put(bz_x + 10, bz_y + 11, '\\', 'BaDashChrome', true)
      if pose == 'reach' then
        canvas:put(bz_x + 17, bz_y + 11, '.\'   .-\'   |!| (o)  \\', 'BaDashCloud', true)
        canvas:put(bz_x + 32, bz_y + 11, '(o)', 'BaDashSkin', true)
      elseif pose == 'exhale' or pose == 'ash' or pose == 'drag' then
        canvas:put(bz_x + 17, bz_y + 11, '.\'   .-\'   |!|   \\  \\', 'BaDashCloud', true)
      elseif pose == 'shades_up' or pose == 'shades_pre' then
        canvas:put(bz_x + 17, bz_y + 11, '.\'   .-\'   |!|   | /', 'BaDashCloud', true)
      else
        canvas:put(bz_x + 17, bz_y + 11, '.\'   .-\'   |!|   \\   \\', 'BaDashCloud', true)
      end
      canvas:put(bz_x + 28, bz_y + 11, '|!|', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 11, '!', 'BaDashArt4', true)

      -- Mirror stem + left hand gripping handlebar + tie + right elbow (`dy = 12`)
      canvas:put(bz_x + 11, bz_y + 12, '\\', 'BaDashChrome', true)
      canvas:put(bz_x + 14, bz_y + 12, '(o)', 'BaDashSkin', true)
      canvas:put(bz_x + 17, bz_y + 12, '--\'\'', 'BaDashCloud', true)
      if right_active then
        canvas:put(bz_x + 28, bz_y + 12, '|!|   \\  /', 'BaDashCloud', true)
      else
        canvas:put(bz_x + 28, bz_y + 12, '|!|    \\   )', 'BaDashCloud', true)
      end
      canvas:put(bz_x + 28, bz_y + 12, '|!|', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 12, '!', 'BaDashArt4', true)

      -- Casual flicked ash speck drifting down beside the ZII tank!
      if pose == 'ash' then
        local ash_dy = (oz.step == 1) and 12 or 14
        canvas:put(bz_x + 25, bz_y + ash_dy, '.', 'BaDashCloudShade', true)
      end

      -- 6d. LOW-SLUNG NAKED KAWASAKI ZII (Z750RS): 3/4 BULLET HEADLIGHT, LOW GAUGE POD,
      --     FIREBALL TEARDROP TANK, BLACK LEATHER SADDLE, INLINE-4 ENGINE, TRUE-SCALE TIRES & MEGAPHONES!
      -- Swept handlebar + low tucked analog gauge pod `/==\` + jacket waist (`dy = 13`)
      canvas:put(bz_x + 12, bz_y + 13, '\\=/==\\===/', 'BaDashChrome', true)
      canvas:put(bz_x + 14, bz_y + 13, '/==\\', 'BaDashInk', true)
      canvas:put(bz_x + 15, bz_y + 13, '==', 'BaDashChrome', true)
      canvas:put(bz_x + 27, bz_y + 13, right_active and '/|!|   | /' or '/|!|    |  /', 'BaDashCloud', true)
      canvas:put(bz_x + 28, bz_y + 13, '|!|', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 13, '!', 'BaDashArt4', true)

      -- 3/4 BULLET HEADLIGHT TOP + triple-tree + crimson tie tip + summer breeze hem (`dy = 14`)
      local hem = (cp.phase % 2 == 0) and '/  /' or '/ ~/'
      local tie_tip = (cp.phase % 2 == 1 and not right_active) and '/' or 'V'
      canvas:put(bz_x + 8,  bz_y + 14, '.-\'=====---=/', 'BaDashChrome', true)
      canvas:put(bz_x + 16, bz_y + 14, '---=/', 'BaDashInk', true)
      canvas:put(bz_x + 26, bz_y + 14, '| |' .. tie_tip .. '|   ' .. hem, 'BaDashCloud', true)
      canvas:put(bz_x + 28, bz_y + 14, '|' .. tie_tip .. '|', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 14, tie_tip, 'BaDashArt4', true)

      -- 3/4 GLOWING BULLET HEADLIGHT LENS `((` (flashes bright on ZII throttle blip!) + FIREBALL TANK CROWN (`dy = 15`)
      local lens = cp.blip and '*(' or '(('
      canvas:put(bz_x + 7,  bz_y + 15, lens .. '  |====| //', 'BaDashChrome', true)
      canvas:put(bz_x + 7,  bz_y + 15, lens, cp.blip and 'BaDashArt3' or 'BaDashCloud', true)
      canvas:put(bz_x + 12, bz_y + 15, '====', 'BaDashInk', true)
      canvas:put(bz_x + 21, bz_y + 15, '/#######\\', 'BaDashArt4', true)
      canvas:put(bz_x + 22, bz_y + 15, '#######', 'BaDashTangerine', true)
      canvas:put(bz_x + 30, bz_y + 15, '___| /', 'BaDashCloud', true)
      canvas:put(bz_x + 30, bz_y + 15, '___', 'BaDashInk', true)

      -- Headlight lower rim + tucked amber blinker `o` + BLAZING [Z2] TANK + BLACK LEATHER SADDLE (`dy = 16`)
      canvas:put(bz_x + 8,  bz_y + 16, '\'-o=====--//', 'BaDashChrome', true)
      canvas:put(bz_x + 10, bz_y + 16, 'o', 'BaDashTangerine', true)
      canvas:put(bz_x + 16, bz_y + 16, '--', 'BaDashInk', true)
      canvas:put(bz_x + 20, bz_y + 16, '|===[Z2]==|', 'BaDashArt4', true)
      canvas:put(bz_x + 21, bz_y + 16, '===[Z2]==', 'BaDashTangerine', true)
      canvas:put(bz_x + 24, bz_y + 16, '[Z2]', 'BaDashArt3', true)
      canvas:put(bz_x + 34, bz_y + 16, '/===.', 'BaDashInk', true)

      -- Raked double-tube chrome forks + Fireball tank belly + seated thigh + RED DUCKTAIL TOP (`dy = 17`)
      canvas:put(bz_x + 11, bz_y + 17, '//  //\'/', 'BaDashChrome', true)
      canvas:put(bz_x + 20, bz_y + 17, '\\====###==/', 'BaDashArt4', true)
      canvas:put(bz_x + 21, bz_y + 17, '====', 'BaDashTangerine', true)
      canvas:put(bz_x + 28, bz_y + 17, '==', 'BaDashTangerine', true)
      canvas:put(bz_x + 30, bz_y + 17, '/  /', 'BaDashCloud', true)
      canvas:put(bz_x + 35, bz_y + 17, '/###\\', 'BaDashArt4', true)
      canvas:put(bz_x + 36, bz_y + 17, '###', 'BaDashTangerine', true)

      -- Chrome front fender + INLINE-4 FINNED HEAD + bent knee + RED DUCKTAIL (`dy = 18`)
      canvas:put(bz_x + 6,  bz_y + 18, '.-\'========\'', 'BaDashChrome', true)
      canvas:put(bz_x + 19, bz_y + 18, '/|#|#|#|#|', 'BaDashInk', true)
      canvas:put(bz_x + 20, bz_y + 18, '|#|#|#|#|', 'BaDashChrome', true)
      canvas:put(bz_x + 29, bz_y + 18, '/  /', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 18, '/#####\\', 'BaDashArt4', true)
      canvas:put(bz_x + 35, bz_y + 18, '#####', 'BaDashTangerine', true)

      -- TRUE-CIRCLE 15x7 FRONT TIRE TOP + 4 HEADERS + upright shin + MATCHING 7-ROW REAR TIRE TOP (`dy = 19`)
      canvas:put(bz_x + 4,  bz_y + 19, '.\' .--####--.\\', 'BaDashInk', true)
      canvas:put(bz_x + 19, bz_y + 19, '|||||[====', 'BaDashChrome', true)
      canvas:put(bz_x + 25, bz_y + 19, '====', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 19, '|  |', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 19, '/####-#\\', 'BaDashInk', true)

      -- FRONT RUBBER + SPOKES + HEADERS + shin + REAR TIRE SPOKES (`dy = 20`)
      canvas:put(bz_x + 3,  bz_y + 20, '/ /##\\\\ || //##\\', 'BaDashInk', true)
      canvas:put(bz_x + 8,  bz_y + 20, '\\\\ || //', 'BaDashChrome', true)
      canvas:put(bz_x + 19, bz_y + 20, '|||||[####', 'BaDashChrome', true)
      canvas:put(bz_x + 25, bz_y + 20, '####', 'BaDashInk', true)
      canvas:put(bz_x + 29, bz_y + 20, '|  |', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 20, '|##\\\\//#|', 'BaDashInk', true)
      canvas:put(bz_x + 37, bz_y + 20, '\\\\//', 'BaDashChrome', true)

      -- FRONT WHEEL CHROME HUB ((O)) + POLISHED CRANKCASE (O) + shin + REAR WHEEL HUB (`dy = 21`)
      canvas:put(bz_x + 2,  bz_y + 21, '| |#===((O))===#|', 'BaDashInk', true)
      canvas:put(bz_x + 6,  bz_y + 21, '===((O))===', 'BaDashChrome', true)
      canvas:put(bz_x + 10, bz_y + 21, '(O)', 'BaDashCloud', true)
      canvas:put(bz_x + 19, bz_y + 21, '\\\\\\\\_[(O)=', 'BaDashChrome', true)
      canvas:put(bz_x + 25, bz_y + 21, '(O)', 'BaDashCloud', true)
      canvas:put(bz_x + 29, bz_y + 21, '|  |', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 21, '|##//\\\\#|', 'BaDashInk', true)
      canvas:put(bz_x + 37, bz_y + 21, '//\\\\', 'BaDashChrome', true)

      -- FRONT WHEEL LOWER + EXHAUST COLLECTOR + shin + UPPER CHROME MEGAPHONE (`dy = 22`)
      canvas:put(bz_x + 2,  bz_y + 22, '| |##//  ||  \\\\#|', 'BaDashInk', true)
      canvas:put(bz_x + 7,  bz_y + 22, '//  ||  \\\\', 'BaDashChrome', true)
      canvas:put(bz_x + 20, bz_y + 22, '`\\\\\\\\====', 'BaDashChrome', true)
      canvas:put(bz_x + 29, bz_y + 22, '|  |', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 22, '|#==/==>', 'BaDashInk', true)
      canvas:put(bz_x + 36, bz_y + 22, '==/==>', 'BaDashCloud', true)

      -- FRONT TIRE LOWER + WHITE CUFF + LOWER CHROME MEGAPHONE (`dy = 23`)
      canvas:put(bz_x + 3,  bz_y + 23, '\\ \\##// || \\\\#/', 'BaDashInk', true)
      canvas:put(bz_x + 8,  bz_y + 23, '// || \\\\', 'BaDashChrome', true)
      canvas:put(bz_x + 23, bz_y + 23, '`=====', 'BaDashChrome', true)
      canvas:put(bz_x + 29, bz_y + 23, '|__|', 'BaDashCloud', true)
      canvas:put(bz_x + 34, bz_y + 23, '#=//===>', 'BaDashInk', true)
      canvas:put(bz_x + 36, bz_y + 23, '//===>', 'BaDashChrome', true)

      -- FRONT RUBBER TREAD + BLACK BOOT TOP + REAR TIRE LOWER (`dy = 24`)
      canvas:put(bz_x + 4,  bz_y + 24, '\'-.########.-\'', 'BaDashInk', true)
      canvas:put(bz_x + 28, bz_y + 24, '/===|', 'BaDashInk', true)
      canvas:put(bz_x + 34, bz_y + 24, '|###-##/', 'BaDashInk', true)

      -- LEVEL GROUND CONTACT: FRONT TIRE, ONIZUKA'S BLACK BOOT + KICKSTAND, REAR TIRE (`dy = 25`)
      canvas:put(bz_x + 7,  bz_y + 25, '\'======\'', 'BaDashInk', true)
      canvas:put(bz_x + 27, bz_y + 25, '/____|\\', 'BaDashInk', true)
      canvas:put(bz_x + 35, bz_y + 25, '\'####\'', 'BaDashInk', true)

      -- HEAVY CEL-SHADED GROUND SHADOWS ACROSS THE SUNLIT COURTYARD (`dy = 26`)
      canvas:put(bz_x + 6,  bz_y + 26, '==========', 'BaDashInk', true)
      canvas:put(bz_x + 26, bz_y + 26, '========', 'BaDashInk', true)
      canvas:put(bz_x + 35, bz_y + 26, '======', 'BaDashInk', true)

      -- Animated idling ZII exhaust puff & throttle blip (`vrm..` / `VRM!!` / `BRAAP`) cleanly near the pipes!
      if bz_x + 19 <= W - 6 and cp.rumble and cp.rumble ~= '     ' then
        canvas:put(bz_x + 19, bz_y + 25, cp.rumble, cp.blip and 'BaDashArt4' or 'BaDashArt3', true)
      end
      if cp.puff and cp.puff ~= '  ' then
        if bz_x + 42 <= W then
          canvas:put(bz_x + 42, bz_y + 22, cp.puff:sub(1, 1), 'BaDashCloud', true)
        end
        if #cp.puff >= 2 and cp.puff:sub(2, 2) ~= ' ' and bz_x + 43 <= W then
          canvas:put(bz_x + 43, bz_y + 23, cp.puff:sub(2, 2), 'BaDashCloudShade', true)
        end
      end

      -- Rare long-distance flying baseball soaring from the far courtyard all the way across the sky to the RIGHT!
      if has_pitcher and bstep >= 3 and bstep <= 10 then
        local arc = {
          [3]  = { x = math.min(left_end - 1, px + 4), y = math.max(18, kid_y - 5), ch = 'o', trail = '/',  tdx = -1, tdy = 1 },
          [4]  = { x = math.max(px + 5, left_end - 1), y = 16,                      ch = 'o', trail = '/',  tdx = -1, tdy = 1 },
          [5]  = { x = left_end,                       y = 9,                       ch = 'o', trail = '/',  tdx = -1, tdy = 1 },
          [6]  = { x = math.floor(W * 0.40),           y = 3,                       ch = 'o', trail = '.-', tdx = -2, tdy = 1 },
          [7]  = { x = math.floor(W * 0.56),           y = 2,                       ch = 'o', trail = '--', tdx = -2, tdy = 0 },
          [8]  = { x = math.floor(W * 0.72),           y = 4,                       ch = 'o', trail = '-.', tdx = -2, tdy = -1 },
          [9]  = { x = math.floor(W * 0.85),           y = 7,                       ch = 'o', trail = '\\', tdx = -1, tdy = -1 },
          [10] = { x = W - 10,                         y = 11,                      ch = '.', trail = nil,  tdx = 0,  tdy = 0 },
        }
        local pt = arc[bstep]
        if pt and pt.x >= 2 and pt.x <= W - 2 and pt.y >= 1 then
          if pt.trail and pt.x + pt.tdx >= 2 and pt.x + pt.tdx <= W - 2 and pt.y + pt.tdy >= 1 then
            put_y(pt.x + pt.tdx, pt.y + pt.tdy, pt.trail, 'BaDashCloudShade')
          end
          put_y(pt.x, pt.y, pt.ch, (pt.ch == 'o') and 'BaDashCloud' or 'BaDashCloudShade')
        end
      end
    end,
  },
}
