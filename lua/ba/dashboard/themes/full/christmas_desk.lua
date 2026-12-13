-- Full-Canvas Theme: Christmas Midnight Study (Snowy Panelka Window, Pine Garlands, Neon Lights,
-- Cat on Right of Radiator, Festive Cocoa Mug, ZSA Voyager Split Keyboard & Wide Wall Bookshelf)
-- Derived from late_night_desk.lua with snowy winter atmosphere and festive localized lighting.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a quiet dark winter room-molding frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function winter_molding(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '===*--*==='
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
      local hl = (ch == '=' and 'BaDashFrame') or (ch == '*' and 'BaDashFrameAccent' or 'BaDashFrameGrain')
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

--- Frame the central dashboard block inside a close-up foreground monitor + stand + ZSA Voyager split keyboard
---@param canvas BA.dashboard.Canvas
---@param mask { top: integer, bottom: integer, left: integer, right: integer }
---@param W integer
---@param H integer
---@param desk_y integer
---@param led string
---@param rgb_phase integer
local function draw_monitor_frame(canvas, mask, W, H, desk_y, led, rgb_phase)
  local x1 = mask.left - 3
  local x2 = mask.right + 3
  local y1 = mask.top - 1
  local y2 = mask.bottom + 1
  local bw = x2 - x1 + 1
  if x1 < 1 or x2 > W or y1 < 1 or y2 > H or bw < 32 then
    return
  end

  local has_outer = (y1 - 1 >= 1) and (x1 - 1 >= 1) and (x2 + 1 <= W)

  -- Slim dark desktop monitor casing
  if has_outer then
    canvas:put(x1 - 1, y1 - 1, '.' .. string.rep('=', bw) .. '.', 'BaDashFrame', true)
    canvas:put(x1 - 1, y1,     '| .' .. string.rep('-', bw - 4) .. '. |', 'BaDashFrameGrain', true)
    canvas:put(x1 - 1, y1,     '|', 'BaDashFrame', true)
    canvas:put(x2 + 1, y1,     '|', 'BaDashFrame', true)
  else
    canvas:put(x1, y1, '.' .. string.rep('=', bw - 2) .. '.', 'BaDashFrame', true)
  end

  for y = y1 + 1, y2 - 1 do
    if has_outer then
      canvas:put(x1 - 1, y, '|', 'BaDashFrame', true)
      canvas:put(x1 + 1, y, '|', 'BaDashFrameGrain', true)
      canvas:put(x2 - 1, y, '|', 'BaDashFrameGrain', true)
      canvas:put(x2 + 1, y, '|', 'BaDashFrame', true)
    else
      canvas:put(x1, y, '|', 'BaDashFrame', true)
      canvas:put(x2, y, '|', 'BaDashFrame', true)
    end
  end

  -- Bottom bezel with subtle badge & festive power LED
  local chin_y = y2
  if has_outer and y2 + 1 <= H - 2 then
    canvas:put(x1 - 1, y2, '| \'' .. string.rep('-', bw - 4) .. '\' |', 'BaDashFrameGrain', true)
    canvas:put(x1 - 1, y2, '|', 'BaDashFrame', true)
    canvas:put(x2 + 1, y2, '|', 'BaDashFrame', true)
    chin_y = y2 + 1
    canvas:put(x1 - 1, chin_y, '\'' .. string.rep('=', bw) .. '\'', 'BaDashFrame', true)
    canvas:put(x1 + 2, chin_y, '[ NVIM-24 ]', 'BaDashFooter', true)
    canvas:put(x2 - 6, chin_y, '[' .. led .. ']', 'BaDashFrame', true)
    canvas:put(x2 - 5, chin_y, led, 'BaDashArt2', true)
  else
    canvas:put(x1, y2, '\'' .. string.rep('=', bw - 2) .. '\'', 'BaDashFrame', true)
    canvas:put(x1 + 3, y2, '[ NVIM-24 ]', 'BaDashFooter', true)
    canvas:put(x2 - 5, y2, '[' .. led .. ']', 'BaDashArt2', true)
  end

  -- Monitor stand resting solidly on the foreground desk
  local mid_x = math.floor((x1 + x2) / 2)
  local stand_y = math.min(H - 2, math.max(chin_y + 1, desk_y + 1))
  for y = chin_y + 1, stand_y - 1 do
    canvas:put(mid_x - 3, y, '||   ||', 'BaDashFrameGrain', true)
  end
  if stand_y <= H and chin_y < stand_y then
    local base_w = math.min(22, bw - 12)
    local bx = mid_x - math.floor(base_w / 2)
    canvas:put(bx, stand_y, '.' .. string.rep('=', base_w - 2) .. '.', 'BaDashFrame', true)
  end

  -- Foreground angled wide-split ZSA Voyager (3 key rows, connected TRRS cable, inner-left trackball)
  local thumb_l_hl = (rgb_phase % 2 == 0) and 'BaDashHeaderAccent' or 'BaDashArt4'
  local thumb_r_hl = (rgb_phase % 2 == 0) and 'BaDashArt2' or 'BaDashHeaderAccent'
  if H - 2 >= stand_y + 1 and bw >= 50 then
    local kb_y = H - 2
    local mat_x = mid_x - 24
    -- Connected TRRS cable plugging directly into the inner-top corners of both Voyager halves
    canvas:put(mat_x + 16, kb_y, '---.---------.---', 'BaDashFrameGrain', true)
    -- Left Voyager half (angled `/` perspective, 3 full ortho key rows + festive RGB thumb cluster)
    canvas:put(mat_x + 2,  kb_y,     '/[][][][][][]/', 'BaDashFooter', true)
    canvas:put(mat_x + 2,  kb_y,     '/', 'BaDashFrame', true)
    canvas:put(mat_x + 15, kb_y,     '/', 'BaDashFrame', true)
    canvas:put(mat_x + 1,  kb_y + 1, '/[][][][][][]/', 'BaDashFooter', true)
    canvas:put(mat_x + 1,  kb_y + 1, '/', 'BaDashFrame', true)
    canvas:put(mat_x + 14, kb_y + 1, '/', 'BaDashFrame', true)
    canvas:put(mat_x,      kb_y + 2, '/[][][][][][]/', 'BaDashFrame', true)
    canvas:put(mat_x + 14, kb_y + 2, '\\_', thumb_l_hl, true)
    -- Right Voyager half (angled `\` perspective, 3 full key rows) + inner-left trackball & thumb cluster
    canvas:put(mat_x + 33, kb_y,     '\\[][][][][][]\\', 'BaDashFooter', true)
    canvas:put(mat_x + 33, kb_y,     '\\', 'BaDashFrame', true)
    canvas:put(mat_x + 46, kb_y,     '\\', 'BaDashFrame', true)
    canvas:put(mat_x + 29, kb_y + 1, '.(O)+', 'BaDashFooter', true)
    canvas:put(mat_x + 31, kb_y + 1, 'O', 'BaDashArt4', true) -- glossy red trackball
    canvas:put(mat_x + 34, kb_y + 1, '\\[][][][][][]\\', 'BaDashFooter', true)
    canvas:put(mat_x + 34, kb_y + 1, '\\', 'BaDashFrame', true)
    canvas:put(mat_x + 47, kb_y + 1, '\\', 'BaDashFrame', true)
    canvas:put(mat_x + 30, kb_y + 2, '\'-\'', 'BaDashFrame', true)
    canvas:put(mat_x + 33, kb_y + 2, '_/', thumb_r_hl, true)
    canvas:put(mat_x + 35, kb_y + 2, '\\[][][][][][]\\', 'BaDashFrame', true)
  elseif H - 1 >= stand_y + 1 and bw >= 50 then
    -- Compact 2-row angled fallback for shorter terminals (156x44)
    local kb_y = H - 1
    local mat_x = mid_x - 24
    canvas:put(mat_x + 15, kb_y,     '---.---------.---', 'BaDashFrameGrain', true)
    canvas:put(mat_x + 1,  kb_y,     '/[][][][][][]/', 'BaDashFooter', true)
    canvas:put(mat_x + 32, kb_y,     '\\[][][][][][]\\', 'BaDashFooter', true)
    canvas:put(mat_x,      kb_y + 1, '/[][][][][][]/', 'BaDashFrame', true)
    canvas:put(mat_x + 14, kb_y + 1, '\\_', thumb_l_hl, true)
    canvas:put(mat_x + 28, kb_y + 1, '(O)_/', 'BaDashFooter', true)
    canvas:put(mat_x + 29, kb_y + 1, 'O', 'BaDashArt4', true)
    canvas:put(mat_x + 31, kb_y + 1, '_/', thumb_r_hl, true)
    canvas:put(mat_x + 33, kb_y + 1, '\\[][][][][][]\\', 'BaDashFrame', true)
  end
end

--- Draw the cozy Christmas cat (with its tiny festive red bow collar `^`) across all poses:
--- perched watching snowfall, curled sleeping, stretching, walking, crouching & leaping!
---@param canvas BA.dashboard.Canvas
---@param cx integer left anchor x
---@param foot_y integer surface row (radiator top or desk row above keyboard)
---@param H integer canvas height
---@param cs table cat state
local function draw_christmas_cat(canvas, cx, foot_y, H, cs)
  local pose = cs.pose or 'perch'
  if pose == 'perch' then
    -- Perched upright watching the snowfall & holiday lights, with tiny festive red bow `^`
    canvas:put(cx + 4, foot_y - 3, '/\\_/\\', 'BaDashFooter', true)
    canvas:put(cx + 3, foot_y - 2, '( ' .. (cs.eyes or 'o.o') .. ' )', 'BaDashFooter', true)
    canvas:put(cx + 5, foot_y - 2, cs.eyes or 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 2, foot_y - 1, '/  ^  \\', 'BaDashFooter', true)
    canvas:put(cx + 5, foot_y - 1, '^', 'BaDashArt4', true) -- festive red bow collar
    canvas:put(cx - 1, foot_y,     (cs.tail or '~--') .. '(_)_(_)', 'BaDashFooter', true)
    canvas:put(cx + 2, foot_y,     '(_)_(_)', 'BaDashDesc', true)
  elseif pose == 'sleep_l' then
    if cs.z and cs.z ~= '   ' then
      if cs.loc == 'desk' then
        canvas:put(cx + 12, foot_y - 2, cs.z, 'BaDashFrameGrain')
      else
        canvas:put(cx + 5, foot_y - 3, cs.z, 'BaDashFrameGrain')
      end
    end
    canvas:put(cx + 1, foot_y - 2, '/\\_/\\  .--.', 'BaDashFooter', true)
    canvas:put(cx,     foot_y - 1, '( ' .. (cs.face or '-.-') .. ' )/    \\', 'BaDashFooter', true)
    canvas:put(cx + 2, foot_y - 1, cs.face or '-.-', 'BaDashDesc', true)
    canvas:put(cx + 1, foot_y,     '(")^(")', 'BaDashDesc', true)
    canvas:put(cx + 4, foot_y,     '^', 'BaDashArt4', true) -- tiny red bow tucked between paws
    canvas:put(cx + 11, foot_y,    '~\\', 'BaDashFooter', true)
    if cs.hang_tail and foot_y + 1 <= H then
      canvas:put(cx + 13, foot_y + 1, cs.tail or '\\', 'BaDashFooter', true)
    end
  elseif pose == 'stretch_r' then
    canvas:put(cx + 1, foot_y - 2, '.---. /\\_/\\', 'BaDashFooter', true)
    canvas:put(cx,     foot_y - 1, '/  _ \\( o.o )', 'BaDashFooter', true)
    canvas:put(cx + 8, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 1, foot_y,     '| |    | |', 'BaDashDesc', true)
  elseif pose == 'stretch_l' then
    canvas:put(cx + 1, foot_y - 2, '/\\_/\\ .---.', 'BaDashFooter', true)
    canvas:put(cx,     foot_y - 1, '( o.o )/ _  \\', 'BaDashFooter', true)
    canvas:put(cx + 2, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 2, foot_y,     '| |    | |', 'BaDashDesc', true)
  elseif pose == 'walk_r' then
    local legs = cs.stride and '/ \\   / \\' or '| |   | |'
    canvas:put(cx + 1, foot_y - 2, '|  .---./\\_/\\', 'BaDashFooter', true)
    canvas:put(cx + 1, foot_y - 1, '\\_/    ( o.o)', 'BaDashFooter', true)
    canvas:put(cx + 10, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 3, foot_y,     legs, 'BaDashDesc', true)
  elseif pose == 'walk_l' then
    local legs = cs.stride and '/ \\   / \\' or '| |   | |'
    canvas:put(cx,     foot_y - 2, '/\\_/\\.---.  |', 'BaDashFooter', true)
    canvas:put(cx,     foot_y - 1, '(o.o )    \\_/', 'BaDashFooter', true)
    canvas:put(cx + 1, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 2, foot_y,     legs, 'BaDashDesc', true)
  elseif pose == 'crouch_r' then
    canvas:put(cx + 6, foot_y - 2, '/\\_/\\', 'BaDashFooter', true)
    canvas:put(cx + 1, foot_y - 1, '.--._( o.o )', 'BaDashFooter', true)
    canvas:put(cx + 8, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx,     foot_y,     '/~~  (")_(")', 'BaDashDesc', true)
  elseif pose == 'crouch_l' then
    canvas:put(cx + 1, foot_y - 2, '/\\_/\\', 'BaDashFooter', true)
    canvas:put(cx,     foot_y - 1, '( o.o )_.--.', 'BaDashFooter', true)
    canvas:put(cx + 2, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 1, foot_y,     '(")_(")  ~~\\', 'BaDashDesc', true)
  elseif pose == 'leap_r' then
    canvas:put(cx + 3, foot_y - 2, '.--./\\_/\\', 'BaDashFooter', true)
    canvas:put(cx + 1, foot_y - 1, '__/    (o.o)', 'BaDashFooter', true)
    canvas:put(cx + 9, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx,     foot_y,     '/          \\', 'BaDashDesc', true)
  elseif pose == 'leap_l' then
    canvas:put(cx + 1, foot_y - 2, '/\\_/\\.--.', 'BaDashFooter', true)
    canvas:put(cx + 1, foot_y - 1, '(o.o)    \\__', 'BaDashFooter', true)
    canvas:put(cx + 2, foot_y - 1, 'o.o', 'BaDashDesc', true)
    canvas:put(cx + 1, foot_y,     '/          \\', 'BaDashDesc', true)
  end
end

--- Build a calm Christmas cat roaming timeline:
---   Perched on radiator right (~24s on launch) -> walks left beside stocking & sleeps (~60s) ->
---   walks to radiator right & leaps to desk under monitor above keyboard (~60s) -> leaps back!
---@return { states: table[], intervals: integer[] }
local function build_christmas_cat_timeline()
  local states, intervals = {}, {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end

  local perch_cycle = {
    { eyes = 'o.o', tail = '~--' },
    { eyes = 'o.o', tail = '-~-' },
    { eyes = '-.-', tail = '--~' },
    { eyes = 'o.o', tail = '-~-' },
  }
  local sleep_cycle = {
    { z = '  z', face = '-.-', tail = '\\' },
    { z = ' z ', face = '-.-', tail = '|'  },
    { z = '  Z', face = '-w-', tail = '/'  },
    { z = '   ', face = '-.-', tail = '|'  },
  }

  local function push_perch(beats, ms_per_beat)
    for i = 1, beats do
      local pc = perch_cycle[((i - 1) % #perch_cycle) + 1]
      push({ loc = 'rad_r', pose = 'perch', eyes = pc.eyes, tail = pc.tail }, ms_per_beat)
    end
  end

  local function push_sleep(loc, beats, ms_per_beat, hang_tail)
    for i = 1, beats do
      local sc = sleep_cycle[((i - 1) % #sleep_cycle) + 1]
      push({
        loc = loc,
        pose = 'sleep_l',
        z = sc.z,
        face = sc.face,
        tail = sc.tail,
        hang_tail = hang_tail,
      }, ms_per_beat)
    end
  end

  -- 1. Opens perched alertly on the RIGHT side of the radiator watching the snowfall (~24s)
  push_perch(9, 2600)

  -- 2. Stretches and walks left beside the hanging Christmas stocking, then curls up for ~60s!
  push({ loc = 'rad_r', pose = 'stretch_l' }, 1400)
  local rad_steps = 6
  for i = 1, rad_steps do
    push({
      loc = 'rad_walk',
      t = 1.0 - ((i - 1) / (rad_steps - 1)),
      pose = 'walk_l',
      stride = (i % 2 == 1),
    }, 380)
  end
  push_sleep('rad_l', 21, 2850, true)

  -- 3. Wakes up, stretches, walks back to radiator right edge, crouches & leaps to the desk!
  push({ loc = 'rad_l', pose = 'stretch_r' }, 1400)
  for i = 1, rad_steps do
    push({
      loc = 'rad_walk',
      t = (i - 1) / (rad_steps - 1),
      pose = 'walk_r',
      stride = (i % 2 == 1),
    }, 380)
  end
  push({ loc = 'rad_r', pose = 'crouch_r' }, 900)
  local leap_arc = {
    { t = 0.20, arc = -2 },
    { t = 0.50, arc = -3 },
    { t = 0.80, arc = -2 },
  }
  for _, la in ipairs(leap_arc) do
    push({ loc = 'jump_to_desk', t = la.t, arc = la.arc, pose = 'leap_r' }, 320)
  end
  local dw_n = 6
  for i = 1, dw_n do
    push({
      loc = 'desk_walk_in',
      t = (i - 1) / (dw_n - 1),
      pose = 'walk_r',
      stride = (i % 2 == 1),
    }, 360)
  end

  -- 4. Sleeps curled up on the desk right under the monitor & above the ZSA Voyager (~60s!)
  push_sleep('desk', 21, 2850, false)

  -- 5. Wakes up, stretches, walks left to desk edge & leaps gracefully back onto radiator right!
  push({ loc = 'desk', pose = 'stretch_l' }, 1400)
  for i = 1, dw_n do
    push({
      loc = 'desk_walk_out',
      t = 1.0 - ((i - 1) / (dw_n - 1)),
      pose = 'walk_l',
      stride = (i % 2 == 1),
    }, 360)
  end
  push({ loc = 'desk_edge', pose = 'crouch_l' }, 900)
  for _, la in ipairs(leap_arc) do
    push({ loc = 'jump_to_rad', t = la.t, arc = la.arc, pose = 'leap_l' }, 320)
  end

  -- 6. Settles back perched on the radiator right (~36s + 24s on loop = ~60s total!)
  push_perch(14, 2600)

  return { states = states, intervals = intervals }
end

local XMAS_CAT_TIMELINE = build_christmas_cat_timeline()

--- Draw a distant pre-New-Year courtyard firework (launch -> pop -> bloom -> fading embers),
--- strictly clipped to the sky pane inside `(x1..x2, y1..y2)`.
---@param canvas BA.dashboard.Canvas
---@param fx integer burst center x
---@param fy integer burst center y
---@param y_launch integer rooftop y where the rocket emerges
---@param clip { x1: integer, x2: integer, y1: integer, y2: integer }
---@param fw table firework state
local function draw_firework(canvas, fx, fy, y_launch, clip, fw)
  local function put(x, y, ch, hl)
    if x >= clip.x1 and x <= clip.x2 and y >= clip.y1 and y <= clip.y2 then
      canvas:put(x, y, ch, hl, true)
    end
  end
  local stage = fw.stage
  local c1 = fw.c1 or 'BaDashArt4'
  local c2 = fw.c2 or 'BaDashArt3'

  if stage == 'launch1' then
    local ry = math.min(y_launch - 1, fy + math.max(2, math.floor((y_launch - fy) * 0.6)))
    put(fx, ry,     '^', 'BaDashHeader')
    put(fx, ry + 1, '|', 'BaDashArt3')
    put(fx, ry + 2, ':', 'BaDashArt1')
  elseif stage == 'launch2' then
    local ry = math.min(y_launch - 1, fy + math.max(1, math.floor((y_launch - fy) * 0.25)))
    put(fx, ry,     '*', 'BaDashHeader')
    put(fx, ry + 1, '|', 'BaDashArt3')
    put(fx, ry + 2, '.', 'BaDashArt1')
  elseif stage == 'pop' then
    put(fx - 1, fy - 1, '\\', c2); put(fx, fy - 1, '|', c1); put(fx + 1, fy - 1, '/', c2)
    put(fx - 2, fy,     '-',  c1); put(fx - 1, fy, '-', c2); put(fx, fy, '*', 'BaDashHeader')
    put(fx + 1, fy,     '-',  c2); put(fx + 2, fy, '-', c1)
    put(fx - 1, fy + 1, '/',  c2); put(fx, fy + 1, '|', c1); put(fx + 1, fy + 1, '\\', c2)
  elseif stage == 'bloom' then
    put(fx - 4, fy - 2, '*', c1); put(fx, fy - 2, '|', c2); put(fx + 4, fy - 2, '*', c1)
    put(fx - 2, fy - 1, '\\', c2); put(fx, fy - 1, '|', c1); put(fx + 2, fy - 1, '/', c2)
    put(fx - 4, fy,     '*', c2); put(fx - 2, fy, '-', c1); put(fx, fy, '+', 'BaDashHeader')
    put(fx + 2, fy,     '-', c1); put(fx + 4, fy, '*', c2)
    put(fx - 2, fy + 1, '/', c2); put(fx, fy + 1, '|', c1); put(fx + 2, fy + 1, '\\', c2)
    put(fx - 4, fy + 2, '*', c1); put(fx, fy + 2, '|', c2); put(fx + 4, fy + 2, '*', c1)
  elseif stage == 'fade1' then
    put(fx - 4, fy - 1, '.', c1); put(fx, fy - 1, '.', c2); put(fx + 4, fy - 1, '.', c1)
    put(fx - 5, fy,     "'", c2); put(fx - 2, fy, '.', c1); put(fx + 2, fy, '.', c1); put(fx + 5, fy, "'", c2)
    put(fx - 3, fy + 1, '.', c2); put(fx, fy + 1, "'", c1); put(fx + 3, fy + 1, '.', c2)
    put(fx - 4, fy + 2, '.', 'BaDashFooter'); put(fx + 4, fy + 2, '.', 'BaDashFooter')
  elseif stage == 'fade2' then
    put(fx - 4, fy + 1, '.', 'BaDashFrameGrain'); put(fx, fy + 1, "'", c1); put(fx + 4, fy + 1, '.', 'BaDashFrameGrain')
    put(fx - 2, fy + 2, "'", 'BaDashFooter'); put(fx + 2, fy + 2, "'", 'BaDashFooter')
  end
end

--- Build a rare, festive Russian pre-New-Year courtyard fireworks timeline (~16-24s calm gaps).
---@return { states: table[], intervals: integer[] }
local function build_fireworks_timeline()
  local states, intervals = {}, {}
  local function push(st, ms)
    states[#states + 1] = st
    intervals[#intervals + 1] = ms
  end
  local function push_shot(fx_frac, fy_frac, c1, c2)
    push({ stage = 'launch1', fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2 }, 220)
    push({ stage = 'launch2', fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2 }, 220)
    push({ stage = 'pop',     fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2, glint = c2 }, 260)
    push({ stage = 'bloom',   fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2, glint = c1 }, 440)
    push({ stage = 'fade1',   fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2 }, 420)
    push({ stage = 'fade2',   fx = fx_frac, fy = fy_frac, c1 = c1, c2 = c2 }, 360)
  end

  -- Calm snowy opening (~8s so you see one early, then rarer ~18-24s intervals)
  push({ stage = 'none' }, 8000)
  -- Shot 1: Festive crimson & gold burst on the left-center sky above the panelka
  push_shot(0.32, 0.45, 'BaDashArt4', 'BaDashArt3')
  push({ stage = 'none' }, 18500)
  -- Shot 2: Emerald & gold burst slightly further right
  push_shot(0.54, 0.38, 'BaDashArt2', 'BaDashArt3')
  push({ stage = 'none' }, 22000)
  -- Shot 3: Brief celebratory double-salvo (icy cyan-white followed closely by crimson-gold!)
  push_shot(0.28, 0.42, 'BaDashHeaderAccent', 'BaDashHeader')
  push({ stage = 'none' }, 900)
  push_shot(0.52, 0.34, 'BaDashArt4', 'BaDashArt3')
  push({ stage = 'none' }, 16000)

  return { states = states, intervals = intervals }
end

local FIREWORKS_TIMELINE = build_fireworks_timeline()

---@type BA.dashboard.Theme
return {
  id = 'christmas_desk',
  label = 'WINTER STUDY // XMAS',

  -- Dim midnight winter room; festive warmth & icy neon glow ONLY emanate from garlands, neon sign, lamp, candle & floodlight!
  palette = {
    Normal       = { fg = '#dde4ee', bg = '#10131a', ctermfg = 254, ctermbg = 233, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#566073',                 ctermfg = 60,                 cterm16_fg = 'DarkGrey' },
    FrameGrain   = { fg = '#2e3442',                 ctermfg = 237,                cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#95a5bd', bold = true,    ctermfg = 109,                cterm16_fg = 'Grey' },
    Header       = { fg = '#eef4fc', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#56d4e8', bold = true,    ctermfg = 80,                 cterm16_fg = 'Cyan' },
    Icon         = { fg = '#5eb878',                 ctermfg = 78,                 cterm16_fg = 'Green' },
    Key          = { fg = '#f5c25b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Desc         = { fg = '#e4ebf5',                 ctermfg = 254,                cterm16_fg = 'White' },
    Title        = { fg = '#56d4e8', bold = true,    ctermfg = 80,                 cterm16_fg = 'Cyan' },
    Dir          = { fg = '#4f5a6e',                 ctermfg = 240,                cterm16_fg = 'DarkGrey' },
    File         = { fg = '#d4dde8',                 ctermfg = 252,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#8491a6',                 ctermfg = 103,                cterm16_fg = 'Grey' },
    Special      = { fg = '#5eb878', bold = true,    ctermfg = 78,                 cterm16_fg = 'Green' },
    Art1         = { fg = '#ad7d4c',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#4ea667', bold = true,    ctermfg = 71,                 cterm16_fg = 'Green' },
    Art3         = { fg = '#f7c95c', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#d94c4c', bold = true,    ctermfg = 167,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#7eb8db',                 ctermfg = 110,                cterm16_fg = 'Cyan' },
  },

  -- Clean CRT terminal pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' _   _  _____   ___  __   __  ___  __   __      ', hl = 'BaDashHeader' } },
    { { '| \\ | || ____| / _ \\ \\ \\ / / |_ _||  \\ /  |     ', hl = 'BaDashHeader' } },
    { { '|  \\| ||  _|  | | | | \\ V /   | | | |\\ /| |     ', hl = 'BaDashHeaderAccent' } },
    { { '| |\\  || |___ | |_| |  \\ /   _| |_| | v | |     ', hl = 'BaDashHeaderAccent' } },
    { { '|_| \\_||_____| \\___/    v   |_____|_|   |_|     ', hl = 'BaDashTitle' } },
  },

  subtitle = {
    { '* ', hl = 'BaDashArt4' },
    { 'snowy window // garlands & hot cocoa', hl = 'BaDashFooter' },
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
    'snowflakes drift past the panelka, pine lights glow inside',
    'garlands lit, marshmallows melting, radiator purring warm',
    'december midnight -- quiet snowfall and crisp code',
    'neon frost on the wall, warm cocoa by the voyager',
    'cold blizzard outside, cozy holiday glow indoors',
  },

  -- Ambient togglable weather: gentle drifting winter sparkles / snow-dust motes indoors
  weather = {
    kind = 'snow',
    interval_ms = 620,
    max_particles = 5,
    spawn_chance = 0.20,
    glyphs = { '.', '.', '.', '*' },
    hls = { 'BaDashFrameGrain', 'BaDashFooter', 'BaDashArtDim' },
  },

  -- Quiet winter room molding frame anchored near the window borders
  frame = {
    style = 'christmas_room',
    anchor = 'window',
    top_label = 'WINTER STUDY // XMAS',
    bottom_label = 'snow, garlands & cocoa',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      return {
        rail_width = 3,
        top = winter_molding(ctx.width, '+==', '==+', ctx.top_label),
        bottom = winter_molding(ctx.width, '+==', '==+', ctx.bottom_label),
        left = function(rel)
          local ch = (rel % 5 == 0) and '|' or ':'
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = 'BaDashFrameGrain' },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = (rel % 5 == 0) and '|' or ':'
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = 'BaDashFrameGrain' },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CHRISTMAS MIDNIGHT STUDY CANVAS:
  --   Top:          Evergreen pine garland with twinkling gold/crimson/neon-cyan Christmas lights
  --   Left wall:    Wide snowy window (hanging neon star, snow-capped panelka, swirling snow, feathered floodlight),
  --                 mini sill Christmas tree & candle, wide radiator with holiday stocking (left) & perched cat (right!)
  --   Center:       24" monitor + ZSA Voyager split keyboard (holiday RGB thumbs) + mouse on dark desk mat
  --   Right wall:   Wide 3-tier wall bookshelf draped with festive garland & gift box, glowing neon snowflake wall sign,
  --                 mid-height shaded table lamp & Nordic-knit marshmallow hot-cocoa mug with candy cane!
  backdrop = {
    mask_pad_x = 2,
    mask_pad_y = 0,
    layers = {
      -- Soft hot-cocoa steam curling up from the festive knit mug (~1.55s)
      steam = {
        interval_ms = 1550,
        initial_delay_ms = 900,
        states = {
          { s1 = '  (  )   ', s2 = '   )  (  ', s3 = '  (  )   ' },
          { s1 = '   )  (  ', s2 = '  (  )   ', s3 = '   ) (   ' },
          { s1 = '  ( )    ', s2 = '   ) (   ', s3 = '  (  )   ' },
          { s1 = '   ) (   ', s2 = '  ( )    ', s3 = '   )  (  ' },
        },
      },
      -- Gentle snowflakes drifting down outside the apartment window (~900ms)
      win_snow = {
        interval_ms = 900,
        initial_delay_ms = 700,
        states = { 1, 2, 3, 4, 5, 6 },
      },
      -- Standing outdoor floodlight + warm candle flame & monitor LED
      flood = {
        interval_ms = { 4800, 320, 260, 4200 },
        initial_delay_ms = 2200,
        states = {
          { lamp = '[===]', beam = true,  led = '*', flame = '^' },
          { lamp = '[---]', beam = false, led = '*', flame = '(' },
          { lamp = '[===]', beam = true,  led = '+', flame = ')' },
          { lamp = '[===]', beam = true,  led = '*', flame = '^' },
        },
      },
      -- Twinkling Christmas garlands, neon snowflake hum & festive tree ornaments (~1.9s)
      holiday = {
        interval_ms = 1900,
        initial_delay_ms = 1100,
        states = { 1, 2, 3, 4 },
      },
      -- Late-night holiday apartments glowing in the snow-capped panelka (~5.2s)
      panelka = {
        interval_ms = 5200,
        initial_delay_ms = 3000,
        states = { 1, 2, 3, 4 },
      },
      -- Roaming Christmas cat: perched on radiator right -> walks beside stocking (~1m) ->
      -- leaps to desk under monitor above keyboard (~1m) -> leaps back to radiator!
      cat = {
        interval_ms = XMAS_CAT_TIMELINE.intervals,
        initial_delay_ms = XMAS_CAT_TIMELINE.intervals[1],
        states = XMAS_CAT_TIMELINE.states,
      },
      -- Rare distant Russian pre-New-Year fireworks bursting behind the snowy panelka
      fireworks = {
        interval_ms = FIREWORKS_TIMELINE.intervals,
        initial_delay_ms = FIREWORKS_TIMELINE.intervals[1],
        states = FIREWORKS_TIMELINE.states,
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local desk_back = H - 5
      local sphase = s.win_snow or 1
      local hphase = s.holiday or 1

      local left_space = mask and (mask.left - 5) or math.floor(W * 0.25)
      local right_start = mask and (mask.right + 6) or math.floor(W * 0.75)
      local right_space = W - right_start + 1
      local has_left_wall = (left_space >= 24) and (H >= 24)
      local desk_left = has_left_wall and math.max(left_space + 1, mask.left - 3) or 1

      local bulb_hls = { 'BaDashArt3', 'BaDashArt4', 'BaDashHeaderAccent', 'BaDashArt3' }

      -- 0. CEILING EVERGREEN PINE GARLAND WITH TWINKLING MULTI-COLOR CHRISTMAS LIGHTS (edge-to-edge, rows 1..2)
      if H >= 24 then
        local span = 20
        local count = math.max(1, math.floor((W - 2) / span))
        local x = math.max(2, math.floor((W - count * span) / 2) + 1)
        for i = 0, count - 1 do
          canvas:put(x, 1, '~~v.', 'BaDashArt2')
          canvas:put(x + 4, 2, '\'~v~~v~~v~~\'', 'BaDashArt2')
          canvas:put(x + 16, 1, '.v~~', 'BaDashArt2')
          local c1 = bulb_hls[((i + hphase) % #bulb_hls) + 1]
          local c2 = bulb_hls[((i + hphase + 1) % #bulb_hls) + 1]
          local c3 = bulb_hls[((i + hphase + 2) % #bulb_hls) + 1]
          canvas:put(x + 6,  2, ((i + hphase) % 2 == 0) and '*' or 'o', c1, true)
          canvas:put(x + 10, 2, ((i + hphase + 1) % 2 == 0) and '*' or 'o', c2, true)
          canvas:put(x + 14, 2, ((i + hphase) % 2 == 1) and '*' or 'o', c3, true)
          x = x + span
        end
      end

      -- 1. LEFT WALL: WIDE SNOWY APARTMENT WINDOW + HANGING NEON STAR + SNOW-CAPPED PANELKA + RADIATOR & CAT!
      local rad_geom = nil
      if has_left_wall then
        local wx = 1
        local ww = left_space - 4 -- 2 cols for straight right curtain + 2 cols clean gap before monitor bezel
        local wy = 4
        local wbot = math.max(wy + 16, desk_back - 6)
        local sill_y = wbot + 1
        local transom_y = wy + 5

        -- Dark curtain rod with festive little pine/holly sprig near the finial
        canvas:put(1, wy - 1, string.rep('=', ww + 1) .. 'o', 'BaDashFrame', true)
        canvas:put(ww, wy - 1, '*', 'BaDashArt4', true)

        -- Wide window outer frame
        canvas:put(wx, wy,   string.rep('-', ww - 1) .. '+', 'BaDashFrame', true)
        canvas:put(wx, wbot, string.rep('-', ww - 1) .. '+', 'BaDashFrame', true)
        for y = wy + 1, wbot - 1 do
          canvas:put(wx + ww - 1, y, '|', 'BaDashFrame', true)
        end

        -- Distant 9-story snow-capped post-Soviet panelka looming across the snowy courtyard!
        local p_w = 23
        local p_x = wx + 2
        local p_top = wbot - 12
        local pphase = s.panelka or 1
        local fw = s.fireworks or { stage = 'none' }

        -- Rare distant pre-New-Year fireworks streaking up from behind the snowy panelka!
        if fw.stage and fw.stage ~= 'none' and p_top > transom_y + 3 then
          local sky_top = transom_y + 1
          local sky_bot = p_top - 1
          local fw_x = wx + math.max(5, math.min(ww - 10, math.floor(ww * (fw.fx or 0.35))))
          local fw_y = sky_top + math.max(2, math.min(sky_bot - sky_top - 1, math.floor((sky_bot - sky_top) * (fw.fy or 0.42))))
          draw_firework(canvas, fw_x, fw_y, p_top, {
            x1 = wx + 1,
            x2 = wx + ww - 2,
            y1 = wy + 1,
            y2 = sky_bot,
          }, fw)
        end

        if p_top > transom_y + 2 and p_x + p_w < wx + ww - 2 then
          -- Snow-dusted rooftop TV antenna & prefab elevator shaft
          canvas:put(p_x + 5,  p_top - 2, '_|_', 'BaDashFrameGrain', true)
          canvas:put(p_x + 12, p_top - 2, '.====.', fw.glint or 'BaDashHeader', true) -- snow cap on elevator roof!
          canvas:put(p_x + 6,  p_top - 1, '|', 'BaDashFrameGrain', true)
          canvas:put(p_x + 12, p_top - 1, '|    |', 'BaDashFrameGrain', true)
          -- Thick white snowdrift cap resting along the flat concrete roof parapet (catches firework glint!)
          canvas:put(p_x, p_top, '~' .. string.rep('=', p_w - 2) .. '~', fw.glint or 'BaDashHeader', true)

          local floors = {
            { dy = 1, kind = 'win' },
            { dy = 2, kind = 'seam' },
            { dy = 3, kind = 'win' },
            { dy = 4, kind = 'win' },
            { dy = 5, kind = 'seam' },
            { dy = 6, kind = 'win' },
            { dy = 7, kind = 'win' },
            { dy = 8, kind = 'seam' },
            { dy = 9, kind = 'win' },
            { dy = 10, kind = 'win' },
          }
          -- Warm holiday apartments + one twinkling green Christmas tree window across the courtyard!
          local lit_apts = {
            { dy = 1, bay = 2, hl = 'BaDashArt1',   ch = ':', phases = nil },
            { dy = 3, bay = 4, hl = 'BaDashArt3',   ch = '#', phases = { 1, 2, 4 } },
            { dy = 4, bay = 2, hl = 'BaDashArt2',   ch = '*', phases = nil }, -- holiday tree glowing in window!
            { dy = 6, bay = 1, hl = 'BaDashArt1',   ch = ':', phases = { 1, 3, 4 } },
            { dy = 7, bay = 3, hl = 'BaDashArtDim', ch = '#', phases = { 2, 3 } }, -- late-night TV blue glow
            { dy = 7, bay = 5, hl = 'BaDashArt3',   ch = ':', phases = nil },
            { dy = 9, bay = 4, hl = 'BaDashArt4',   ch = '*', phases = { 1, 2, 3 } },
          }
          for _, fl in ipairs(floors) do
            local fy = p_top + fl.dy
            if fy < wbot then
              if fl.kind == 'seam' then
                canvas:put(p_x, fy, '|-----[=]-----[=]-----|', 'BaDashFrameGrain', true)
                -- Light dusting of snow on the concrete balcony ledges
                canvas:put(p_x + 7,  fy, '=', 'BaDashHeader', true)
                canvas:put(p_x + 15, fy, '=', 'BaDashHeader', true)
              else
                canvas:put(p_x, fy, '| [ ] [ ] [ ] [ ] [ ] |', 'BaDashFrameGrain', true)
              end
            end
          end
          -- Snowy courtyard drift at the base of the panelka
          if p_top + 11 < wbot then
            canvas:put(p_x, p_top + 11, '~=========[ ]=========~', 'BaDashArtDim', true)
          end
          for _, apt in ipairs(lit_apts) do
            local on = true
            if apt.phases then
              on = false
              for _, ph in ipairs(apt.phases) do
                if ph == pphase then
                  on = true
                  break
                end
              end
            end
            if on then
              local fy = p_top + apt.dy
              local bx = p_x + 2 + (apt.bay - 1) * 4
              if fy < wbot then
                canvas:put(bx, fy, '[' .. apt.ch .. ']', apt.hl, true)
              end
            end
          end
        end

        -- Standing outdoor street floodlight casting a soft 3-tier feathered beam through the swirling snow!
        local fl_x = wx + ww - 7
        local fl_top = transom_y + 2
        for y = fl_top + 1, wbot - 1 do
          canvas:put(fl_x + 2, y, '|', 'BaDashFrameGrain', true)
        end
        canvas:put(fl_x - 1, fl_top,     s.flood.lamp, 'BaDashArt3', true)
        canvas:put(fl_x + 1, fl_top - 1, '~~~', 'BaDashHeader', true) -- little snow cap on floodlight hood!

        if s.flood.beam then
          local cone_h = math.min(14, (wbot - 1) - (fl_top + 1))
          for dy = 1, cone_h do
            local cy = fl_top + dy
            local progress = dy / math.max(1, cone_h)
            local c_left = math.max(wx + 2, fl_x - 1 - math.floor(dy * 1.15))
            local c_right = math.min(fl_x + 1, fl_x + 2 - math.floor(dy * 0.16))

            local edge_hl = progress < 0.30 and 'BaDashArt3'
              or (progress < 0.65 and 'BaDashArt1' or 'BaDashFrameGrain')
            local core_hl = progress < 0.35 and 'BaDashArt3'
              or (progress < 0.70 and 'BaDashArt1' or 'BaDashFooter')

            if progress < 0.55 then
              canvas:put(c_left, cy, progress < 0.30 and '/' or ':', edge_hl)
              if c_right > c_left + 1 then
                canvas:put(c_right, cy, progress < 0.30 and '\\' or ':', edge_hl)
              end
            end

            for gx = c_left + 1, c_right - 1 do
              local span = math.max(1, c_right - c_left)
              local edge_dist = math.min(gx - c_left, c_right - gx) / span
              local h = (gx * 3 + cy * 5 - sphase) % 7
              if progress < 0.30 then
                local ch = (h == 0 or h == 3) and '*' or (h == 1 and ':' or '.')
                canvas:put(gx, cy, ch, core_hl)
              elseif progress < 0.65 then
                if edge_dist > 0.15 or h % 2 == 0 then
                  if h == 0 then
                    canvas:put(gx, cy, '*', 'BaDashHeader') -- snow crystal catching warm floodlight!
                  elseif h == 2 or h == 4 then
                    canvas:put(gx, cy, '.', core_hl)
                  elseif h == 5 then
                    canvas:put(gx, cy, ':', edge_hl)
                  end
                end
              else
                if edge_dist > 0.20 and (h == 1 or h == 4) then
                  canvas:put(gx, cy, h == 1 and '.' or "'", 'BaDashFrameGrain')
                end
              end
            end
          end
          -- Soft warm-lit snowbank drift on the wet courtyard beneath the floodlight
          local p_x = math.max(wx + 3, fl_x - 10)
          local p_w = math.min(10, (wx + ww - 3) - p_x)
          if p_w >= 4 then
            canvas:put(p_x, wbot - 1, string.rep('~', p_w), 'BaDashArt1')
          end
        end

        -- Gentle winter snowfall drifting across the FULL windowpane (wx .. wx + ww - 2),
        -- drawn AFTER the snowy panelka & outdoor floodlight pole so snow fills the entire glass!
        local snow_offs = { 0, 4, 2, 5, 1, 3, 4, 1, 5, 2, 0, 3, 1 }
        for y = wy + 1, wbot - 1 do
          for x = wx, wx + ww - 2 do
            local diag = x + y
            local dmod = diag % 5
            if dmod == 0 or dmod == 2 then
              local off = snow_offs[(diag % #snow_offs) + 1]
              local phase = (y - (sphase - 1) + off) % 6
              if phase == 0 then
                local flake = ((x + y) % 2 == 0) and '*' or '+'
                canvas:put(x, y, flake, 'BaDashHeader')
              elseif phase == 3 and dmod == 0 then
                canvas:put(x, y, '.', 'BaDashArtDim')
              end
            end
          end
        end

        -- Classic upper horizontal transom bar + glowing NEON STAR hanging in the upper windowpane!
        canvas:put(wx, transom_y, string.rep('-', ww - 1) .. '+', 'BaDashFrame', true)
        local t_mid = wx + math.floor(ww * 0.45)
        for y = wy + 1, transom_y - 1 do
          canvas:put(t_mid, y, '|', 'BaDashFrame', true)
        end
        canvas:put(t_mid, wy, '+', 'BaDashFrame', true)
        canvas:put(t_mid, transom_y, '+', 'BaDashFrame', true)
        -- Glowing icy-cyan neon hanging star ornament suspended inside the right upper transom glass!
        local ns_x = t_mid + math.max(4, math.floor((wx + ww - 1 - t_mid) / 2))
        if ns_x + 2 < wx + ww - 1 and transom_y - wy >= 4 then
          local star_hl = (hphase % 2 == 0) and 'BaDashHeaderAccent' or 'BaDashHeader'
          canvas:put(ns_x,     wy + 1, '|', 'BaDashFrameGrain', true)
          canvas:put(ns_x - 1, wy + 2, '\\|/', star_hl, true)
          canvas:put(ns_x - 2, wy + 3, '-(' .. ((hphase % 2 == 0) and '*' or '+') .. ')-', star_hl, true)
          canvas:put(ns_x - 1, wy + 4, '/|\\', 'BaDashArtDim', true)
        end
        local latch_y = transom_y + math.floor((wbot - transom_y) * 0.5)
        canvas:put(wx + ww - 1, latch_y, '[', 'BaDashFooter', true)

        -- Straight floor-length festive deep-crimson curtain draping down the right side of the window
        for y = wy, H do
          canvas:put(wx + ww, y, '||', 'BaDashArt4', true)
        end

        -- Deep wooden window sill + MINI TABLETOP CHRISTMAS TREE (left) & glowing holiday jar candle (right)!
        canvas:put(wx, sill_y, string.rep('=', ww) .. '=', 'BaDashFrame', true)
        local tr_x = wx + 3
        if wbot - 4 > transom_y then
          canvas:put(tr_x + 1, wbot - 4, '*', 'BaDashArt3', true) -- golden star topper!
          canvas:put(tr_x,     wbot - 3, '/^\\', 'BaDashArt2', true)
          canvas:put(tr_x - 1, wbot - 2, '/o~*\\', 'BaDashArt2', true)
          canvas:put(tr_x,     wbot - 2, (hphase % 2 == 0) and 'o' or '*', 'BaDashArt4', true)
          canvas:put(tr_x + 2, wbot - 2, (hphase % 2 == 0) and '*' or 'o', 'BaDashArt3', true)
          canvas:put(tr_x - 1, wbot - 1, '/*~o\\', 'BaDashArt2', true)
          canvas:put(tr_x,     wbot - 1, (hphase % 2 == 0) and '*' or 'o', 'BaDashHeaderAccent', true)
          canvas:put(tr_x + 2, wbot - 1, (hphase % 2 == 0) and 'o' or '*', 'BaDashArt4', true)
          canvas:put(tr_x,     wbot,     '\\_/', 'BaDashArt4', true)
        end
        local cd_x = wx + ww - 6
        if cd_x > tr_x + 5 then
          canvas:put(cd_x,     wbot - 2, ' ' .. s.flood.flame .. ' ', 'BaDashArt3', true)
          canvas:put(cd_x,     wbot - 1, '[|]', 'BaDashDesc', true)
          canvas:put(cd_x,     wbot,     '===', 'BaDashArt1', true)
          canvas:put(cd_x - 3, sill_y,   '=========', 'BaDashArt1', true)
          canvas:put(cd_x - 1, sill_y,   '=====', 'BaDashArt3', true)
        end

        -- WIDE CAST-IRON RADIATOR UNDER SILL + CHRISTMAS STOCKING (left) + CAT MOVED TO RIGHT SIDE OF RADIATOR!
        local rad_w = ww - 4
        if rad_w % 2 == 0 then
          rad_w = rad_w - 1
        end
        local rad_x = wx + 1
        local has_cat = (sill_y + 7 <= H) and (rad_w >= 19)
        local rad_top = has_cat and (sill_y + 4) or (sill_y + 2)
        if rad_top <= H - 2 and rad_w >= 13 then
          canvas:put(rad_x, rad_top, '.' .. string.rep('=', rad_w - 2) .. '.', 'BaDashFrame', true)
          if rad_x + rad_w + 1 < wx + ww then
            canvas:put(rad_x + rad_w, rad_top + 1, '=o', 'BaDashFooter', true)
          end
          local ribs = '|' .. string.rep(' |', math.floor((rad_w - 1) / 2))
          for y = rad_top + 1, H do
            canvas:put(rad_x, y, ribs, 'BaDashFrameGrain', true)
            canvas:put(rad_x, y, '|', 'BaDashFrame', true)
            canvas:put(rad_x + rad_w - 1, y, '|', 'BaDashFrame', true)
          end

          -- Cute festive red-and-white Christmas stocking hanging off the LEFT side of the radiator!
          if rad_top + 4 <= H then
            local st_x = rad_x + 2
            canvas:put(st_x,     rad_top,     '===', 'BaDashHeader', true) -- fluffy white stocking cuff
            canvas:put(st_x,     rad_top + 1, '|*|', 'BaDashArt4', true)
            canvas:put(st_x,     rad_top + 2, '| |', 'BaDashArt4', true)
            canvas:put(st_x - 1, rad_top + 3, '(__/', 'BaDashArt4', true)
          end

          if has_cat then
            local left_cx = rad_x + 6 -- stays cleanly right of the hanging Christmas stocking
            local right_cx = math.max(left_cx + 4, rad_x + rad_w - 15)
            local perch_cx = rad_x + rad_w - 13
            rad_geom = { left_x = left_cx, right_x = right_cx, perch_x = perch_cx, top = rad_top }
            local heat = (hphase % 2 == 0) and '~   ~' or '  ~  '
            local cs_now = s.cat or XMAS_CAT_TIMELINE.states[1]
            if cs_now.loc == 'rad_r' then
              if rad_x + 6 + 5 < right_cx then
                canvas:put(rad_x + 6, rad_top - 1, heat, 'BaDashFrameGrain')
              end
            elseif cs_now.loc == 'rad_l' then
              if left_cx + 15 < rad_x + rad_w - 2 then
                canvas:put(left_cx + 15, rad_top - 1, heat, 'BaDashFrameGrain')
              end
            else
              local wide_heat = (hphase % 2 == 0) and '~   ~   ~   ~   ~' or '  ~   ~   ~   ~  '
              canvas:put(rad_x + 6, rad_top - 1, wide_heat:sub(1, math.max(5, rad_w - 10)), 'BaDashFrameGrain')
            end
          else
            local heat = (hphase % 2 == 0) and '~   ~   ~   ~   ~' or '  ~   ~   ~   ~  '
            canvas:put(rad_x + 4, sill_y + 1, heat:sub(1, rad_w - 8), 'BaDashFrameGrain')
          end
        end
      end

      -- 2. BACK-RIGHT WALL: WIDE 3-TIER WALL-MOUNTED BOOKSHELF DRAPED WITH FESTIVE PINE GARLAND & GIFT BOX!
      local bk_bot_edge = nil
      if right_space >= 22 and H >= 24 then
        local wide_bk = (right_space >= 36) and (desk_back >= 28)
        if wide_bk then
          local bk_w = math.min(34, right_space - 6)
          local bk_x = right_start + math.max(2, math.floor((right_space - bk_w) / 2))
          local bk_bot = math.min(21, desk_back - 13)
          local bk_top = bk_bot - 14
          bk_bot_edge = bk_bot

          if bk_top >= 5 then
            -- Flat hardcover stack & small holiday ornament resting on top of the wall bookshelf
            canvas:put(bk_x + 9,  bk_top - 2, '.--------.', 'BaDashFrame', true)
            canvas:put(bk_x + 8,  bk_top - 1, '|==========|', 'BaDashArt4', true)
            canvas:put(bk_x + bk_w - 7, bk_top - 2, '.---.', 'BaDashFooter', true)
            canvas:put(bk_x + bk_w - 7, bk_top - 1, '| * |', 'BaDashHeaderAccent', true)

            -- Clean wide outer cabinet frame (solid top & bottom shelves, NO legs!)
            canvas:put(bk_x, bk_top, '+' .. string.rep('=', bk_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(bk_x, bk_bot, '+' .. string.rep('=', bk_w - 2) .. '+', 'BaDashFrame', true)
            for y = bk_top + 1, bk_bot - 1 do
              canvas:put(bk_x,          y, '|', 'BaDashFrame', true)
              canvas:put(bk_x + bk_w - 1, y, '|', 'BaDashFrame', true)
            end

            -- Festive evergreen pine garland + twinkling Christmas bulbs draped across the bookshelf crown!
            for gx = bk_x + 1, bk_x + bk_w - 2 do
              local rel = gx - bk_x
              if rel % 5 == 0 then
                local b_hl = bulb_hls[((rel + hphase) % #bulb_hls) + 1]
                canvas:put(gx, bk_top, ((rel + hphase) % 2 == 0) and '*' or 'o', b_hl, true)
              elseif rel % 2 == 0 then
                canvas:put(gx, bk_top, '~', 'BaDashArt2', true)
              end
            end

            -- Subtle warm upward glow from the table lamp catching the bottom-right underside of the shelf!
            local lit_w = math.min(13, math.floor(bk_w * 0.4))
            canvas:put(bk_x + bk_w - lit_w - 1, bk_bot, string.rep('=', lit_w) .. '+', 'BaDashArt1', true)

            local s1 = bk_top + 4
            local s2 = bk_top + 9
            canvas:put(bk_x, s1, '+' .. string.rep('-', bk_w - 2) .. '+', 'BaDashFrame', true)
            canvas:put(bk_x, s2, '+' .. string.rep('-', bk_w - 2) .. '+', 'BaDashFrame', true)

            -- Tier 1: varied novels, reference books & leaning paperbacks
            canvas:put(bk_x + 2,  s1 - 3, '._._.._.._.', 'BaDashFrameGrain', true)
            canvas:put(bk_x + 2,  s1 - 2, '| | || || |', 'BaDashArt4', true)
            canvas:put(bk_x + 2,  s1 - 1, '| | || || |', 'BaDashArt4', true)
            canvas:put(bk_x + 4,  s1 - 2, '| |', 'BaDashFooter', true)
            canvas:put(bk_x + 4,  s1 - 1, '| |', 'BaDashFooter', true)
            canvas:put(bk_x + 9,  s1 - 2, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 9,  s1 - 1, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 14, s1 - 2, '/ /', 'BaDashFrame', true)
            canvas:put(bk_x + 15, s1 - 1, '/ /', 'BaDashFrame', true)
            canvas:put(bk_x + 20, s1 - 2, '| || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 20, s1 - 1, '| || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 23, s1 - 2, '| |', 'BaDashArt2', true)
            canvas:put(bk_x + 23, s1 - 1, '| |', 'BaDashArt2', true)

            -- Tier 2: snowy pine framed print + horizontal book stack + tall volumes
            canvas:put(bk_x + 2,  s2 - 4, '+-------+', 'BaDashFrame', true)
            canvas:put(bk_x + 2,  s2 - 3, '| * /\\* |', 'BaDashFrame', true)
            canvas:put(bk_x + 4,  s2 - 3, '* /\\*', 'BaDashHeader', true)
            canvas:put(bk_x + 6,  s2 - 3, '/\\', 'BaDashArt2', true)
            canvas:put(bk_x + 2,  s2 - 2, '|  /~~\\ |', 'BaDashFrame', true)
            canvas:put(bk_x + 5,  s2 - 2, '/~~\\', 'BaDashArt2', true)
            canvas:put(bk_x + 2,  s2 - 1, '+-------+', 'BaDashFrame', true)
            canvas:put(bk_x + 13, s2 - 3, '.------.', 'BaDashFrameGrain', true)
            canvas:put(bk_x + 13, s2 - 2, '|======|', 'BaDashArt2', true)
            canvas:put(bk_x + 12, s2 - 1, '|========|', 'BaDashArt4', true)
            canvas:put(bk_x + 23, s2 - 3, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 23, s2 - 2, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 23, s2 - 1, '| || |', 'BaDashFrame', true)
            canvas:put(bk_x + 26, s2 - 3, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 26, s2 - 2, '| |', 'BaDashArtDim', true)
            canvas:put(bk_x + 26, s2 - 1, '| |', 'BaDashArtDim', true)

            -- Tier 3: vinyl records, wrapped Christmas gift box (crimson ribbon!) & leaning books
            canvas:put(bk_x + 2,  bk_bot - 3, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 2,  bk_bot - 2, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 2,  bk_bot - 1, '| || || || |', 'BaDashFooter', true)
            canvas:put(bk_x + 5,  bk_bot - 3, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 5,  bk_bot - 2, '| |', 'BaDashArt4', true)
            canvas:put(bk_x + 5,  bk_bot - 1, '| |', 'BaDashArt4', true)
            -- Little wrapped holiday gift box with red bow & ribbon!
            canvas:put(bk_x + 16, bk_bot - 3, ' .v. ', 'BaDashArt4', true)
            canvas:put(bk_x + 16, bk_bot - 2, '+-|-+', 'BaDashArt3', true)
            canvas:put(bk_x + 18, bk_bot - 2, '|', 'BaDashArt4', true)
            canvas:put(bk_x + 16, bk_bot - 1, '|+|+|', 'BaDashArt3', true)
            canvas:put(bk_x + 18, bk_bot - 1, '|', 'BaDashArt4', true)
            canvas:put(bk_x + 23, bk_bot - 2, '/ / /', 'BaDashArt1', true)
            canvas:put(bk_x + 24, bk_bot - 1, '/ / /', 'BaDashArt1', true)

            -- Trailing potted ivy perched on the top-left corner with tiny red holly berries!
            canvas:put(bk_x + 2, bk_top - 2, '\\|/', 'BaDashArt2', true)
            canvas:put(bk_x + 2, bk_top - 1, '\\_/', 'BaDashArt4', true)
            canvas:put(bk_x,     bk_top,     '/', 'BaDashArt2', true)
            canvas:put(bk_x - 1, bk_top + 1, '~|', 'BaDashArt2', true)
            canvas:put(bk_x - 1, bk_top + 2, '\\*', 'BaDashArt4', true)
            canvas:put(bk_x - 1, bk_top + 3, 'v', 'BaDashArt2', true)
          end
        else
          local sh_w = math.min(20, right_space - 4)
          local sh_x = right_start + math.max(1, math.floor((right_space - sh_w) / 2))
          local sh_y = 11
          if sh_w >= 14 and desk_back - sh_y >= 14 then
            canvas:put(sh_x, sh_y, string.rep('=', sh_w), 'BaDashFrame', true)
            canvas:put(sh_x + 2, sh_y, '~*~o~*~', 'BaDashArt2', true)
            canvas:put(sh_x + 1, sh_y - 2, '\\|/', 'BaDashArt2', true)
            canvas:put(sh_x + 1, sh_y - 1, '\\_/', 'BaDashArt4', true)
            canvas:put(sh_x + 6, sh_y - 2, '| || |', 'BaDashArt4', true)
            canvas:put(sh_x + 6, sh_y - 1, '| || |', 'BaDashArt4', true)
          end
        end
      end

      -- 3. 3D-PERSPECTIVE FOREGROUND WOODEN DESK (clipped outside monitor casing so bezel stays crisp!)
      local mon_l = mask and (mask.left - 4) or nil
      local mon_r = mask and (mask.right + 4) or nil
      local mon_bot = mask and (mask.bottom + 2) or 0
      ---@param y integer
      ---@param x1 integer
      ---@param x2 integer
      ---@param pat string
      ---@param hl string
      local function desk_span(y, x1, x2, pat, hl)
        if x2 < x1 then return end
        local function draw_seg(a, b)
          if b < a then return end
          local len = b - a + 1
          local fill = string.rep(pat, math.ceil(len / #pat) + 1):sub(1, len)
          canvas:put(a, y, fill, hl, true)
        end
        if mon_l and mon_r and y <= mon_bot then
          draw_seg(x1, math.min(x2, mon_l - 1))
          draw_seg(math.max(x1, mon_r + 1), x2)
        else
          draw_seg(x1, x2)
        end
      end

      if has_left_wall then
        if not (mon_l and desk_left >= mon_l and desk_left <= mon_r and desk_back <= mon_bot) then
          canvas:put(desk_left, desk_back, '.', 'BaDashFrame', true)
        end
        desk_span(desk_back, desk_left + 1, W, '=', 'BaDashFrame')
        for dy = 1, H - desk_back do
          local y = desk_back + dy
          local lx = math.max(1, desk_left - dy * 2)
          if not (mon_l and lx >= mon_l and lx <= mon_r and y <= mon_bot) then
            canvas:put(lx, y, '/', 'BaDashFrame', true)
          end
          local pat = (dy % 2 == 1) and '---===---===---===---===---===' or '   ~       .       ~       .  '
          desk_span(y, lx + 1, W, pat, 'BaDashFrameGrain')
        end
      else
        desk_span(desk_back, 1, W, '=', 'BaDashFrame')
        for dy = 1, H - desk_back do
          local y = desk_back + dy
          local pat = (dy % 2 == 1) and '---===---===---===---===---===' or '   ~       .       ~       .  '
          desk_span(y, 1, W, pat, 'BaDashFrameGrain')
        end
      end

      -- 4. RIGHT WALL NEON SIGN + FOREGROUND DESK OBJECTS (SHADED LAMP & NEW FESTIVE COCOA MUG!)
      if right_space >= 20 and H >= 22 then
        local wide_fg = (right_space >= 32) and (H >= 28)

        -- 4a. GLOWING ICY-CYAN NEON SNOWFLAKE WALL SIGN (mounted cleanly between the bookshelf & cocoa steam!)
        if wide_fg and bk_bot_edge and bk_bot_edge + 6 < desk_back - 3 then
          local nx = right_start + 8
          local ny = bk_bot_edge + 2
          local neon_core = (hphase == 2) and 'BaDashHeader' or 'BaDashHeaderAccent'
          local neon_halo = (hphase == 2) and 'BaDashHeaderAccent' or 'BaDashArtDim'
          -- Soft ambient icy-cyan neon glow speckles around the wall sign
          canvas:put(nx - 4, ny + 1, '.', 'BaDashFrameGrain')
          canvas:put(nx + 4, ny + 1, '.', 'BaDashFrameGrain')
          canvas:put(nx - 3, ny + 3, "'", 'BaDashFrameGrain')
          canvas:put(nx + 3, ny + 3, "'", 'BaDashFrameGrain')
          -- Crisp glowing neon snowflake LED tube emblem
          canvas:put(nx - 2, ny,     '\\ | /', neon_halo, true)
          canvas:put(nx - 4, ny + 1, '--=(*)=--', neon_core, true)
          canvas:put(nx,     ny + 1, (hphase % 2 == 0) and '*' or '+', 'BaDashHeader', true)
          canvas:put(nx - 2, ny + 2, '/ | \\', neon_halo, true)
        end

        -- 4b. SHADED TABLE LAMP (mid-lower height, warm wall halo, pull-chain & warm tabletop sheen)
        local lamp_x = wide_fg and (W - 8) or (W - 6)
        local lamp_base_y = math.min(H - 2, desk_back + 2)
        local lamp_y = wide_fg and (lamp_base_y - 12) or (lamp_base_y - 10)
        if lamp_x - 6 >= right_start + 6 then
          local shade_h = wide_fg and 5 or 4
          local shade_bot = lamp_y + shade_h - 1

          local halo_min_y = bk_bot_edge and (bk_bot_edge + 1) or 4
          local halo_min_x = wide_fg and (right_start + 15) or (right_start + 2)
          for hy = math.max(halo_min_y, lamp_y - 2), shade_bot + 5 do
            if hy >= 4 and hy < desk_back then
              local dy = hy - (lamp_y + 2)
              local rad = (wide_fg and 10 or 7) - math.floor(math.abs(dy) * 0.7)
              if rad >= 4 then
                for hx = math.max(halo_min_x, lamp_x - rad), math.min(W - 1, lamp_x + rad) do
                  local dist = math.abs(hx - lamp_x) + math.abs(dy) * 1.4
                  if dist > 4.5 and ((hx * 3 + hy * 5 + hphase) % 7 == 0) then
                    local hl = dist < 8.5 and 'BaDashArt1' or 'BaDashFrameGrain'
                    canvas:put(hx, hy, dist < 7.5 and '.' or "'", hl)
                  end
                end
              end
            end
          end

          if wide_fg then
            canvas:put(lamp_x - 4, lamp_y,     '.-------.', 'BaDashArt1', true)
            canvas:put(lamp_x - 5, lamp_y + 1, '/:::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 2, '|:::::::::|', 'BaDashArt3', true)
            canvas:put(lamp_x - 6, lamp_y + 3, '/:::::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 6, lamp_y + 4, '\'===========\'', 'BaDashArt1', true)
          else
            canvas:put(lamp_x - 3, lamp_y,     '.-----.', 'BaDashArt1', true)
            canvas:put(lamp_x - 4, lamp_y + 1, '/:::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 2, '/:::::::::\\', 'BaDashArt3', true)
            canvas:put(lamp_x - 5, lamp_y + 3, '\'=========\'', 'BaDashArt1', true)
          end

          local pool_l = math.max(right_start, lamp_x - 15)
          local pool_r = math.min(W, lamp_x + 6)
          if pool_r > pool_l then
            canvas:put(pool_l, desk_back, string.rep('=', pool_r - pool_l + 1), 'BaDashArt1', true)
            local hot_l = math.max(pool_l, lamp_x - 6)
            local hot_r = math.min(pool_r, lamp_x + 4)
            canvas:put(hot_l, desk_back, string.rep('=', hot_r - hot_l + 1), 'BaDashArt3', true)
            for ty = desk_back + 1, math.min(H, lamp_base_y + 1) do
              local span_l = math.max(right_start + 1, lamp_x - 9)
              local span_r = math.min(W - 1, lamp_x + 6)
              canvas:put(span_l, ty, string.rep(' ', span_r - span_l + 1), 'BaDashNormal', true)
              for gx = span_l, span_r do
                if (gx + ty) % 3 == 0 then
                  local near = math.abs(gx - lamp_x) <= 5
                  canvas:put(gx, ty, near and '.' or '~', near and 'BaDashArt1' or 'BaDashFrameGrain', true)
                end
              end
            end
          end

          for y = shade_bot + 1, lamp_base_y - 1 do
            canvas:put(lamp_x, y, '|', 'BaDashFrame', true)
          end
          if shade_bot + 3 < lamp_base_y then
            canvas:put(lamp_x + 2, shade_bot + 1, ':', 'BaDashArt1', true)
            canvas:put(lamp_x + 2, shade_bot + 2, 'o', 'BaDashArt3', true)
          end
          canvas:put(lamp_x - 3, lamp_base_y, '.====.', 'BaDashFrame', true)
          canvas:put(lamp_x - 2, lamp_base_y, '====', 'BaDashArt1', true)
        end

        -- 4c. FESTIVE WINTER MUG (7-col body x 4 rows + handle & tiny candy cane, proportional to keyboard!)
        local mx = right_start + (wide_fg and 5 or 2)
        local mug_bot = H - 1
        local my = mug_bot - 3
        -- Subtle wispy hot-cocoa steam curls
        canvas:put(mx,     my - 2, s.steam.s1:sub(2, 7), 'BaDashFrameGrain', false)
        canvas:put(mx,     my - 1, s.steam.s2:sub(2, 7), 'BaDashFooter', false)
        -- Tiny striped candy cane hook peeking out of the right side of the cocoa mug
        canvas:put(mx + 7, my - 1, '.-.', 'BaDashArt4', true)
        canvas:put(mx + 8, my - 1, '-', 'BaDashHeader', true)

        -- Rounded holiday knit mug (7x4 body + 2-col curved handle)
        canvas:put(mx,     my,     '.-----.', 'BaDashHeader', true)
        canvas:put(mx + 7, my,     '/', 'BaDashArt4', true)
        canvas:put(mx,     my + 1, '|o~o~o|-.', 'BaDashArt4', true)
        canvas:put(mx + 1, my + 1, 'o~o~o', 'BaDashHeader', true)
        canvas:put(mx + 2, my + 1, '~', 'BaDashArt1', true)
        canvas:put(mx + 4, my + 1, '~', 'BaDashArt1', true)
        canvas:put(mx + 6, my + 1, '|-.', 'BaDashArt1', true)
        canvas:put(mx,     my + 2, '| <*> | |', 'BaDashArt4', true)
        canvas:put(mx + 2, my + 2, '<*>', 'BaDashHeader', true)
        canvas:put(mx + 3, my + 2, '*', 'BaDashArt3', true)
        canvas:put(mx + 6, my + 2, '| |', 'BaDashArt3', true)
        canvas:put(mx,     mug_bot, '\'=====\'-\'', 'BaDashArt4', true)
        canvas:put(mx + 1, mug_bot, '=====', 'BaDashArt2', true) -- festive pine-green knit stripe
        canvas:put(mx + 6, mug_bot, '\'-\'', 'BaDashArt1', true)

        -- Subtle wrapped notebook/card resting flat in the bottom-right foreground corner of the desk
        if wide_fg and W - (mx + 16) >= 14 and H >= 34 then
          local nx = W - 12
          canvas:put(nx,     H - 1, '.---------.', 'BaDashFrame', true)
          canvas:put(nx - 1, H,     '/====*====/', 'BaDashArt1', true)
          canvas:put(nx + 4, H,     '*', 'BaDashArt4', true)
        end
      end

      -- 5. CENTRAL FOREGROUND MONITOR + STAND + ZSA VOYAGER SPLIT KEYBOARD
      if mask then
        draw_monitor_frame(canvas, mask, W, H, desk_back, s.flood.led, hphase)
      end

      -- 6. ROAMING CHRISTMAS CAT (perched on radiator right -> sleeps beside stocking -> leaps to desk!)
      if rad_geom then
        local cs = s.cat or XMAS_CAT_TIMELINE.states[1]
        local mid_x = mask and math.floor((mask.left + mask.right) / 2) or math.floor(W / 2)
        local chin_y = mask and (mask.bottom + 2) or (desk_back - 1)
        local stand_y = math.min(H - 2, math.max(chin_y + 1, desk_back + 1))
        local kb_top = (H - 2 >= stand_y + 1) and (H - 2) or (H - 1)
        local can_desk_cat = mask ~= nil and (kb_top - chin_y >= 4)
        local desk_cat_y = kb_top - 1
        local desk_edge_x = math.max(rad_geom.right_x + 8, desk_left + 1)
        local desk_spot_x = mid_x - 6

        local loc = cs.loc or 'rad_r'
        if not can_desk_cat and (loc == 'desk' or loc == 'desk_edge' or loc == 'desk_walk_in'
          or loc == 'desk_walk_out' or loc == 'jump_to_desk' or loc == 'jump_to_rad') then
          draw_christmas_cat(canvas, rad_geom.perch_x, rad_geom.top, H, {
            pose = 'perch',
            eyes = cs.eyes or 'o.o',
            tail = cs.tail or '~--',
          })
        elseif loc == 'rad_r' then
          local rx = (cs.pose == 'perch') and rad_geom.perch_x or rad_geom.right_x
          draw_christmas_cat(canvas, rx, rad_geom.top, H, cs)
        elseif loc == 'rad_l' then
          draw_christmas_cat(canvas, rad_geom.left_x, rad_geom.top, H, cs)
        elseif loc == 'rad_walk' then
          local rx = math.floor(rad_geom.left_x + (rad_geom.right_x - rad_geom.left_x) * (cs.t or 0) + 0.5)
          draw_christmas_cat(canvas, rx, rad_geom.top, H, cs)
        elseif loc == 'jump_to_desk' then
          local t = cs.t or 0.5
          local jx = math.floor(rad_geom.right_x + (desk_edge_x - rad_geom.right_x) * t + 0.5)
          local jy = math.floor(rad_geom.top + (desk_cat_y - rad_geom.top) * t + (cs.arc or -2) + 0.5)
          draw_christmas_cat(canvas, jx, jy, H, cs)
        elseif loc == 'desk_walk_in' or loc == 'desk_walk_out' then
          local dx = math.floor(desk_edge_x + (desk_spot_x - desk_edge_x) * (cs.t or 0) + 0.5)
          draw_christmas_cat(canvas, dx, desk_cat_y, H, cs)
        elseif loc == 'desk_edge' then
          draw_christmas_cat(canvas, desk_edge_x, desk_cat_y, H, cs)
        elseif loc == 'desk' then
          draw_christmas_cat(canvas, desk_spot_x, desk_cat_y, H, cs)
        elseif loc == 'jump_to_rad' then
          local t = cs.t or 0.5
          local jx = math.floor(desk_edge_x + (rad_geom.right_x - desk_edge_x) * t + 0.5)
          local jy = math.floor(desk_cat_y + (rad_geom.top - desk_cat_y) * t + (cs.arc or -2) + 0.5)
          draw_christmas_cat(canvas, jx, jy, H, cs)
        end
      end
    end,
  },
}
