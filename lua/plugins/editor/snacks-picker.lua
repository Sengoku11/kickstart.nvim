local grep_exclude = {
  'wiki.md',
  -- 'path/to/dir/**', -- Example directory exclude
}

local grep_preset_exclude = {
  '**test*',
  '**Test*',
}

local function grep_parse_exclude_globs(value)
  if not value or value:find '^%s*$' then
    return {}
  end

  local _, tokens = Snacks.picker.util.parse('x -- ' .. value)
  local globs = {}
  local expect_glob = false

  for _, token in ipairs(tokens) do
    local glob
    if expect_glob then
      glob = token
      expect_glob = false
    elseif token == '-g' or token == '--glob' then
      expect_glob = true
    else
      glob = token:match '^%-g=(.+)$' or token:match '^%-%-glob=(.+)$'
      if not glob and token:sub(1, 1) ~= '-' then
        glob = token
      end
    end

    if glob then
      glob = vim.trim(glob):gsub('^!', '')
      if glob ~= '' then
        globs[#globs + 1] = glob
      end
    end
  end

  return globs
end

local function grep_format_exclude_globs(globs)
  return table.concat(
    vim.tbl_map(function(glob)
      return '!' .. glob
    end, globs or {}),
    ' '
  )
end

local function grep_sync_exclude(picker)
  picker.opts._base_exclude = picker.opts._base_exclude or vim.deepcopy(picker.opts.exclude or {})

  local exclude = vim.deepcopy(picker.opts._base_exclude)
  if picker.opts.exclude_preset then
    vim.list_extend(exclude, grep_preset_exclude)
  end
  vim.list_extend(exclude, picker.opts.exclude_globs or {})
  picker.opts.exclude = exclude
end

local function grep_confirm(picker, item, action)
  BA.util.grep_nav.capture(picker)
  return Snacks.picker.actions.jump(picker, item, action)
end

local function grep_source_opts(opts)
  return vim.tbl_deep_extend('force', {
    exclude = grep_exclude,
    confirm = grep_confirm,
    actions = {
      edit_exclude_globs = function(picker)
        Snacks.input({
          prompt = 'Negative globs (-g)',
          default = grep_format_exclude_globs(picker.opts.exclude_globs),
        }, function(value)
          if value == nil then
            return
          end
          picker.opts.exclude_globs = grep_parse_exclude_globs(value)
          grep_sync_exclude(picker)
          picker.list:set_target()
          picker:find()
        end)
      end,
    },
    filter = {
      transform = function(picker)
        grep_sync_exclude(picker)
      end,
    },
    win = {
      input = {
        keys = {
          ['<c-e>'] = { 'edit_exclude_globs', mode = { 'i', 'n' }, desc = 'Edit negative globs' },
        },
      },
      list = {
        keys = {
          ['<c-e>'] = { 'edit_exclude_globs', mode = { 'n', 'x' }, desc = 'Edit negative globs' },
        },
      },
    },
  }, opts or {})
end

local function fire_persistence_event(event)
  pcall(vim.api.nvim_exec_autocmds, 'User', {
    pattern = 'Persistence' .. event,
  })
end

local function persist_undo_state_for_clean_switch()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) then
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= '' and vim.bo[buf].buftype == '' and vim.bo[buf].undofile and not vim.bo[buf].modified then
        local undofile = vim.fn.undofile(name)
        if type(undofile) == 'string' and undofile ~= '' then
          pcall(vim.api.nvim_buf_call, buf, function()
            vim.cmd('silent! wundo! ' .. vim.fn.fnameescape(undofile))
          end)
        end
      end
    end
  end
end

local function load_project_session_clean(picker, item)
  picker:close()
  if not item then
    return
  end

  local target_dir = item.file
  if type(target_dir) ~= 'string' or target_dir == '' then
    vim.notify('[projects] No project path selected.', vim.log.levels.ERROR)
    return
  end

  local session_loaded = false
  vim.api.nvim_create_autocmd('SessionLoadPost', {
    once = true,
    callback = function()
      session_loaded = true
    end,
  })

  local ok_persistence, persistence = pcall(require, 'persistence')
  local ok_colorscheme, colorscheme = pcall(require, 'ba.util.colorscheme')

  if ok_persistence and persistence.active and persistence.active() then
    fire_persistence_event 'SavePre'
    if pcall(persistence.save) then
      fire_persistence_event 'SavePost'
    end
  elseif ok_colorscheme then
    pcall(colorscheme.save_for_session)
  end

  -- Keep clean switch semantics while preserving undo trees for unchanged files.
  persist_undo_state_for_clean_switch()

  local ok_chdir, chdir_err = pcall(vim.api.nvim_set_current_dir, target_dir)
  if not ok_chdir then
    vim.notify('[projects] Failed to switch to "' .. target_dir .. '".\n' .. tostring(chdir_err), vim.log.levels.ERROR)
    return
  end

  local ok_clean, clean_err = pcall(Snacks.bufdelete.all)
  if not ok_clean then
    vim.notify('[projects] Failed to close buffers cleanly.\n' .. tostring(clean_err), vim.log.levels.WARN)
  end

  local session = Snacks.dashboard.sections.session()
  if session and session.action then
    local ok_session, session_err = pcall(function()
      vim.cmd(session.action:sub(2))
    end)
    if not ok_session then
      vim.notify('[projects] Failed to load session.\n' .. tostring(session_err), vim.log.levels.WARN)
    end
  end

  vim.defer_fn(function()
    if not session_loaded then
      if ok_colorscheme then
        pcall(colorscheme.apply, colorscheme.default_name(), { notify = true })
      end
      Snacks.picker.files()
    end
  end, 100)
end

return {
  {
    'folke/snacks.nvim',

    init = function()
      -- Custom operator for <leader>s{motion} to grep the text covered by that motion
      vim.SnacksGrepOperator = function(optype)
        if optype == 'block' then
          return
        end

        local regtype = (optype == 'line') and 'V' or 'v'
        local lines = vim.fn.getregion(vim.fn.getpos "'[", vim.fn.getpos "']", { type = regtype })

        local text = vim.trim(table.concat(lines, ' '))
        if text == '' then
          return
        end

        Snacks.picker.grep {
          search = text,
          regex = false,
        }
      end
    end,

    opts = {
      gh = {},
      words = { enabled = true },
      picker = {
        sources = {
          grep = grep_source_opts(),
          grep_word = grep_source_opts(),
          grep_buffers = {
            confirm = grep_confirm,
          },
          lsp_references = {
            confirm = grep_confirm,
          },
          projects = {
            confirm = load_project_session_clean,
            dev = { '~/projects', '~/dev', '~/code' },
            patterns = { '.git', '_darcs', '.hg', '.bzr', '.svn', 'package.json', 'Makefile', '.project' },
            max_depth = 5,
            filter = (function()
              local project_excludes = vim.tbl_map(vim.fs.normalize, {
                '~/projects/archive',
              })
              return {
                filter = function(item)
                  local path = vim.fs.normalize(item.file or '')
                  for _, blocked in ipairs(project_excludes) do
                    if path == blocked or path:find('^' .. vim.pesc(blocked .. '/')) then
                      return false
                    end
                  end
                  return true
                end,
              }
            end)(),
          },
        },
        win = {
          input = {
            -- stylua: ignore
            keys = { ['<a-c>'] = { 'toggle_cwd', mode = { 'n', 'i' } } },
          },
        },
        prompt = ' > ',
        icons = {
          files = {
            enabled = vim.g.have_nerd_font,
            -- dir = BA.config.icons.kinds.Folder,
            -- dir_open = BA.config.icons.kinds.FolderOpen,
            -- file = '* ',
          },
          keymaps = {
            nowait = '󰓅 ',
          },
          tree = {
            vertical = '│ ',
            middle = '├╴',
            last = '└╴',
          },
          undo = {
            saved = ' ',
          },
          ui = {
            live = '󰐰 ',
            hidden = 'h',
            ignored = 'i',
            follow = 'f',
            selected = '● ',
            unselected = '○ ',
          },
          diagnostics = BA.config.icons.explorer_diagnostics,
        },
        ---@class snacks.picker.previewers.Config
        previewers = {
          diff = {
            -- fancy: Snacks fancy diff (borders, multi-column line numbers, syntax highlighting)
            -- syntax: Neovim's built-in diff syntax highlighting
            -- terminal: external command (git's pager for git commands, `cmd` for other diffs)
            style = 'fancy', ---@type "fancy"|"syntax"|"terminal"
          },
          git = {
            args = {}, -- additional arguments passed to the git command. Useful to set pager options usin `-c ...`
          },
        },
      },
    },

    -- stylua: ignore
    keys = {
      -- Top Pickers & Explorer
      { "<leader><space>", function() Snacks.picker.smart() end,                                     desc = "Smart Find Files" },
      { "<leader>,",       function() Snacks.picker.buffers() end,                                   desc = "Buffers" },
      { "<leader>/",       function() Snacks.picker.grep() end,                                      desc = "Grep" },
      { "<C-n>",           function() BA.util.grep_nav.next() end,                                   desc = "Next Grep/Ref Result" },
      { "<C-p>",           function() BA.util.grep_nav.prev() end,                                   desc = "Prev Grep/Ref Result" },
      { "<leader>:",       function() Snacks.picker.command_history() end,                           desc = "Command History" },
      { "<leader>n",       function() Snacks.picker.notifications() end,                             desc = "Notification History" },
      -- { "\\", function() Snacks.explorer() end, desc = "Explorer" },

      -- find
      { "<leader>fb",      function() Snacks.picker.buffers() end,                                   desc = "Buffers" },
      { "<leader>fc",      function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end,   desc = "Find Config File" },
      { "<leader>ff",      function() Snacks.picker.files() end,                                     desc = "Find Files" },
      { "<leader>fg",      function() Snacks.picker.git_files() end,                                 desc = "Find Git Files" },
      { "<leader>fp",      function() Snacks.picker.projects() end,                                  desc = "Projects" },
      { "<leader>fr",      function() Snacks.picker.recent() end,                                    desc = "Recent" },

      -- git
      { "<leader>gb",      function() Snacks.picker.git_branches() end,                              desc = "Git Branches" },
      { "<leader>gl",      function() Snacks.picker.git_log() end,                                   desc = "Git Log" },
      { "<leader>gL",      function() Snacks.picker.git_log_line() end,                              desc = "Git Log Line" },
      { "<leader>gs",      function() Snacks.picker.git_status() end,                                desc = "Git Status" },
      { "<leader>gS",      function() Snacks.picker.git_stash() end,                                 desc = "Git Stash" },
      { "<leader>gD",      function() Snacks.picker.git_diff() end,                                  desc = "Git Diff (Hunks)" },
      { "<leader>go",      function() Snacks.picker.git_diff({ base = "origin", group = true }) end, desc = "Git Diff (origin)" },
      { "<leader>gf",      function() Snacks.picker.git_log_file() end,                              desc = "Git Log File" },

      -- github (snacks.gh)
      { "<leader>ghi",     function() Snacks.picker.gh_issue() end,                                  desc = "GitHub Issues (open)" },
      { "<leader>ghI",     function() Snacks.picker.gh_issue({ state = "all" }) end,                 desc = "GitHub Issues (all)" },
      { "<leader>ghp",     function() Snacks.picker.gh_pr() end,                                     desc = "GitHub Pull Requests (open)" },
      { "<leader>ghP",     function() Snacks.picker.gh_pr({ state = "all" }) end,                    desc = "GitHub Pull Requests (all)" },

      -- Grep
      { "<leader>sb",      function() Snacks.picker.lines() end,                                     desc = "Buffer Lines" },
      { "<leader>sB",      function() Snacks.picker.grep_buffers() end,                              desc = "Grep Open Buffers" },
      { "<leader>sw",      function() Snacks.picker.grep_word() end,                                 desc = "Visual selection or word",                   mode = { "n", "x" } },
      { "<leader>se",      function() Snacks.picker.grep_word({ exclude_preset = true }) end,        desc = "Visual selection or word (preset excludes)", mode = { "n", "x" } },
      -- operator-pending grep by motion, e.g. <leader>siw, <leader>sab, <leader>sip
      {
        "<leader>s",
        function()
          vim.go.operatorfunc = "v:lua.vim.SnacksGrepOperator"
          return "g@"
        end,
        expr = true,
        desc = "Grep by motion"
      },

      -- search
      { '<leader>s"', function() Snacks.picker.registers() end,              desc = "Registers" },
      { '<leader>s/', function() Snacks.picker.search_history() end,         desc = "Search History" },
      { "<leader>sA", function() Snacks.picker.autocmds() end,               desc = "Autocmds" },
      { "<leader>sc", function() Snacks.picker.command_history() end,        desc = "Command History" },
      { "<leader>sC", function() Snacks.picker.commands() end,               desc = "Commands" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end,            desc = "Diagnostics" },
      { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end,     desc = "Buffer Diagnostics" },
      { "<leader>sh", function() Snacks.picker.help() end,                   desc = "Help Pages" },
      { "<leader>sH", function() Snacks.picker.highlights() end,             desc = "Highlights" },
      { "<leader>sI", function() Snacks.picker.icons() end,                  desc = "Icons" },
      { "<leader>sj", function() Snacks.picker.jumps() end,                  desc = "Jumps" },
      { "<leader>sk", function() Snacks.picker.keymaps() end,                desc = "Keymaps" },
      { "<leader>sl", function() Snacks.picker.loclist() end,                desc = "Location List" },
      { "<leader>sm", function() Snacks.picker.marks() end,                  desc = "Marks" },
      { "<leader>sM", function() Snacks.picker.man() end,                    desc = "Man Pages" },
      { "<leader>sp", function() Snacks.picker.pickers() end,                desc = "Pickers" },
      { "<leader>sP", function() Snacks.picker.lazy() end,                   desc = "Search for Plugin Spec" },
      { "<leader>sq", function() Snacks.picker.qflist() end,                 desc = "Quickfix List" },
      { "<leader>s.", function() Snacks.picker.resume() end,                 desc = "Repeat" },
      { "<leader>su", function() Snacks.picker.undo() end,                   desc = "Undo History" },
      { "<leader>uc", function() Snacks.picker.colorschemes() end,           desc = "Colorschemes" },

      -- LSP
      { "gd",         function() Snacks.picker.lsp_definitions() end,        desc = "Goto Definition" },
      { "gD",         function() Snacks.picker.lsp_declarations() end,       desc = "Goto Declaration" },
      { "gr",         function() Snacks.picker.lsp_references() end,         nowait = true,                  desc = "References" },
      { "gI",         function() Snacks.picker.lsp_implementations() end,    desc = "Goto Implementation" },
      { "gy",         function() Snacks.picker.lsp_type_definitions() end,   desc = "Goto T[y]pe Definition" },
      -- { "gai", function() Snacks.picker.lsp_incoming_calls() end, desc = "C[a]lls Incoming" },
      -- { "gao", function() Snacks.picker.lsp_outgoing_calls() end, desc = "C[a]lls Outgoing" },
      { "<leader>ss", function() Snacks.picker.lsp_symbols() end,            desc = "LSP Symbols" },
      { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end,  desc = "LSP Workspace Symbols" },
      { "<a-n>",      function() Snacks.words.jump(vim.v.count1, true) end,  desc = "Next Reference" },
      { "<a-p>",      function() Snacks.words.jump(-vim.v.count1, true) end, desc = "Prev Reference" },
    },
  },

  {
    'folke/todo-comments.nvim',
    optional = true,
    -- stylua: ignore
    keys = {
      { "<leader>st", function() Snacks.picker('todo_comments') end,                                            desc = "Todo" },
      { "<leader>sT", function() Snacks.picker('todo_comments', { keywords = { "TODO", "FIX", "FIXME" } }) end, desc = "Todo/Fix/Fixme" },
    },
  },

  {
    'folke/snacks.nvim',
    opts = function(_, opts)
      if opts.dashboard and opts.dashboard.preset and opts.dashboard.preset.keys then
        table.insert(opts.dashboard.preset.keys, 3, {
          icon = BA.config.icons.dashboard.projects,
          key = 'p',
          desc = 'Projects',
          action = ':lua Snacks.picker.projects()',
        })
      end
    end,
  },

  {
    'folke/flash.nvim',
    optional = true,
    specs = {
      {
        'folke/snacks.nvim',
        opts = {
          picker = {
            win = {
              input = {
                keys = {
                  ['<a-s>'] = { 'flash', mode = { 'n', 'i' } },
                  ['s'] = { 'flash' },
                },
              },
            },
            actions = {
              flash = function(picker)
                require('flash').jump {
                  pattern = '^',
                  label = { after = { 0, 0 } },
                  search = {
                    mode = 'search',
                    exclude = {
                      function(win)
                        return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= 'snacks_picker_list'
                      end,
                    },
                  },
                  action = function(match)
                    local idx = picker.list:row2idx(match.pos[1])
                    picker.list:_move(idx, true, true)
                  end,
                }
              end,
            },
          },
        },
      },
    },
  },
}
