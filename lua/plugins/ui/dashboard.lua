---@module 'snacks'
return {
  {
    'folke/snacks.nvim',
    lazy = false,
    priority = 1000,
    keys = {
      {
        '<leader>ld',
        function()
          if vim.bo.filetype == 'snacks_dashboard' then
            return
          end
          Snacks.dashboard()
        end,
        desc = 'Dashboard: open',
      },
    },
    ---@type snacks.Config
    opts = function(_, opts)
      local dash_theme = require 'ba.dashboard'
      dash_theme.setup {
        mode = 'default',    -- 'default' | 'random' | 'sequence' (draws from `active_set`)
        active_set = 'full', -- 'full' | 'minimal' | 'all' | custom set name | { 'set1', 'set2' }
        default_theme = 'full/gto_highway',
        sets = {
          -- Fullscreen canvas themes (default set)
          full = {
            'full/nord_snow',
            'full/tokyo_station',
            'full/koyasan',
            'full/ghibli',
            'full/spirited_away',
            'full/gto',
            'full/gto_highway',
            'full/doomer_winter',
            'full/cowboy_bebop',
            'full/kyoto_sakura',
            'full/nachi_falls',
            'full/naruto_ramen',
            'full/late_night_desk',
            'full/christmas_desk',
          },
          -- Minimalistic 2-pane themes
          minimal = {
            'minimal/osaka',
            'minimal/osaka_lantern',
            'minimal/osaka_mountains',
            'minimal/tokyo_rain',
            'minimal/tokyo_station',
          },
        },
        animate = true,
        weather = true,
        frame = true,
        pane2_min_cols = 108,
      }

      opts = opts or {}
      opts.styles = vim.tbl_deep_extend('force', opts.styles or {}, {
        -- When opening the dashboard during startup, only the bo and wo options are used.
        -- The other options are used with :lua Snacks.dashboard()
        dashboard = {
          -- zindex = 10,
          -- height = 0,
          -- width = 0,
          bo = {
            bufhidden = 'wipe',
            buftype = 'nofile',
            buflisted = false,
            filetype = 'snacks_dashboard',
            swapfile = false,
            undofile = false,
          },
          wo = {
            colorcolumn = '',
            cursorcolumn = false,
            cursorline = false,
            fillchars = 'eob: ',
            foldmethod = 'manual',
            list = false,
            number = false,
            relativenumber = false,
            sidescrolloff = 0,
            signcolumn = 'no',
            spell = false,
            statuscolumn = '',
            statusline = '',
            winbar = '',
            winhighlight = dash_theme.winhighlight(),
            wrap = false,
          },
        },
      })

      -- Fallback if an in-place dashboard action is triggered via <CR> in a floating dashboard
      -- (Snacks closes floating dashboards before running item actions).
      local function keep_open(fn)
        return function(dash)
          fn()
          if dash and not (dash.win and vim.api.nvim_win_is_valid(dash.win)) then
            vim.schedule(function()
              Snacks.dashboard()
            end)
          end
        end
      end

      opts.dashboard = {
        enabled = true,
        width = 58,
        row = nil,                                                                   -- dashboard position. nil for center
        col = nil,                                                                   -- dashboard position. nil for center
        pane_gap = 4,                                                                -- empty columns between vertical panes
        autokeys = '1234567890abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ', -- autokey sequence
        formats = {
          icon = function(item)
            if item.icon_name then
              return { dash_theme.icon(item.icon_name), width = 2, hl = 'icon' }
            end
            if not vim.g.have_nerd_font and item.key == 'p' then
              return { dash_theme.icon 'projects', width = 2, hl = 'icon' }
            end
            if item.file and (item.icon == 'file' or item.icon == 'directory') then
              if not vim.g.have_nerd_font then
                local key = item.icon == 'directory' and 'projects' or 'recent'
                return { dash_theme.icon(key), width = 2, hl = 'icon' }
              end
              return Snacks.dashboard.icon(item.file, item.icon)
            end
            return { item.icon, width = 2, hl = 'icon' }
          end,
        },
        preset = {
          -- stylua: ignore
          keys = {
            { icon = dash_theme.icon 'find',     icon_name = 'find',     key = 'f', desc = 'Find File',       action = ":lua Snacks.dashboard.pick('files')" },
            { icon = dash_theme.icon 'new_file', icon_name = 'new_file', key = 'n', desc = 'New File',        action = ':ene | startinsert' },
            { icon = dash_theme.icon 'grep',     icon_name = 'grep',     key = 'g', desc = 'Find Text',       action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = dash_theme.icon 'recent',   icon_name = 'recent',   key = 'r', desc = 'Recent Files',    action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = dash_theme.icon 'config',   icon_name = 'config',   key = 'c', desc = 'Config',          action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = dash_theme.icon 'restore',  icon_name = 'restore',  key = 's', desc = 'Restore Session', section = 'session' },
            { icon = dash_theme.icon 'lazy',     icon_name = 'lazy',     key = 'l', desc = 'Lazy',            action = ':Lazy',                                                                enabled = package.loaded.lazy ~= nil },
            {
              icon = dash_theme.icon 'theme',
              icon_name = 'theme',
              key = 't',
              desc = 'Switch Theme',
              action = keep_open(function()
                dash_theme.next()
              end),
              enabled = function()
                return #
                    dash_theme.active_themes() > 1
              end
            },
            {
              icon = dash_theme.icon 'theme',
              icon_name = 'theme',
              key = 'T',
              desc = 'Previous Theme',
              action = keep_open(function()
                dash_theme.prev()
              end),
              hidden = true,
              enabled = function()
                return #
                    dash_theme.active_themes() > 1
              end
            },
            {
              icon = dash_theme.icon 'theme',
              icon_name = 'theme',
              key = 'S',
              desc = 'Switch Set',
              action = keep_open(function()
                dash_theme.next_set()
              end),
              hidden = true,
              enabled = function()
                return #
                    dash_theme.set_names() > 1
              end
            },
            {
              icon = dash_theme.icon 'theme',
              icon_name = 'theme',
              key = 'R',
              desc = 'Random Theme',
              action = keep_open(function()
                dash_theme.random()
              end),
              hidden = true,
              enabled = function()
                return #
                    dash_theme.active_themes() > 1
              end
            },
            {
              icon = dash_theme.icon 'weather',
              icon_name = 'weather',
              key = 'w',
              desc = 'Toggle Wind',
              action = keep_open(function()
                dash_theme.toggle_weather()
              end)
            },
            { icon = dash_theme.icon 'quit', icon_name = 'quit', key = 'q', desc = 'Quit', action = ':qa' },
          },
        },
        sections = {
          dash_theme.header_section(),
          function()
            return { section = 'keys', gap = dash_theme.is_full_canvas() and 0 or 1, padding = 1 }
          end,
          function()
            if not dash_theme.is_full_canvas() then
              return {}
            end
            return {
              pane = 1,
              icon = dash_theme.icon 'projects',
              icon_name = 'projects',
              title = 'Projects',
              section = 'projects',
              indent = 2,
              padding = 1,
            }
          end,
          function()
            return { section = 'startup', icon = dash_theme.startup_icon() }
          end,
          dash_theme.footer_section(),
          -- Pane 2: animated pure-ASCII scene + recent projects (used by 2-pane themes)
          dash_theme.art_section(),
          function()
            if dash_theme.is_full_canvas() then
              return {}
            end
            return {
              pane = 2,
              icon = dash_theme.icon 'projects',
              icon_name = 'projects',
              title = 'Projects',
              section = 'projects',
              indent = 2,
              padding = 1,
            }
          end,
        },
      }

      return opts
    end,
  },
}
