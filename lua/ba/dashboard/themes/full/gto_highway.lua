-- Full-Canvas Theme: GTO // SUNSET HIGHWAY (Atari Pseudo-3D Racing Horizon + Onizuka on Kawasaki ZII)
-- Classic 1980s Atari Pole Position / Enduro / Sega Hang-On driving illusion:
--   - Rock-steady pink-magenta sunset sky, striped glowing retro sun, drifting pastel clouds &
--     distant violet-pink mountain silhouette along the horizon
--   - True 1/z pseudo-3D perspective highway streaming rapidly toward the viewer:
--     accelerating red-and-white Atari rumble curbs, expanding golden center lane dashes,
--     perspective horizon-ground scanlines & rushing roadside streetlights on both shoulders
--   - Rear arcade Hang-On view of Onizuka in his crisp white GTO suit crouching over his
--     Fireball Kawasaki ZII (Z750RS) with fluttering blond hair, wide handlebars & mirrors,
--     glowing crimson tail light, twin chrome megaphones & spinning fat rear tire!
-- 100% pure 7-bit ASCII (zero Nerd Fonts, zero multicolor bg patches).

--- Build a retro arcade sunset highway frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function highway_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '====--==--'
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
      local hl = (ch == '-') and 'BaDashSkyPink' or 'BaDashFrame'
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
    out[#out + 1] = { plaque, hl = 'BaDashSunGold' }
    vim.list_extend(out, fill(right_n, left_n))
  else
    vim.list_extend(out, fill(inner, 0))
  end
  out[#out + 1] = { right_cap, hl = 'BaDashFrameAccent' }
  return out
end

--- Triangular alpine peak helper with periodic `[0, 1)` wrap so scrolling horizons never seam!
---@param u number normalized x in `[0, 1)`
---@param peaks table[] list of { center, half_w, height }
---@return number
local function ridge_profile(u, peaks)
  local best = 0
  for _, pk in ipairs(peaks) do
    local diff = math.abs(u - pk[1])
    if diff > 0.5 then
      diff = 1.0 - diff
    end
    local d = diff / pk[2]
    if d < 1.0 then
      -- Slight natural ridge concavity so slopes feel volcanic/alpine
      local h = pk[3] * ((1.0 - d) ^ 1.12)
      if h > best then
        best = h
      end
    end
  end
  return best
end

--- 3-layer realistic sunset mountain range profile with independent parallax `u` per depth layer
---@param u_far number
---@param u_mid number
---@param u_near number
---@param max_h integer
---@return integer far_h
---@return integer mid_h
---@return integer near_h
local function mountain_heights(u_far, u_mid, u_near, max_h)
  -- Layer 1 (Far): majestic tall alpine peaks (hazy pastel lavender-rose)
  local far_peaks = {
    { 0.03, 0.09, 0.72 },
    { 0.14, 0.07, 0.24 }, -- low sunset valley saddle right under the sun!
    { 0.28, 0.09, 0.56 },
    { 0.39, 0.11, 0.88 },
    { 0.52, 0.10, 0.50 },
    { 0.69, 0.11, 0.92 },
    { 0.82, 0.12, 1.00 }, -- tall Mt. Fuji-like twilight peak on right!
    { 0.94, 0.10, 0.74 },
  }
  -- Layer 2 (Mid): sharper mid-distance mountain crags (rich twilight purple)
  local mid_peaks = {
    { 0.08, 0.08, 0.54 },
    { 0.22, 0.07, 0.34 },
    { 0.33, 0.08, 0.64 },
    { 0.46, 0.09, 0.44 },
    { 0.63, 0.08, 0.58 },
    { 0.75, 0.09, 0.70 },
    { 0.89, 0.09, 0.66 },
    { 0.99, 0.07, 0.48 },
  }
  -- Layer 3 (Near): dark low coastal foothills anchoring the highway horizon
  local near_peaks = {
    { 0.04, 0.07, 0.34 },
    { 0.18, 0.06, 0.18 },
    { 0.29, 0.07, 0.36 },
    { 0.66, 0.07, 0.30 },
    { 0.79, 0.08, 0.42 },
    { 0.93, 0.08, 0.38 },
  }

  local fh = math.max(1, math.min(max_h, math.floor(ridge_profile(u_far, far_peaks) * max_h + 0.5)))
  local mh = math.max(1, math.min(max_h - 1, math.floor(ridge_profile(u_mid, mid_peaks) * max_h + 0.5)))
  local nh = math.max(0, math.min(max_h - 2, math.floor(ridge_profile(u_near, near_peaks) * max_h + 0.5)))
  return fh, mh, nh
end

--- Linear RGB interpolation between two `#RRGGBB` hex colors (`t` in `[0, 1]`)
---@param hex_a string
---@param hex_b string
---@param t number
---@return string
local function lerp_hex(hex_a, hex_b, t)
  local r1, g1, b1 = tonumber(hex_a:sub(2, 3), 16), tonumber(hex_a:sub(4, 5), 16), tonumber(hex_a:sub(6, 7), 16)
  local r2, g2, b2 = tonumber(hex_b:sub(2, 3), 16), tonumber(hex_b:sub(4, 5), 16), tonumber(hex_b:sub(6, 7), 16)
  local r = math.floor(r1 + (r2 - r1) * t + 0.5)
  local g = math.floor(g1 + (g2 - g1) * t + 0.5)
  local b = math.floor(b1 + (b2 - b1) * t + 0.5)
  return string.format('#%02x%02x%02x', r, g, b)
end

-- Precomputed window-private sunset -> twilight -> starry-night palette overrides (`dusk = 0..12`).
-- Darkens ONLY the sky/clouds/mountains/ground-bg while keeping highway lights, curbs, bike & menu crisp!
local DUSK_MAX = 12
local DUSK_OVERRIDES = {}
for step = 0, DUSK_MAX do
  local t = step / DUSK_MAX
  local bg_cterm = (step <= 4) and 53 or ((step <= 9) and 17 or 16)
  local bg_c16 = (step <= 4) and 'DarkMagenta' or ((step <= 8) and 'DarkBlue' or 'Black')
  DUSK_OVERRIDES[step] = {
    Normal     = { bg = lerp_hex('#2b1736', '#0b0717', t), ctermbg = bg_cterm, cterm16_bg = bg_c16 },
    Frame      = { fg = lerp_hex('#c972b8', '#6e4c8c', t) },
    FrameGrain = { fg = lerp_hex('#7a3e7d', '#2e1e45', t) },
    SkyPink    = { fg = lerp_hex('#ff77b7', '#3c2754', t), bold = (step < 8), ctermfg = (step <= 4) and 211 or ((step <= 8) and 133 or 60) },
    SkyRose    = { fg = lerp_hex('#ffa6d0', '#33234a', t), ctermfg = (step <= 4) and 218 or ((step <= 8) and 139 or 60) },
    SkyPeach   = { fg = lerp_hex('#ffba8c', '#452b57', t), bold = (step < 6), ctermfg = (step <= 4) and 216 or ((step <= 8) and 132 or 60) },
    MtnFar     = { fg = lerp_hex('#a872b8', '#2d244a', t), ctermfg = (step <= 4) and 139 or ((step <= 8) and 60 or 236) },
    MtnMid     = { fg = lerp_hex('#73388a', '#1e1636', t), ctermfg = (step <= 4) and 97 or ((step <= 8) and 53 or 235) },
    MtnNear    = { fg = lerp_hex('#48205c', '#140e26', t), ctermfg = (step <= 4) and 54 or ((step <= 8) and 234 or 233) },
    GroundBand = { fg = lerp_hex('#47255c', '#1b132e', t), ctermfg = (step <= 4) and 53 or ((step <= 8) and 235 or 234) },
  }
end
local last_applied_dusk = nil

-- =============================================================================
-- RELAXED SUNSET HIGHWAY CIRCUIT (`TRACK_LEN = 320.0` world units = 640 frames @ 80ms = 51.2s)
-- ~68% calm straightaways with just TWO gentle sweeping highway bends (+right, -left) and
-- long 18-unit cosine eases so it feels like smooth sunset cruising — zero whipsawing!
-- Signed area sum: +18.7 - 18.7 = 0.0 -> 100% seamless lap heading wrap!
-- =============================================================================
local TRACK_LEN = 320.0
local TRACK_HEADING_MAX = 18.7
local TRACK_TURNS = {
  {  72.0, 124.0, 18.0,  0.55 }, -- gentle sweeping coastal RIGHT bend (+18.7)
  { 220.0, 272.0, 18.0, -0.55 }, -- gentle sweeping coastal LEFT bend (-18.7)
}

--- Instantaneous track curvature at world distance `world_z` (+ right, - left)
---@param world_z number
---@return number
local function track_curve(world_z)
  local s = world_z % TRACK_LEN
  for _, seg in ipairs(TRACK_TURNS) do
    local s0, s1, r, pk = seg[1], seg[2], seg[3], seg[4]
    if s > s0 and s < s1 then
      if s < s0 + r then
        local t = (s - s0) / r
        return pk * 0.5 * (1.0 - math.cos(math.pi * t))
      elseif s > s1 - r then
        local u = (s1 - s) / r
        return pk * 0.5 * (1.0 - math.cos(math.pi * u))
      else
        return pk
      end
    end
  end
  return 0.0
end

--- Exact analytical integral of `track_curve` from `0..travel`: cumulative rider heading angle!
--- Positive when turned right (horizon pans LEFT), negative when turned left (horizon pans RIGHT).
---@param travel number
---@return number
local function track_heading(travel)
  local s = travel % TRACK_LEN
  local total = 0.0
  for _, seg in ipairs(TRACK_TURNS) do
    local s0, s1, r, pk = seg[1], seg[2], seg[3], seg[4]
    local len = s1 - s0
    if s >= s1 then
      total = total + pk * (len - r)
    elseif s > s0 then
      if s < s0 + r then
        local t = s - s0
        total = total + pk * 0.5 * (t - (r / math.pi) * math.sin(math.pi * t / r))
      elseif s <= s1 - r then
        total = total + pk * (0.5 * r + (s - (s0 + r)))
      else
        local u = s1 - s
        total = total + pk * ((len - r) - 0.5 * (u - (r / math.pi) * math.sin(math.pi * u / r)))
      end
    end
  end
  return total
end

--- Draw a true-proportion arched expressway cobra-head streetlight:
--- Uses true 3D `z_near / z` scale (never a tiny 1-row candlestick!) so every lamp ALREADY has
--- a proper mast and inward-pointing boom arm from the first frame it clears the menu, scaling
--- smoothly and monotonically (`up_hops=0`, `h_shrinks=0`, zero sideways head-pop!).
---@param canvas BA.dashboard.Canvas
---@param px integer
---@param top_y integer
---@param base_y integer
---@param scale3d number true 3D scale `z_near / z` in `(0..1]`
---@param side integer -1 (left, arcs right) | 1 (right, arcs left)
---@param W integer
---@param H integer
local function draw_road_pole(canvas, px, top_y, base_y, scale3d, side, W, H)
  if px < 1 or px > W or base_y < 1 or base_y > H then
    return
  end
  local pole_h = math.max(2, base_y - top_y)
  local arm_len = math.max(1, math.floor(scale3d * 4.5 + 0.5)) -- smooth 1..5, never 0!
  local dir = -side -- +1 on left shoulder (arcs right), -1 on right shoulder (arcs left)
  local mast_hl = (scale3d > 0.45) and 'BaDashPole' or 'BaDashMtnFar'

  local use_arch = (pole_h >= 4)
  local is_box   = (scale3d >= 0.68 and pole_h >= 7)
  local is_thick = (scale3d >= 0.80 and pole_h >= 9)
  local mast_ch = is_thick and '||' or '|'
  local mw = #mast_ch

  -- Vertical mast (`top_y + (use_arch and 2 or 1) .. base_y`)
  local mast_start = top_y + (use_arch and 2 or 1)
  for y = math.max(1, mast_start), math.min(H, base_y) do
    canvas:put(px - 1, y, string.rep(' ', mw + 2), 'BaDashNormal', true)
    canvas:put(px, y, mast_ch, mast_hl, true)
  end

  local neck_y = top_y + 1
  local lamp_ch = is_box and '[=]' or '*'
  local lw = #lamp_ch
  local boom = string.rep('-', arm_len)

  if top_y >= 1 and top_y <= H then
    if dir > 0 then
      local bx = use_arch and (px + 1) or px
      local lx = bx + 1 + arm_len
      local total_w = (lx + lw - 1) - (px - 1) + 2
      canvas:put(px - 1, top_y, string.rep(' ', total_w), 'BaDashNormal', true)
      canvas:put(bx,     top_y, '.' .. boom, mast_hl, true)
      canvas:put(lx,     top_y, lamp_ch, 'BaDashLamp', true)
      if use_arch and neck_y <= H then
        canvas:put(px - 1, neck_y, string.rep(' ', total_w), 'BaDashNormal', true)
        canvas:put(px,     neck_y, '/', mast_hl, true)
        if is_box then
          canvas:put(lx + 1, neck_y, '\'', 'BaDashSunGold', true)
        end
      end
    else
      local anchor = px + mw - 1
      local bx_end = use_arch and (anchor - 1) or anchor
      local bx = bx_end - arm_len
      local lx = bx - lw
      local total_w = (anchor + 1) - (lx - 1) + 1
      canvas:put(lx - 1, top_y, string.rep(' ', total_w), 'BaDashNormal', true)
      canvas:put(lx,     top_y, lamp_ch, 'BaDashLamp', true)
      canvas:put(bx,     top_y, boom .. '.', mast_hl, true)
      if use_arch and neck_y <= H then
        canvas:put(lx - 1, neck_y, string.rep(' ', total_w), 'BaDashNormal', true)
        canvas:put(anchor, neck_y, '\\', mast_hl, true)
        if is_box then
          canvas:put(lx + 1, neck_y, '\'', 'BaDashSunGold', true)
        end
      end
    end
  end
end

--- Draw Rear-View Arcade Hang-On Onizuka crouching on his Kawasaki ZII (full 12-row sprite)
--- Supports progressive motorcycle banking (`bank = -1 | 0 | 1`) into highway curves!
---@param canvas BA.dashboard.Canvas
---@param cx integer horizontal center column
---@param bot_y integer bottom ground-contact row
---@param phase integer fast driving frame
---@param lane_shift integer subtle centrifugal lateral offset
---@param bank integer -1 (lean left) | 0 (upright) | 1 (lean right)
local function draw_onizuka_rear_full(canvas, cx, bot_y, phase, lane_shift, bank)
  local base_x = cx - 12 + lane_shift
  local y0 = bot_y - 11
  local wind = (phase % 2 == 0)
  local tread = (phase % 2 == 0) and '|#=#|' or '|=#=|'
  local puff_l = (phase % 3 == 0) and '~' or ((phase % 3 == 1) and '.' or ' ')
  local puff_r = (phase % 3 == 1) and '~' or ((phase % 3 == 2) and '.' or ' ')

  -- Subtle, calm corner lean: bike stays anchored & stable while upper body leans gently into bends
  local function rx(dy)
    if dy <= 1 then
      return base_x + bank * 2
    elseif dy <= 4 then
      return base_x + bank
    end
    return base_x
  end

  -- Clean opaque silhouette halo so highway dashes never bleed through Onizuka or the ZII
  local clear_spans = {
    [0]  = { 9,  7 },
    [1]  = { 10, 5 },
    [2]  = { 2,  21 },
    [3]  = { 3,  19 },
    [4]  = { 1,  23 },
    [5]  = { 5,  15 },
    [6]  = { 5,  15 },
    [7]  = { 4,  17 },
    [8]  = { 3,  19 },
    [9]  = { 2,  21 },
    [10] = { 7,  11 },
    [11] = { 8,  9 },
  }
  for dy, sp in pairs(clear_spans) do
    canvas:put(rx(dy) + sp[1], y0 + dy, string.rep(' ', sp[2]), 'BaDashNormal', true)
  end

  -- dy=0..1: Compact spiky bleached-blond head + tapered nape (5 cols over 11-col shoulders)
  local x0, x1 = rx(0), rx(1)
  local hair_top = wind and '/^\\/\\' or '/\\/^\\'
  canvas:put(x0 + 10, y0,     hair_top, 'BaDashHair', true)
  canvas:put(x1 + 11, y0 + 1, '\\_/', 'BaDashSkin', true)

  -- dy=2: Twin round chrome ZII rearview mirrors + broad crouched white GTO suit shoulders
  local x2 = rx(2)
  canvas:put(x2 + 3,  y0 + 2, '(_)', 'BaDashChrome', true)
  canvas:put(x2 + 7,  y0 + 2, '.-\'=====\'-.', 'BaDashSuit', true)
  canvas:put(x2 + 19, y0 + 2, '(_)', 'BaDashChrome', true)

  -- dy=3: Mirror stems + arms reaching out to wide ZII handlebars + white jacket back
  local x3 = rx(3)
  canvas:put(x3 + 4,  y0 + 3, '\\', 'BaDashChrome', true)
  canvas:put(x3 + 5,  y0 + 3, '.-\' /  |  \\ \'-.' , 'BaDashSuit', true)
  canvas:put(x3 + 12, y0 + 3, '|', 'BaDashSkyRose', true) -- crisp center jacket crease
  canvas:put(x3 + 20, y0 + 3, '/', 'BaDashChrome', true)

  -- dy=4: Hands `(o)` gripping wide chrome handlebars + jacket back
  local x4 = rx(4)
  canvas:put(x4 + 2,  y0 + 4, '(o)', 'BaDashSkin', true)
  canvas:put(x4 + 5,  y0 + 4, '===', 'BaDashChrome', true)
  canvas:put(x4 + 8,  y0 + 4, '/   |   \\', 'BaDashSuit', true)
  canvas:put(x4 + 12, y0 + 4, '|', 'BaDashSkyRose', true)
  canvas:put(x4 + 17, y0 + 4, '===', 'BaDashChrome', true)
  canvas:put(x4 + 20, y0 + 4, '(o)', 'BaDashSkin', true)

  -- dy=5: Fluttering white GTO jacket hem + trailing crimson tie/collar flash
  local x5 = rx(5)
  local hem = wind and '/|  / \\  |\\' or '/| /   \\ |\\'
  canvas:put(x5 + 7,  y0 + 5, hem, 'BaDashSuit', true)
  if wind then
    canvas:put(x5 + 12, y0 + 5, '~', 'BaDashBikeRed', true)
  end

  -- dy=6: White-trousered knees gripping Fireball crimson/orange ZII ducktail cowl
  local x6 = rx(6)
  canvas:put(x6 + 6,  y0 + 6, '/', 'BaDashSuit', true)
  canvas:put(x6 + 9,  y0 + 6, '/#####\\', 'BaDashBikeRed', true)
  canvas:put(x6 + 10, y0 + 6, '#####', 'BaDashBikeOrange', true)
  canvas:put(x6 + 18, y0 + 6, '\\', 'BaDashSuit', true)

  -- dy=7: Amber rear turn signals `o` + Fireball tail cowl + `[Z2]` chrome plate
  local x7 = rx(7)
  canvas:put(x7 + 6,  y0 + 7, 'o', 'BaDashSunGold', true)
  canvas:put(x7 + 8,  y0 + 7, '/==[Z2]==\\', 'BaDashBikeRed', true)
  canvas:put(x7 + 9,  y0 + 7, '==', 'BaDashBikeOrange', true)
  canvas:put(x7 + 11, y0 + 7, '[Z2]', 'BaDashSunGold', true)
  canvas:put(x7 + 15, y0 + 7, '==', 'BaDashBikeOrange', true)
  canvas:put(x7 + 19, y0 + 7, 'o', 'BaDashSunGold', true)

  -- dy=8: Black biker boots on footpegs + rear chrome shocks + glowing red brake/tail light `[###]`
  local x8 = rx(8)
  canvas:put(x8 + 4,  y0 + 8, '|_|', 'BaDashTire', true)
  canvas:put(x8 + 8,  y0 + 8, '|', 'BaDashChrome', true)
  canvas:put(x8 + 10, y0 + 8, '[###]', 'BaDashBikeRed', true)
  canvas:put(x8 + 11, y0 + 8, (phase % 4 == 0) and '###' or '=#=', 'BaDashSunCoral', true)
  canvas:put(x8 + 16, y0 + 8, '|', 'BaDashChrome', true)
  canvas:put(x8 + 18, y0 + 8, '|_|', 'BaDashTire', true)

  -- dy=9: Twin flared chrome ZII megaphone exhausts + chunky spinning rear tire + hot exhaust puffs!
  local x9 = rx(9)
  canvas:put(x9 + 1,  y0 + 9, puff_l, 'BaDashSkyPink', true)
  canvas:put(x9 + 3,  y0 + 9, '<====|', 'BaDashChrome', true)
  canvas:put(x9 + 10, y0 + 9, '|###|', 'BaDashTire', true)
  canvas:put(x9 + 16, y0 + 9, '|====>', 'BaDashChrome', true)
  canvas:put(x9 + 23, y0 + 9, puff_r, 'BaDashSkyPink', true)

  -- dy=10: Lower shocks + spinning rear superbike tire tread (`#=#` <-> `=#=`)
  local x10 = rx(10)
  canvas:put(x10 + 8,  y0 + 10, '|', 'BaDashChrome', true)
  canvas:put(x10 + 10, y0 + 10, tread, 'BaDashTire', true)
  canvas:put(x10 + 16, y0 + 10, '|', 'BaDashChrome', true)

  -- dy=11: Grounded road contact & speed shadow
  canvas:put(rx(11) + 9, y0 + 11, '\'=====\'', 'BaDashTire', true)
end

--- Compact 8-row rear-view Onizuka on Kawasaki ZII for shorter terminals (`156x44`)
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param bot_y integer
---@param phase integer
---@param lane_shift integer
---@param bank integer -1 | 0 | 1
local function draw_onizuka_rear_compact(canvas, cx, bot_y, phase, lane_shift, bank)
  local base_x = cx - 10 + lane_shift
  local y0 = bot_y - 7
  local wind = (phase % 2 == 0)
  local tread = (phase % 2 == 0) and '|#=#|' or '|=#=|'

  local function rx(dy)
    if dy == 0 then
      return base_x + bank * 2
    elseif dy <= 2 then
      return base_x + bank
    end
    return base_x
  end

  for dy = 0, 7 do
    canvas:put(rx(dy) + 1, y0 + dy, string.rep(' ', 19), 'BaDashNormal', true)
  end

  canvas:put(rx(0) + 8,  y0,     wind and '/^\\/\\' or '/\\/^\\', 'BaDashHair', true)
  canvas:put(rx(1) + 2,  y0 + 1, '(_)', 'BaDashChrome', true)
  canvas:put(rx(1) + 6,  y0 + 1, '.-\'===\'-.', 'BaDashSuit', true)
  canvas:put(rx(1) + 16, y0 + 1, '(_)', 'BaDashChrome', true)

  canvas:put(rx(2) + 1,  y0 + 2, '(o)', 'BaDashSkin', true)
  canvas:put(rx(2) + 4,  y0 + 2, '==', 'BaDashChrome', true)
  canvas:put(rx(2) + 6,  y0 + 2, '/  | |  \\', 'BaDashSuit', true)
  canvas:put(rx(2) + 15, y0 + 2, '==', 'BaDashChrome', true)
  canvas:put(rx(2) + 17, y0 + 2, '(o)', 'BaDashSkin', true)

  local x3 = rx(3)
  canvas:put(x3 + 5,  y0 + 3, '/', 'BaDashSuit', true)
  canvas:put(x3 + 7,  y0 + 3, '/#####\\', 'BaDashBikeRed', true)
  canvas:put(x3 + 8,  y0 + 3, '#####', 'BaDashBikeOrange', true)
  canvas:put(x3 + 15, y0 + 3, '\\', 'BaDashSuit', true)

  canvas:put(base_x + 4,  y0 + 4, 'o', 'BaDashSunGold', true)
  canvas:put(base_x + 6,  y0 + 4, '/=[###]=\\', 'BaDashBikeRed', true)
  canvas:put(base_x + 8,  y0 + 4, '[###]', 'BaDashSunCoral', true)
  canvas:put(base_x + 16, y0 + 4, 'o', 'BaDashSunGold', true)

  canvas:put(base_x + 2,  y0 + 5, '<===|', 'BaDashChrome', true)
  canvas:put(base_x + 8,  y0 + 5, '|###|', 'BaDashTire', true)
  canvas:put(base_x + 14, y0 + 5, '|===>', 'BaDashChrome', true)

  canvas:put(base_x + 6,  y0 + 6, '|', 'BaDashChrome', true)
  canvas:put(base_x + 8,  y0 + 6, tread, 'BaDashTire', true)
  canvas:put(base_x + 14, y0 + 6, '|', 'BaDashChrome', true)

  canvas:put(base_x + 7,  y0 + 7, '\'=====\'', 'BaDashTire', true)
end

---@type BA.dashboard.Theme
return {
  id = 'gto_highway',
  label = 'GTO // SUNSET HIGHWAY',

  -- RETRO ATARI PINK-SUNSET PALETTE:
  -- Single unified velvety plum-violet twilight background (#2b1736 — ZERO multicolor bg patches!),
  -- glowing pastel pink/rose/peach sunset sky, golden striped sun, violet mountain horizon,
  -- crisp Atari crimson-and-white highway curbs, and Onizuka's pure-white GTO suit & Fireball ZII!
  palette = {
    Normal       = { fg = '#fff0f6', bg = '#2b1736', ctermfg = 231, ctermbg = 53,  cterm16_fg = 'White',      cterm16_bg = 'DarkMagenta' },
    Frame        = { fg = '#c972b8', bold = true,    ctermfg = 176,                cterm16_fg = 'Magenta' },
    FrameGrain   = { fg = '#7a3e7d',                 ctermfg = 96,                 cterm16_fg = 'DarkMagenta' },
    FrameAccent  = { fg = '#ff5992', bold = true,    ctermfg = 204,                cterm16_fg = 'Red' },
    Header       = { fg = '#ff6b9d', bold = true,    ctermfg = 205,                cterm16_fg = 'Magenta' },
    HeaderAccent = { fg = '#ffd166', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Icon         = { fg = '#ffd166', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Key          = { fg = '#ff85b3', bold = true,    ctermfg = 211,                cterm16_fg = 'Magenta' },
    Desc         = { fg = '#fff5fa', bold = true,    ctermfg = 231,                cterm16_fg = 'White' },
    Title        = { fg = '#ffb380', bold = true,    ctermfg = 216,                cterm16_fg = 'Yellow' },
    Dir          = { fg = '#d99bd4',                 ctermfg = 182,                cterm16_fg = 'Magenta' },
    File         = { fg = '#fff5fa',                 ctermfg = 231,                cterm16_fg = 'White' },
    Footer       = { fg = '#e6a8d7',                 ctermfg = 182,                cterm16_fg = 'Magenta' },
    Special      = { fg = '#ffd166', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#ff6b9d', bold = true,    ctermfg = 205,                cterm16_fg = 'Magenta' },
    Art2         = { fg = '#ffb380', bold = true,    ctermfg = 216,                cterm16_fg = 'Yellow' },
    Art3         = { fg = '#ffe169', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#ff425c', bold = true,    ctermfg = 203,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#824585',                 ctermfg = 96,                 cterm16_fg = 'DarkMagenta' },

    -- Pure-foreground retro Atari sunset tokens (ALL inherit Normal.bg — ZERO bg patches!)
    SkyPink      = { fg = '#ff77b7', bold = true,    ctermfg = 211,                cterm16_fg = 'Magenta' },
    SkyRose      = { fg = '#ffa6d0',                 ctermfg = 218,                cterm16_fg = 'Magenta' },
    SkyPeach     = { fg = '#ffba8c', bold = true,    ctermfg = 216,                cterm16_fg = 'Yellow' },
    SunGold      = { fg = '#ffe36e', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    SunCoral     = { fg = '#ff6b57', bold = true,    ctermfg = 203,                cterm16_fg = 'Red' },
    MtnFar       = { fg = '#a872b8',                 ctermfg = 139,                cterm16_fg = 'Magenta' },
    MtnMid       = { fg = '#73388a', bold = true,    ctermfg = 97,                 cterm16_fg = 'DarkMagenta' },
    MtnNear      = { fg = '#48205c', bold = true,    ctermfg = 54,                 cterm16_fg = 'DarkMagenta' },
    GroundBand   = { fg = '#47255c',                 ctermfg = 53,                 cterm16_fg = 'DarkMagenta' },
    LaneGuide    = { fg = '#c98ec7', bold = true,    ctermfg = 176,                cterm16_fg = 'Magenta' },
    LakeWater    = { fg = '#5e347a',                 ctermfg = 60,                 cterm16_fg = 'DarkMagenta' },
    ForestDark   = { fg = '#361a4a', bold = true,    ctermfg = 53,                 cterm16_fg = 'DarkMagenta' },
    CurbRed      = { fg = '#ff3d5a', bold = true,    ctermfg = 197,                cterm16_fg = 'Red' },
    CurbWhite    = { fg = '#fff2f8', bold = true,    ctermfg = 231,                cterm16_fg = 'White' },
    RoadMark     = { fg = '#ffd966', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Asphalt      = { fg = '#573669',                 ctermfg = 60,                 cterm16_fg = 'DarkGray' },
    Shoulder     = { fg = '#87488c',                 ctermfg = 96,                 cterm16_fg = 'DarkMagenta' },
    Pole         = { fg = '#c483c9', bold = true,    ctermfg = 176,                cterm16_fg = 'Magenta' },
    Lamp         = { fg = '#ffe878', bold = true,    ctermfg = 228,                cterm16_fg = 'Yellow' },
    Suit         = { fg = '#ffffff', bold = true,    ctermfg = 231,                cterm16_fg = 'White' },
    Hair         = { fg = '#ffe85c', bold = true,    ctermfg = 227,                cterm16_fg = 'Yellow' },
    BikeRed      = { fg = '#ff382e', bold = true,    ctermfg = 196,                cterm16_fg = 'Red' },
    BikeOrange   = { fg = '#ff8833', bold = true,    ctermfg = 208,                cterm16_fg = 'Yellow' },
    Chrome       = { fg = '#e2eeff', bold = true,    ctermfg = 195,                cterm16_fg = 'White' },
    Tire         = { fg = '#12081a', bold = true,    ctermfg = 232,                cterm16_fg = 'Black' },
    Skin         = { fg = '#f2b89b', bold = true,    ctermfg = 216,                cterm16_fg = 'White' },
  },

  -- Bold retro sunset NEOVIM title-card banner (exact 48 cols)
  header = {
    { { ' _   _  _____  _____  _   _  ___  __   __       ', hl = 'BaDashSunGold' } },
    { { '| \\ | || ____|/  _  \\| | | ||_ _||  \\ /  |      ', hl = 'BaDashSkyPeach' } },
    { { '|  \\| ||  _|  | | | || | | | | | | |\\ /| |      ', hl = 'BaDashSkyPink' } },
    { { '| |\\  || |___ | |_| |\\ \\_/ /_| |_| | v | |      ', hl = 'BaDashSunCoral' } },
    { { '|_| \\_||_____|\\_____/ \\___/|_____|_|   |_|      ', hl = 'BaDashFrameAccent' } },
  },

  subtitle = {
    { '<<< ', hl = 'BaDashSkyPink' },
    { 'SUNSET HIGHWAY // KAWASAKI ZII', hl = 'BaDashSunGold' },
    { ' >>>', hl = 'BaDashSkyPink' },
  },

  -- Pure-ASCII icons (when have_nerd_font == false)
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

  startup_icon = '> ',

  quotes = {
    'pink sunset horizon, full throttle into the night',
    'kawasaki z2 roaring down the shonan coast highway',
    'the horizon never moves, only the road rushes past',
    'driver\'s high -- shift up and chase the sunset',
    '80s arcade tarmac, 90s rebel teacher on two wheels',
  },

  -- Ambient togglable weather: warm sunset wind-speed streaks
  weather = {
    kind = 'wind',
    interval_ms = 420,
    max_particles = 4,
    spawn_chance = 0.14,
    glyphs = { '-', '~', '.' },
    hls = { 'BaDashSkyPink', 'BaDashSkyRose', 'BaDashSkyPeach' },
  },

  -- Retro arcade sunset frame
  frame = {
    style = 'gto_highway',
    anchor = 'window',
    top_label = 'GTO // SUNSET HIGHWAY',
    bottom_label = 'KAWASAKI ZII // FULL THROTTLE',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', ':', '|', '=' }
      return {
        rail_width = 3,
        top = highway_beam(ctx.width, '[ZII]', '[GTO]', ctx.top_label),
        bottom = highway_beam(ctx.width, '<<<', '>>>', ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = (ch == '=') and 'BaDashSkyPink' or ((ch == ':') and 'BaDashSunGold' or 'BaDashFrameGrain')
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = (ch == '=') and 'BaDashSkyPink' or ((ch == ':') and 'BaDashSunGold' or 'BaDashFrameGrain')
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- ATARI PSEUDO-3D SUNSET DRIVING CANVAS:
  --   Sky & Horizon:    Rock-steady pink/rose sunset sky, striped retro sun, distant violet mountains
  --   Pseudo-3D Road:   Fast 160ms 1/z perspective road streaming toward viewer (Atari red/white curbs,
  --                     expanding center lane dashes, ground depth bands & rushing streetlights)
  --   Hero Centerpiece: Rear arcade Hang-On view of Onizuka on his Kawasaki ZII leaning gently in-lane!
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Smooth 12.5 FPS highway cruise (80ms x 640 frames = 51.2s lap, 320.0 world units, ~68% straight!)
      road = {
        interval_ms = 80,
        initial_delay_ms = 160,
        states = (function()
          local st = {}
          for i = 1, 640 do st[i] = i end
          return st
        end)(),
      },
      -- Gentle sunset horizon shimmer & twinkling dusk/night stars (~1.9s)
      sky = {
        interval_ms = 1900,
        initial_delay_ms = 1200,
        states = { 1, 2, 3, 4 },
      },
      -- Slow sunset -> twilight -> starry night progression (5.0s per step = ~60s, then holds at night)
      sunset = {
        interval_ms = 5000,
        initial_delay_ms = 4000,
        hold_last = true,
        states = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local rphase = s.road or 1
      local sk = s.sky or 1
      local dusk = math.max(0, math.min(DUSK_MAX, s.sunset or 0))
      local dusk_t = dusk / DUSK_MAX

      -- Smoothly darken the window-private dashboard sky/mountains/bg whenever dusk advances
      if ctx.live and dusk ~= last_applied_dusk then
        last_applied_dusk = dusk
        local ok, dash_mod = pcall(require, 'ba.dashboard')
        if ok and dash_mod and dash_mod.update_theme_highlights then
          dash_mod.update_theme_highlights('gto_highway', DUSK_OVERRIDES[dusk])
        end
      end

      if W < 44 or H < 20 then
        return
      end

      -- Horizon sits cleanly near upper-mid screen; ONE unbroken 1/z perspective plane runs from
      -- horizon_y + 1 all the way down to H.
      local horizon_y = math.max(10, math.min(math.floor(H * 0.43), mask and (mask.bottom - 10) or math.floor(H * 0.43)))
      local road_rows = H - horizon_y
      local vx = math.floor(W / 2)
      local left_end = mask and (mask.left - 1) or math.floor(W * 0.30)

      -- Unified OutRun 1/z race parameters & current course heading
      local K, c_off = 10.0, 0.25
      local band_len = 2.5              -- zero Nyquist aliasing at horizon, bold 4-6 row foreground stripes!
      local world_span = 40.0           -- 16 alternating bands (exact divisor of TRACK_LEN = 320.0!)
      local travel = (rphase - 1) * 0.5 -- [0, 320), +0.5 world units every 80ms (6.25 units/sec!)
      local z_min = K / (1.0 + c_off)   -- 8.0 at bottom of screen
      local z_max = K / (0.05 + c_off)  -- 33.3 near horizon

      -- Analytical rider heading -> calm [0, 1] shift for slow, comfortable horizon parallax!
      -- Right turn -> heading rises -> mountains/clouds/sun glide gently LEFT; left turn returns RIGHT.
      local heading = track_heading(travel)
      local h_norm = math.max(0.0, math.min(1.0, heading / TRACK_HEADING_MAX))

      -- Pre-integrate smooth lookahead road centerline `road_cx[y]` bottom-to-top
      local road_cx = {}
      local max_curve_px = W * 0.20
      local step_scale = (2.0 * max_curve_px) / math.max(1, road_rows * (road_rows + 1))
      local curve_x = 0.0
      local curve_dx = 0.0
      for y = H, horizon_y + 1, -1 do
        local p = (y - horizon_y) / math.max(1, road_rows)
        local z = K / (p + c_off)
        local k = track_curve(travel + z)
        curve_dx = curve_dx + k * step_scale
        curve_x = curve_x + curve_dx
        road_cx[y] = vx + curve_x
      end

      -- Sun drifts very gently (almost anchored as a steady horizon focal point)
      local base_sun_cx = math.max(12, math.floor(W * 0.16))
      if base_sun_cx + 12 >= left_end then
        base_sun_cx = math.max(10, math.floor(left_end * 0.48))
      end
      local sun_pan = math.floor((h_norm - 0.5) * math.min(6, math.floor(W * 0.03)) + 0.5)
      local sun_cx = math.max(8, math.min(math.max(8, left_end - 8), base_sun_cx - sun_pan))

      -- =======================================================================
      -- 1. SUNSET -> TWILIGHT -> STARRY NIGHT SKY WITH GENTLE PARALLAX
      --    As `dusk` advances (0..12), the striped sun sinks behind the mountains,
      --    the sky darkens smoothly, and twinkling night stars emerge overhead!
      -- =======================================================================
      local sky_pan_px = math.floor((h_norm - 0.5) * W * 0.04 + 0.5)
      -- { x_frac, row_offset, min_dusk } — more stars emerge as twilight deepens into night!
      local stars = {
        { 0.08, 2, 0 }, { 0.19, 3, 0 }, { 0.31, 2, 0 }, { 0.58, 2, 0 }, { 0.72, 3, 0 }, { 0.85, 2, 0 },
        { 0.04, 5, 3 }, { 0.25, 1, 3 }, { 0.44, 1, 3 }, { 0.66, 5, 4 }, { 0.93, 4, 4 }, { 0.14, 6, 5 },
        { 0.37, 5, 6 }, { 0.52, 4, 6 }, { 0.79, 1, 6 }, { 0.89, 6, 7 }, { 0.22, 7, 7 }, { 0.62, 7, 8 },
        { 0.11, 9, 8 }, { 0.33, 8, 9 }, { 0.75, 8, 9 }, { 0.95, 9, 9 }, { 0.06, 10, 10 }, { 0.83, 10, 10 },
      }
      for i, st in ipairs(stars) do
        if dusk >= st[3] then
          local sx = ((math.floor(W * st[1]) - sky_pan_px - 1) % W) + 1
          local sy = st[2]
          if sy >= 1 and sy < horizon_y - 2 then
            local tw = (i + sk) % 4
            local ch = (tw == 0) and '*' or ((dusk >= 7 and tw == 2) and '+' or '.')
            local hl
            if dusk >= 6 then
              hl = (tw == 0) and 'BaDashSunGold' or 'BaDashChrome'
            else
              hl = (tw == 0) and 'BaDashSunGold' or 'BaDashSkyRose'
            end
            canvas:put(sx, sy, ch, hl)
          end
        end
      end

      -- Sweeping pastel pink & coral sunset cloud bands (fading naturally into twilight/night!)
      local function draw_cloud_band(x_frac, y, w, hl_top, hl_bot)
        if y < 2 or y >= horizon_y - 3 or w < 8 then
          return
        end
        local x0 = ((math.floor(W * x_frac) - sky_pan_px) % W) + 1
        local top = '.-' .. string.rep('~', math.max(2, w - 4)) .. '-.'
        local bot = string.rep('~', math.max(4, w))
        for i = 1, #top do
          local cx = ((x0 + i - 2) % W) + 1
          canvas:put(cx, y, top:sub(i, i), hl_top)
        end
        if y + 1 < horizon_y - 2 then
          for i = 1, #bot do
            local cx = ((x0 + i - 3) % W) + 1
            canvas:put(cx, y + 1, bot:sub(i, i), hl_bot)
          end
        end
      end

      draw_cloud_band(0.05, 4,  math.min(22, math.floor(W * 0.14)), 'BaDashSkyPink', 'BaDashSkyRose')
      draw_cloud_band(0.36, 3,  math.min(26, math.floor(W * 0.16)), 'BaDashSkyRose', 'BaDashSkyPink')
      draw_cloud_band(0.73, 5,  math.min(24, math.floor(W * 0.15)), 'BaDashSkyPink', 'BaDashSkyPeach')
      if horizon_y >= 16 then
        draw_cloud_band(0.78, horizon_y - 10, math.min(20, math.floor(W * 0.13)), 'BaDashSkyPeach', 'BaDashSkyPink')
      end

      -- Big crisp circular OutRun/Atari striped sunset sun slowly sinking behind the mountains!
      if left_end >= 24 and horizon_y >= 13 and dusk < DUSK_MAX then
        local sun_r = (horizon_y >= 18 and left_end >= 38) and 6 or 4
        local sun_drop = math.floor(dusk_t * (sun_r * 2 + 2) + 0.5)
        local sun_cy = (horizon_y - sun_r - 1) + sun_drop
        for dy = -sun_r, sun_r do
          local sy = sun_cy + dy
          if sy >= 2 and sy < horizon_y then
            local ny = (dy + 0.15) / (sun_r + 0.35)
            local half_x = math.floor(math.sqrt(math.max(0, 1 - ny * ny)) * (sun_r * 2.15) + 0.5)
            if half_x >= 2 then
              local sx1 = math.max(2, sun_cx - half_x)
              local sx2 = math.min(left_end - 2, sun_cx + half_x)
              local len = sx2 - sx1 + 1
              if len >= 3 then
                local is_gap = (sun_r >= 6 and dy == 2) or (sun_r < 6 and dy == 1)
                if not is_gap then
                  local ch, hl
                  if dusk <= 3 then
                    if dy <= -2 then
                      ch, hl = '#', 'BaDashSunGold'
                    elseif dy <= 0 then
                      ch, hl = '=', 'BaDashSkyPeach'
                    elseif dy <= 2 then
                      ch, hl = '=', 'BaDashSunCoral'
                    else
                      ch, hl = '-', 'BaDashSkyPink'
                    end
                  elseif dusk <= 7 then
                    if dy <= -2 then
                      ch, hl = '#', 'BaDashBikeOrange'
                    elseif dy <= 1 then
                      ch, hl = '=', 'BaDashSunCoral'
                    else
                      ch, hl = '-', 'BaDashBikeRed'
                    end
                  else
                    ch = (dy <= -1) and '=' or '-'
                    hl = (dy <= -2) and 'BaDashSunCoral' or 'BaDashBikeRed'
                  end
                  canvas:put(sx1, sy, string.rep(ch, len), hl, true)
                end
              end
            end
          end
        end
      end

      -- =======================================================================
      -- 2. 3-LAYER ATMOSPHERIC ALPINE MOUNTAINS WITH MULTI-DEPTH TURN PARALLAX
      --    Near foothills pan faster than mid peaks, which pan faster than distant ridges!
      -- =======================================================================
      local mtn_max_h = math.max(5, math.min(8, math.floor(horizon_y * 0.38)))
      local fh_arr, mh_arr, nh_arr = {}, {}, {}
      local h_centered = h_norm - 0.5
      local shift_far  = h_centered * 0.06
      local shift_mid  = h_centered * 0.09
      local shift_near = h_centered * 0.13
      local inv_w = 1.0 / math.max(1, W - 1)
      for x = 1, W do
        local u0 = (x - 1) * inv_w
        fh_arr[x], mh_arr[x], nh_arr[x] = mountain_heights(
          (u0 + shift_far) % 1.0,
          (u0 + shift_mid) % 1.0,
          (u0 + shift_near) % 1.0,
          mtn_max_h
        )
      end

      local function clean_ridge_char(arr, x)
        local h = arr[x]
        local hl = arr[math.max(1, x - 1)]
        local hr = arr[math.min(W, x + 1)]
        if hr > h and hl <= h then
          return '/', true
        elseif hl > h and hr <= h then
          return '\\', false
        elseif h > hl and h > hr then
          return '^', true
        else
          local hl3 = arr[math.max(1, x - 3)]
          local hr3 = arr[math.min(W, x + 3)]
          return '_', (hr3 >= hl3)
        end
      end

      for x = 1, W do
        -- Layer 1 (Far): airy pastel lavender alpine peaks
        local fh = fh_arr[x]
        local far_top = horizon_y - fh
        local f_ch, f_lit = clean_ridge_char(fh_arr, x)
        for y = far_top, horizon_y - 1 do
          if y == far_top then
            canvas:put(x, y, f_ch, f_lit and 'BaDashSkyPeach' or 'BaDashMtnFar', true)
          else
            local ch = ((x + y) % 3 == 0) and '.' or ' '
            canvas:put(x, y, ch, 'BaDashMtnFar', true)
          end
        end

        -- Layer 2 (Mid): rich twilight plum mountain range
        local mh = mh_arr[x]
        local mid_top = horizon_y - mh
        local m_ch, m_lit = clean_ridge_char(mh_arr, x)
        for y = mid_top, horizon_y - 1 do
          if y == mid_top then
            canvas:put(x, y, m_ch, m_lit and 'BaDashSkyPink' or 'BaDashMtnFar', true)
          else
            canvas:put(x, y, ':', 'BaDashMtnMid', true)
          end
        end

        -- Layer 3 (Near): deep dark dusk silhouetted foothills
        local nh = nh_arr[x]
        if nh >= 1 then
          local near_top = horizon_y - nh
          local n_ch, n_lit = clean_ridge_char(nh_arr, x)
          for y = near_top, horizon_y - 1 do
            if y == near_top then
              canvas:put(x, y, n_ch, n_lit and 'BaDashMtnMid' or 'BaDashMtnNear', true)
            else
              canvas:put(x, y, '#', 'BaDashMtnNear', true)
            end
          end
        end
      end

      -- Clean horizon line + fading sunset shimmer under the sinking sun + vanishing-point glow
      canvas:put(1, horizon_y, string.rep('=', W), 'BaDashSkyPink', true)
      if left_end >= 20 and dusk < 10 then
        local shimmer = sk % 2
        local ref_hw = math.floor((8 + shimmer) * (1.0 - dusk / 10.0) + 0.5)
        if ref_hw >= 2 then
          local rx1 = math.max(2, sun_cx - ref_hw)
          local rx2 = math.min(left_end - 2, sun_cx + ref_hw)
          local rlen = rx2 - rx1 + 1
          if rlen >= 4 then
            local pat = (shimmer == 0) and '~=~=' or '=~=~'
            local shimmer_hl = (dusk <= 4) and 'BaDashSunGold' or 'BaDashSunCoral'
            canvas:put(rx1, horizon_y, string.rep(pat, math.ceil(rlen / 4)):sub(1, rlen), shimmer_hl, true)
          end
        end
      end
      local vp_x = math.max(5, math.min(W - 5, math.floor((road_cx[horizon_y + 1] or vx) + 0.5)))
      local vp_hl = (dusk <= 6) and 'BaDashSunGold' or 'BaDashSkyPink'
      canvas:put(vp_x - 4, horizon_y, '==~~~~==', vp_hl, true)

      -- =======================================================================
      -- 3. HIGH-SPEED CURVING ATARI 1/z HIGHWAY (`horizon_y + 1 .. H`, 80ms = 12.5 FPS!)
      --    Every curb, center dash & twin lane guide bends along `road_cx[y]` and tilts
      --    its ASCII glyph (`/`, `|`, `\`) dynamically with the local curve slope!
      -- =======================================================================
      local x_road_world = (W * 0.44) * K / (1.0 + c_off)

      local function slope_glyph(dx_up, double)
        if dx_up > 0.42 then
          return double and '//' or '/'
        elseif dx_up < -0.42 then
          return double and '\\\\' or '\\'
        else
          return double and '||' or '|'
        end
      end

      for y = horizon_y + 1, H do
        local p = (y - horizon_y) / math.max(1, road_rows) -- (0..1]
        local z = K / (p + c_off)
        local world_z = z + travel
        local band_idx = math.floor(world_z / band_len)
        local is_red = (band_idx % 2 == 0)

        local rcx = road_cx[y]
        local rcx_i = math.floor(rcx + 0.5)
        local rcx_dn = road_cx[math.min(H, y + 1)] or rcx
        local rcx_up = (y > horizon_y + 1) and road_cx[y - 1] or (2.0 * rcx - rcx_dn)
        local dx_up = (y > horizon_y + 1 and y < H) and ((rcx_up - rcx_dn) * 0.5) or (rcx_up - rcx)

        local half_w_f = math.max(4.0, x_road_world / z)
        local half_w = math.floor(half_w_f + 0.5)
        local hw_up
        if y > horizon_y + 1 then
          local p_up = (y - 1 - horizon_y) / math.max(1, road_rows)
          hw_up = math.max(4.0, x_road_world / (K / (p_up + c_off)))
        else
          local p_dn = math.min(1.0, (y + 1 - horizon_y) / math.max(1, road_rows))
          local hw_dn = math.max(4.0, x_road_world / (K / (p_dn + c_off)))
          hw_up = math.max(4.0, 2.0 * half_w_f - hw_dn)
        end

        local road_l = rcx_i - half_w
        local road_r = rcx_i + half_w
        local curb_w = (p > 0.65) and 4 or ((p > 0.35) and 3 or ((p > 0.14) and 2 or 1))

        -- 3a. Subtle Atari alternating ground depth bands using flat floor `_`
        if is_red then
          local l_end = math.min(W, road_l - curb_w - 1)
          if l_end >= 1 then
            canvas:put(1, y, string.rep('_', l_end), 'BaDashGroundBand')
          end
          local r_start = math.max(1, road_r + curb_w + 1)
          if r_start <= W then
            canvas:put(r_start, y, string.rep('_', W - r_start + 1), 'BaDashGroundBand')
          end
        end

        -- 3b. Iconic Atari alternating RED & WHITE rumble strip curbs bending along the road!
        local curb_ch = is_red and '#' or '='
        local curb_hl = is_red and 'BaDashCurbRed' or 'BaDashCurbWhite'
        local lc_x = road_l - curb_w + 1
        local rc_x = road_r
        canvas:put(lc_x, y, string.rep(curb_ch, curb_w), curb_hl, true)
        canvas:put(rc_x, y, string.rep(curb_ch, curb_w), curb_hl, true)

        local dl_edge = (rcx_up - hw_up) - (rcx - half_w_f)
        local dr_edge = (rcx_up + hw_up) - (rcx + half_w_f)
        if lc_x - 1 >= 1 and lc_x - 1 <= W then
          canvas:put(lc_x - 1, y, slope_glyph(dl_edge, false), curb_hl, true)
        end
        if rc_x + curb_w >= 1 and rc_x + curb_w <= W then
          canvas:put(rc_x + curb_w, y, slope_glyph(dr_edge, false), curb_hl, true)
        end

        -- 3c. High-speed golden center dashes + twin lane dashes bending & slanting with the curve!
        if is_red then
          local dash_w = (p > 0.72) and 4 or ((p > 0.40) and 2 or 1)
          local unit = slope_glyph(dx_up, false)
          local dash_ch = string.rep(unit, (dash_w >= 4 and unit == '|') and 4 or math.min(2, dash_w))
          canvas:put(rcx_i - math.floor(#dash_ch / 2), y, dash_ch, 'BaDashRoadMark', true)
        end
        if half_w >= 26 and is_red then
          local lane_off = math.floor(half_w * 0.50)
          local dl_lane = (rcx_up - hw_up * 0.50) - (rcx - half_w_f * 0.50)
          local dr_lane = (rcx_up + hw_up * 0.50) - (rcx + half_w_f * 0.50)
          local dbl = (p > 0.68)
          canvas:put(rcx_i - lane_off, y, slope_glyph(dl_lane, dbl), 'BaDashLaneGuide', true)
          canvas:put(rcx_i + lane_off, y, slope_glyph(dr_lane, dbl), 'BaDashLaneGuide', true)
        end
      end

      -- =======================================================================
      -- 4. CLEAN HIGHWAY STREETLIGHTS LOCKED TO THE CURVING `road_cx[py]` SHOULDERS!
      -- =======================================================================
      local num_pairs = 4
      local pair_step = world_span / num_pairs -- 10.0 world units apart (~1.6s between passes)

      local draw_list = {}
      for i = 0, num_pairs - 1 do
        local z_p = z_min + ((i * pair_step - travel) % world_span)
        if z_p <= z_max then
          draw_list[#draw_list + 1] = { z = z_p, side = -1 }
          draw_list[#draw_list + 1] = { z = z_p, side = 1 }
        end
      end

      table.sort(draw_list, function(a, b) return a.z > b.z end)

      local max_pole_h = math.max(5, math.min(11, math.floor(road_rows * 0.38)))
      local min_pole_h = math.max(2, math.floor(max_pole_h * (c_off / (1.0 + c_off)) + 0.5))
      local pole_h_span = math.max(1, max_pole_h - min_pole_h)

      for _, item in ipairs(draw_list) do
        local p = (K / item.z) - c_off
        if p > 0.04 and p <= 1.02 then
          local scale3d = z_min / item.z
          local dy = math.floor(p * road_rows + 0.5)
          local py = horizon_y + dy
          local pole_h = min_pole_h + math.floor((dy * pole_h_span) / math.max(1, road_rows))
          local top_y = py - pole_h
          local curb_w = (p > 0.65) and 4 or ((p > 0.35) and 3 or ((p > 0.14) and 2 or 1))
          local x_off = math.floor((x_road_world * 1.18) / item.z + 0.5) + curb_w + 3
          local rcx = math.floor((road_cx[math.max(horizon_y + 1, math.min(H, py))] or vx) + 0.5)
          local px = (item.side < 0) and (rcx - x_off) or (rcx + x_off)

          -- Keep entire lamp boom cleanly clear of the centered menu cutout
          local arm_pad = math.max(3, math.floor(scale3d * 5.0) + 3)
          local clear_of_menu = not mask
            or py > mask.bottom
            or (item.side < 0 and px + arm_pad < mask.left)
            or (item.side > 0 and px - arm_pad > mask.right)

          if clear_of_menu and py > horizon_y and py <= H and px >= 2 and px <= W - 1 then
            draw_road_pole(canvas, px, top_y, py, scale3d, item.side, W, H)
          end
        end
      end

      -- =======================================================================
      -- 5. FOREGROUND HERO: STEADY ONIZUKA WITH SUBTLE CORNER LEAN
      -- =======================================================================
      local cur_k = track_curve(travel + z_min + 2.0)
      local bank = (cur_k >= 0.22) and 1 or ((cur_k <= -0.22) and -1 or 0)
      local lane_shift = 0

      local below_menu = mask and (H - mask.bottom) or math.floor(H * 0.30)
      local hero_bot = H - 1
      if below_menu >= 13 and W >= 70 then
        draw_onizuka_rear_full(canvas, vx, hero_bot, rphase, lane_shift, bank)
      elseif below_menu >= 9 and W >= 60 then
        draw_onizuka_rear_compact(canvas, vx, hero_bot, rphase, lane_shift, bank)
      end
    end,
  },
}
