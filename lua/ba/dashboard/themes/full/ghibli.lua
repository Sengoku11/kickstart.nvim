-- Full-Canvas Theme: Ghibli // Windmill Hill (Billowing Clouds, Windmill, Forest Spirit & Meadow)
-- Uses the entire dashboard window as a live pure-ASCII canvas around the centered menu.
-- 100% pure 7-bit ASCII (safe for old terminals & SSH, zero Nerd Fonts required).

--- Build a horizontal storybook trellis frame beam of exact display `width`
---@param width integer
---@param left_cap string
---@param right_cap string
---@param label? string
---@return BA.dashboard.Segment[]
local function storybook_beam(width, left_cap, right_cap, label)
  local inner = width - #left_cap - #right_cap
  if inner < 2 then
    return { { left_cap .. right_cap, hl = 'BaDashFrame' } }
  end

  local pattern = '---~---*'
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
      local hl = ch == '*' and 'BaDashArt3' or (ch == '~' and 'BaDashArt2' or 'BaDashFrame')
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

--- Draw a billowing Ghibli cumulus cloud at (x, y)
---@param canvas BA.dashboard.Canvas
---@param x integer
---@param y integer
---@param big? boolean
local function draw_cloud(canvas, x, y, big)
  if big then
    canvas:put(x + 3, y,     '.--~~~--.', 'BaDashDesc')
    canvas:put(x + 1, y + 1, '.-(         )-.', 'BaDashDesc')
    canvas:put(x,     y + 2, '(   ~     ~     )', 'BaDashDesc')
    canvas:put(x + 1, y + 3, "'--~~~---~~~--'", 'BaDashArtDim')
  else
    canvas:put(x + 2, y,     '.-~~~-.', 'BaDashDesc')
    canvas:put(x,     y + 1, '(   ~   )', 'BaDashDesc')
    canvas:put(x + 1, y + 2, "'-----'", 'BaDashArtDim')
  end
end

--- Draw the rotating hillside wooden windmill anchored at base center (cx, base_y)
---@param canvas BA.dashboard.Canvas
---@param cx integer
---@param base_y integer
---@param phase integer 1 = '+', 2 = 'x'
local function draw_windmill(canvas, cx, base_y, phase)
  -- Tower body
  local hub_y = base_y - 7
  canvas:put(cx - 1, hub_y - 1, '/^\\', 'BaDashArt4', true)
  canvas:put(cx - 2, hub_y,     '/===\\', 'BaDashArt4', true)
  canvas:put(cx - 2, hub_y + 1, '|   |', 'BaDashDesc', true)
  canvas:put(cx - 2, hub_y + 2, '| o |', 'BaDashDesc', true)
  canvas:put(cx,     hub_y + 2, 'o', 'BaDashArt3', true)
  canvas:put(cx - 3, hub_y + 3, '/     \\', 'BaDashDesc', true)
  canvas:put(cx - 3, hub_y + 4, '|  _  |', 'BaDashDesc', true)
  canvas:put(cx - 3, hub_y + 5, '| | | |', 'BaDashFrame', true)
  canvas:put(cx - 4, hub_y + 6, '/=======\\', 'BaDashFrame', true)
  canvas:put(cx - 4, base_y,    '.,.,.,.,.', 'BaDashArt2', true)

  -- Rotating wooden windmill sails centered on (cx, hub_y)
  if phase == 1 then
    -- Upright '+' cross sails
    canvas:put(cx,     hub_y - 4, '|', 'BaDashArt3', true)
    canvas:put(cx,     hub_y - 3, '|', 'BaDashArt3', true)
    canvas:put(cx,     hub_y - 2, '|', 'BaDashArt3', true)
    canvas:put(cx - 5, hub_y,     '----', 'BaDashArt3', true)
    canvas:put(cx,     hub_y,     '*', 'BaDashArt4', true)
    canvas:put(cx + 2, hub_y,     '----', 'BaDashArt3', true)
    canvas:put(cx,     hub_y + 1, '|', 'BaDashArt3', true)
    canvas:put(cx,     hub_y + 2, '|', 'BaDashArt3', true)
    canvas:put(cx,     hub_y + 3, '|', 'BaDashArt3', true)
  else
    -- Diagonal 'x' cross sails
    canvas:put(cx - 3, hub_y - 3, '\\', 'BaDashArt3', true)
    canvas:put(cx + 3, hub_y - 3, '/', 'BaDashArt3', true)
    canvas:put(cx - 2, hub_y - 2, '\\', 'BaDashArt3', true)
    canvas:put(cx + 2, hub_y - 2, '/', 'BaDashArt3', true)
    canvas:put(cx - 1, hub_y - 1, '\\', 'BaDashArt3', true)
    canvas:put(cx + 1, hub_y - 1, '/', 'BaDashArt3', true)
    canvas:put(cx,     hub_y,     '*', 'BaDashArt4', true)
    canvas:put(cx - 1, hub_y + 1, '/', 'BaDashArt3', true)
    canvas:put(cx + 1, hub_y + 1, '\\', 'BaDashArt3', true)
    canvas:put(cx - 2, hub_y + 2, '/', 'BaDashArt3', true)
    canvas:put(cx + 2, hub_y + 2, '\\', 'BaDashArt3', true)
    canvas:put(cx - 3, hub_y + 3, '/', 'BaDashArt3', true)
    canvas:put(cx + 3, hub_y + 3, '\\', 'BaDashArt3', true)
  end
end

---@type BA.dashboard.Theme
return {
  id = 'ghibli',
  label = 'GHIBLI // MEADOW',

  -- Warm storybook late-afternoon sky, sunlit meadow green, terracotta roof & cloud cream
  palette = {
    Normal       = { fg = '#dce6e0', bg = '#16242e', ctermfg = 253, ctermbg = 235, cterm16_fg = 'LightGrey', cterm16_bg = 'Black' },
    Frame        = { fg = '#a87d52',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    FrameGrain   = { fg = '#527366',                 ctermfg = 66,                 cterm16_fg = 'DarkGrey' },
    FrameAccent  = { fg = '#f2c96b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Header       = { fg = '#f4f1de', bold = true,    ctermfg = 255,                cterm16_fg = 'White' },
    HeaderAccent = { fg = '#8ec06c',                 ctermfg = 113,                cterm16_fg = 'Green' },
    Icon         = { fg = '#8ec06c',                 ctermfg = 113,                cterm16_fg = 'Green' },
    Key          = { fg = '#e07a5f', bold = true,    ctermfg = 173,                cterm16_fg = 'Red' },
    Desc         = { fg = '#f4f1de',                 ctermfg = 255,                cterm16_fg = 'White' },
    Title        = { fg = '#7ec4cf', bold = true,    ctermfg = 116,                cterm16_fg = 'Cyan' },
    Dir          = { fg = '#6a8a94',                 ctermfg = 66,                 cterm16_fg = 'DarkGrey' },
    File         = { fg = '#e6ebd8',                 ctermfg = 253,                cterm16_fg = 'LightGrey' },
    Footer       = { fg = '#8da9b3',                 ctermfg = 109,                cterm16_fg = 'Grey' },
    Special      = { fg = '#f2c96b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art1         = { fg = '#a87d52',                 ctermfg = 137,                cterm16_fg = 'DarkYellow' },
    Art2         = { fg = '#8ec06c', bold = true,    ctermfg = 113,                cterm16_fg = 'Green' },
    Art3         = { fg = '#f2c96b', bold = true,    ctermfg = 221,                cterm16_fg = 'Yellow' },
    Art4         = { fg = '#e07a5f', bold = true,    ctermfg = 173,                cterm16_fg = 'Red' },
    ArtDim       = { fg = '#7ec4cf',                 ctermfg = 116,                cterm16_fg = 'Cyan' },
  },

  -- Rounded storybook pure-ASCII NEOVIM banner (all lines exact 48 cols)
  header = {
    { { ' .--.  .-. .----.  .----. .-. .-..-. .-.   .-.  ', hl = 'BaDashArt3' } },
    { { ' | |\\ \\| | | |__  /  /\\  \\| | | || | |  \\ /  |  ', hl = 'BaDashHeader' } },
    { { ' | | \\ \\ | | |__  | |  | |\\ \\/ / | | | |\\ /| |  ', hl = 'BaDashArtDim' } },
    { { ' | |  \\  | | |__  \\  \\/  / \\  /  | | | | v | |  ', hl = 'BaDashHeaderAccent' } },
    { { ' \'-\'   \'-\' \'----\'  \'----\'   \'-\'  \'-\' \'-\'   \'-\'  ', hl = 'BaDashHeaderAccent' } },
  },

  subtitle = {
    { '~*~ ', hl = 'BaDashArt3' },
    { 'windmill hill // summer meadow', hl = 'BaDashTitle' },
    { ' ~*~', hl = 'BaDashArt3' },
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

  startup_icon = '* ',

  quotes = {
    'follow the breeze over clover hills',
    'big clouds drift above quiet work',
    'waiting at the forest bus stop',
    'the wind is rising, time to build',
    'warm tea, tall grass, open sky',
  },

  -- Ambient togglable weather: warm sunlit summer breeze & dandelion seeds
  weather = {
    kind = 'wind',
    interval_ms = 320,
    max_particles = 7,
    spawn_chance = 0.30,
    glyphs = { '~~', '~-', '-~', '*', '.', ',' },
    hls = { 'BaDashDesc', 'BaDashArt3', 'BaDashArtDim', 'BaDashArt2' },
  },

  -- Outer storybook wooden trellis frame anchored near the window borders
  frame = {
    style = 'storybook',
    anchor = 'window',
    top_label = 'GHIBLI // WINDMILL HILL',
    bottom_label = 'meadow breeze',
    edge_margin_x = 2,
    edge_margin_y = 1,
    render = function(ctx)
      local pat = { '|', '~', '|', '*' }
      return {
        rail_width = 3,
        top = storybook_beam(ctx.width, '.(*)', '(*).', ctx.top_label),
        bottom = storybook_beam(ctx.width, "'(*)", "(*)'", ctx.bottom_label),
        left = function(rel)
          local ch = pat[((rel - 1) % #pat) + 1]
          local hl = ch == '*' and 'BaDashArt3' or (ch == '~' and 'BaDashArt2' or 'BaDashFrame')
          return {
            { '|', hl = 'BaDashFrame' },
            { ch, hl = hl },
            { ' ', hl = 'BaDashNormal' },
          }
        end,
        right = function(rel)
          local ch = pat[((rel + 1) % #pat) + 1]
          local hl = ch == '*' and 'BaDashArt3' or (ch == '~' and 'BaDashArt2' or 'BaDashFrame')
          return {
            { ' ', hl = 'BaDashNormal' },
            { ch, hl = hl },
            { '|', hl = 'BaDashFrame' },
          }
        end,
      }
    end,
  },

  -- FULL-PAGE CANVAS BACKDROP: Drifting Cumulus Clouds, Gliding Airship, Windmill Cottage, Giant Camphor Tree & Forest Spirit
  backdrop = {
    mask_pad_x = 4,
    mask_pad_y = 1,
    layers = {
      -- Spinning hilltop windmill sails (~1.5s per turn)
      windmill = {
        interval_ms = 1500,
        initial_delay_ms = 900,
        states = { 1, 2 },
      },
      -- Billowing Ghibli summer clouds drifting slowly across the sky (~2.9s)
      clouds = {
        interval_ms = 2900,
        initial_delay_ms = 1600,
        states = { 0, 2, 4, 6, 8, 6, 4, 2 },
      },
      -- Tiny Ghibli airship sailing peacefully across the upper sky, then vanishing into clouds
      airship = {
        interval_ms = { 1450, 1450, 1450, 1450, 1450, 1450, 5200 },
        initial_delay_ms = 2100,
        states = { 1, 2, 3, 4, 5, 6, 0 },
      },
      -- Forest spirit blinking calmly & tiny soot sprite hopping beside the bus stop
      spirit = {
        interval_ms = { 4400, 700, 3400, 750 },
        initial_delay_ms = 2600,
        states = {
          { eyes = 'o.o', soot_dy = 0, soot = '*' },
          { eyes = '-.-', soot_dy = 0, soot = '*' },
          { eyes = 'o.o', soot_dy = -1, soot = 'o' },
          { eyes = 'o.o', soot_dy = 0, soot = '*' },
        },
      },
      -- Rolling tall meadow grass & wildflowers swaying in waves (~2.1s)
      meadow = {
        interval_ms = 2100,
        initial_delay_ms = 1300,
        states = { 1, 2, 3, 2 },
      },
    },
    render = function(canvas, s, ctx)
      local W, H = ctx.width, ctx.height
      local mask = ctx.mask
      local ground_y = H - 3
      local cshift = s.clouds or 0

      -- 1. WIDE SUMMER SKY: Billowing Ghibli Cumulus Clouds & Gliding Airship (rows 1..4)
      if H >= 16 then
        draw_cloud(canvas, 4 + cshift, 1, true)
        if W >= 85 then
          draw_cloud(canvas, math.floor(W * 0.42) + math.floor(cshift / 2), 1, false)
        end
        if W >= 115 then
          draw_cloud(canvas, W - 24 - cshift, 1, true)
        end

        -- Gliding tiny Ghibli airship across upper sky (row 2)
        local astep = s.airship or 0
        if astep > 0 and W >= 60 then
          local ax = math.floor((astep / 7) * (W - 14)) + 4
          canvas:put(ax, 2, '<==o==>', 'BaDashArt4', true)
          canvas:put(ax + 2, 3, '\\_/', 'BaDashArt1', true)
        end
      end

      local left_space = mask and (mask.left - 1) or math.floor(W * 0.28)
      local right_start = mask and (mask.right + 1) or math.floor(W * 0.72)
      local right_space = W - right_start + 1
      local hill_y = ground_y - 1

      -- 2. LEFT FLANK: Distant Rolling Hills, Spinning Windmill & Terracotta Hillside Cottage
      if left_space >= 16 and H >= 20 then
        -- Soft rolling hillside silhouette behind the windmill
        for x = 1, left_space do
          local hy = hill_y - math.floor(math.sin((x / math.max(12, left_space)) * math.pi) * 4 + 1)
          if hy >= 8 and hy < hill_y then
            canvas:put(x, hy, '~', 'BaDashFrameGrain')
          end
        end

        -- Spinning wooden windmill perched on the hill crest
        local wm_x = math.max(9, math.floor(left_space * 0.34))
        draw_windmill(canvas, wm_x, hill_y - 1, s.windmill or 1)

        -- Cozy terracotta-roofed Ghibli hillside cottage beside the windmill
        if left_space >= 30 then
          local cx = wm_x + 11
          if cx + 13 <= left_space then
            local cy = hill_y - 5
            canvas:put(cx + 8, cy - 2, s.meadow % 2 == 0 and '( )' or ') (', 'BaDashDesc')
            canvas:put(cx + 9, cy - 1, '||', 'BaDashArt4', true)
            canvas:put(cx + 1, cy,     '/=========\\', 'BaDashArt4', true)
            canvas:put(cx,     cy + 1, '/===========\\', 'BaDashArt4', true)
            canvas:put(cx + 1, cy + 2, '| ', 'BaDashDesc', true)
            canvas:put(cx + 3, cy + 2, '[#]', 'BaDashArt3', true)
            canvas:put(cx + 6, cy + 2, '  _  |', 'BaDashDesc', true)
            canvas:put(cx + 1, cy + 3, '|    | |  |', 'BaDashDesc', true)
            canvas:put(cx,     cy + 4, '=============', 'BaDashArt1', true)
          end
        end

        -- Tiny wildflowers dotting the left hillside
        for fx = 4, left_space - 3, 7 do
          local fl_hl = (fx % 2 == 0) and 'BaDashArt3' or 'BaDashArt4'
          canvas:put(fx, hill_y, (fx % 3 == 0) and '*' or '+', fl_hl)
        end
      end

      -- 3. RIGHT FLANK: Giant Camphor Tree, Cozy Forest Spirit w/ Leaf Umbrella, Bus Stop & Soot Sprites
      if right_space >= 18 and H >= 20 then
        -- Giant overarching Ghibli Camphor Tree on the right side (inset cleanly from right frame)
        local tree_cx = math.min(W - 14, W - math.floor(right_space * 0.30))
        local canopy_top = math.max(8, hill_y - 18)
        local canopy = {
          '      .---~~~~~---.      ',
          '   .-~~~  ~   ~  ~~~-.   ',
          ' .~~  ~  ~~~   ~   ~  ~~.',
          '(  ~   ~    ~   ~   ~    )',
          '( ~  ~~~  ~   ~~~  ~   ~ )',
          ' \'~~  ~   ~   ~   ~   ~~\' ',
          '    \'---~~~---~~~---\'    ',
        }
        for i, line in ipairs(canopy) do
          canvas:put(tree_cx - 12, canopy_top + i - 1, line, 'BaDashArt2', true)
        end
        -- Thick gnarled camphor trunk descending to roots
        for y = canopy_top + #canopy, hill_y - 1 do
          local bark = (y % 2 == 0) and '|  ::  |' or '| |  | |'
          canvas:put(tree_cx - 4, y, bark, 'BaDashArt1', true)
        end
        canvas:put(tree_cx - 6, hill_y, '/__|  ::  |__\\', 'BaDashArt1', true)

        -- Cozy Forest Spirit (Totoro-inspired!) with leaf umbrella + rural Bus Stop beside the tree
        if right_space >= 24 then
          local sp_x = right_start + math.max(4, math.floor((right_space - 22) * 0.35))
          local sp_y = hill_y - 6

          -- Leaf umbrella held overhead
          canvas:put(sp_x + 1, sp_y - 1, '.-^-._', 'BaDashArt2', true)
          canvas:put(sp_x,     sp_y,     '/======\\', 'BaDashArt2', true)
          canvas:put(sp_x + 3, sp_y + 1, '|', 'BaDashArt1', true)
          -- Pointed ears & blinking face
          canvas:put(sp_x + 1, sp_y + 2, '/\\  /\\', 'BaDashFooter', true)
          canvas:put(sp_x,     sp_y + 3, '(' .. ' ' .. s.spirit.eyes .. ' ' .. ')', 'BaDashDesc', true)
          -- Big round belly with chevron markings
          canvas:put(sp_x,     sp_y + 4, '( ^ ^ ^)', 'BaDashDesc', true)
          canvas:put(sp_x,     sp_y + 5, '(  ~~~ )', 'BaDashDesc', true)
          canvas:put(sp_x + 1, sp_y + 6, "'----'", 'BaDashFooter', true)

          -- Rural Bus Stop sign standing beside the forest spirit
          local bs_x = sp_x + 10
          if bs_x + 3 < tree_cx - 5 then
            canvas:put(bs_x,     hill_y - 5, '(o)', 'BaDashArt4', true)
            canvas:put(bs_x + 1, hill_y - 4, '|', 'BaDashArt1', true)
            canvas:put(bs_x + 1, hill_y - 3, '|', 'BaDashArt1', true)
            canvas:put(bs_x + 1, hill_y - 2, '|', 'BaDashArt1', true)
            canvas:put(bs_x + 1, hill_y - 1, '|', 'BaDashArt1', true)
            canvas:put(bs_x,     hill_y,     '_|_', 'BaDashArt1', true)
          end

          -- Tiny bouncing soot sprite (susuwatari) at the feet!
          if sp_x - right_start >= 3 then
            canvas:put(sp_x - 3, hill_y + s.spirit.soot_dy, s.spirit.soot, 'BaDashArt3', true)
          end
        end
      end

      -- 4. FULL-WIDTH BOTTOM: Swaying Ghibli Summer Meadow Grass & Wildflowers
      local grass_pats = {
        ' \\|/  //  \\|/  *  \\|/  //  +  ',
        '  //  \\|/  //  *   //  \\|/ +  ',
        ' /||  /|  /||  *  /||  /|  +  ',
      }
      local gp = grass_pats[((s.meadow or 1) - 1) % #grass_pats + 1]
      for x = 1, W do
        local ch = gp:sub(((x - 1) % #gp) + 1, ((x - 1) % #gp) + 1)
        if ch ~= ' ' then
          local hl = ch == '*' and 'BaDashArt3' or (ch == '+' and 'BaDashArt4' or 'BaDashArt2')
          canvas:put(x, ground_y, ch, hl)
        end
      end
      if ground_y + 1 <= H then
        canvas:tile_row(ground_y + 1, '.,..,,,.,..,,,.,..,,,.,..,,,..', 'BaDashArt2', s.meadow or 0)
      end
      if ground_y + 2 <= H then
        canvas:tile_row(ground_y + 2, '  ~~    ..    ~~~    ..    ~~ ', 'BaDashFrameGrain', (s.meadow or 0) + 2)
      end
      if ground_y + 3 <= H then
        canvas:tile_row(ground_y + 3, '   .      ~       .      ~    ', 'BaDashFooter', s.meadow or 0)
      end
    end,
  },
}
