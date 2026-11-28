return {
  { -- Install parsers and queries for Neovim's built-in Tree-sitter features.
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    opts_extend = {
      'ensure_installed',
      'highlight.additional_vim_regex_highlighting',
      'indent.disable',
    },
    opts = {
      ensure_installed = {
        'bash',
        'c',
        'diff',
        'gitcommit',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        -- 'go',
        -- 'gomod',
        -- 'gosum',
      },
      -- Autoinstall languages when the tree-sitter CLI is available.
      auto_install = true,
      highlight = {
        enable = true,
        -- Some languages depend on vim's regex highlighting system (such as Ruby) for indent rules.
        --  If you are experiencing weird indenting issues, add the language to
        --  the list of additional_vim_regex_highlighting and disabled languages for indent.
        additional_vim_regex_highlighting = { 'ruby' },
      },
      indent = { enable = true, disable = { 'ruby' } },
    },
    config = function(plugin, opts)
      local treesitter = require 'nvim-treesitter'

      if plugin.dir then
        -- The rewrite keeps bundled query files under runtime/queries; expose them as a fallback.
        local runtime = vim.fs.joinpath(plugin.dir, 'runtime')
        if vim.uv.fs_stat(runtime) then
          vim.opt.runtimepath:append(runtime)
        end
      end

      if opts.install_dir then
        treesitter.setup { install_dir = opts.install_dir }
      end

      -- Old nvim-treesitter installs left parser/*.so in the plugin dir. Prefer site/core parsers for bundled languages.
      local plugin_parser_dir = plugin.dir and vim.fs.normalize(vim.fs.joinpath(plugin.dir, 'parser'))
      if plugin_parser_dir and vim.uv.fs_stat(plugin_parser_dir) then
        local plugin_parser_prefix = plugin_parser_dir .. '/'
        for _, lang in ipairs { 'c', 'lua', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' } do
          local parser_pattern = ('parser/%s.*'):format(lang)
          for _, path in ipairs(vim.api.nvim_get_runtime_file(parser_pattern, true)) do
            local parser_path = vim.fs.normalize(path)
            local is_plugin_parser = parser_path:sub(1, #plugin_parser_prefix) == plugin_parser_prefix
            if not is_plugin_parser then
              pcall(vim.treesitter.language.add, lang, { path = parser_path })
              break
            end
          end
        end
      end

      local can_auto_install = not vim.g.ba_skip_treesitter_install
          and opts.auto_install ~= false
          and vim.fn.executable('tree-sitter') == 1

      local highlight = opts.highlight or {}
      local indent = opts.indent or {}
      local extra_regex = highlight.additional_vim_regex_highlighting or {}
      local disabled_indent = indent.disable or {}
      local attempted_install = {}
      local available_langs

      local function has_value(list, value)
        return value ~= nil and value ~= '' and vim.tbl_contains(list, value)
      end

      local function is_installable(lang)
        if not available_langs then
          available_langs = {}
          for tier = 1, 3 do
            for _, name in ipairs(treesitter.get_available(tier)) do
              available_langs[name] = true
            end
          end
        end
        return available_langs[lang] == true
      end

      local enable

      local function enable_for_langs(langs)
        local wanted = {}
        for _, lang in ipairs(langs) do
          wanted[lang] = true
        end
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) then
            local ft = vim.bo[buf].filetype
            if ft ~= '' and wanted[vim.treesitter.language.get_lang(ft) or ft] then
              enable(buf, false)
            end
          end
        end
      end

      local function install_langs(langs)
        local task = treesitter.install(langs)
        if task and type(task.await) == 'function' then
          task:await(function(err, ok_install)
            if err or not ok_install then
              return
            end
            vim.schedule(function()
              enable_for_langs(langs)
            end)
          end)
        end
      end

      enable = function(buf, allow_install)
        if not vim.api.nvim_buf_is_valid(buf) then
          return
        end
        local ft = vim.bo[buf].filetype
        if ft == '' then
          return
        end

        local lang = vim.treesitter.language.get_lang(ft) or ft
        local ok, parser = pcall(vim.treesitter.get_parser, buf, lang)
        local has_parser = ok and parser ~= nil

        if not has_parser then
          if allow_install ~= false and can_auto_install and not attempted_install[lang] and is_installable(lang) then
            attempted_install[lang] = true
            install_langs { lang }
          end
          return
        end

        if highlight.enable ~= false then
          pcall(vim.treesitter.start, buf, lang)
          if has_value(extra_regex, ft) or has_value(extra_regex, lang) then
            vim.bo[buf].syntax = 'ON'
          end
        end

        if indent.enable and not has_value(disabled_indent, ft) and not has_value(disabled_indent, lang) then
          local has_indent_query, query = pcall(vim.treesitter.query.get, lang, 'indents')
          if has_indent_query and query then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end

      local ensure_installed = vim.list.unique(opts.ensure_installed or {})
      if can_auto_install and #ensure_installed > 0 then
        vim.schedule(function()
          local installed = treesitter.get_installed()
          local missing = vim.tbl_filter(function(lang)
            return not attempted_install[lang] and not vim.list_contains(installed, lang)
          end, ensure_installed)
          if #missing > 0 then
            for _, lang in ipairs(missing) do
              attempted_install[lang] = true
            end
            install_langs(missing)
          end
        end)
      end

      local group = vim.api.nvim_create_augroup('ba_treesitter', { clear = true })
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function(args)
          enable(args.buf, true)
        end,
      })

      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          enable(buf, true)
        end
      end
    end,
  },
}
