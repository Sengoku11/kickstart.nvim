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

      local ensure_installed = vim.list.unique(opts.ensure_installed or {})
      if
          not vim.g.ba_skip_treesitter_install
          and opts.auto_install ~= false
          and #ensure_installed > 0
          and vim.fn.executable('tree-sitter') == 1
      then
        vim.schedule(function()
          local installed = treesitter.get_installed()
          local missing = vim.tbl_filter(function(lang)
            return not vim.list_contains(installed, lang)
          end, ensure_installed)
          if #missing > 0 then
            treesitter.install(missing)
          end
        end)
      end

      local highlight = opts.highlight or {}
      local indent = opts.indent or {}
      local extra_regex = highlight.additional_vim_regex_highlighting or {}
      local disabled_indent = indent.disable or {}

      local function has_value(list, value)
        return value ~= nil and value ~= '' and vim.tbl_contains(list, value)
      end

      local function enable(buf)
        local ft = vim.bo[buf].filetype
        if ft == '' then
          return
        end

        local lang = vim.treesitter.language.get_lang(ft) or ft
        local ok, parser = pcall(vim.treesitter.get_parser, buf, lang)
        local has_parser = ok and parser ~= nil

        if highlight.enable ~= false and has_parser then
          pcall(vim.treesitter.start, buf, lang)
          if has_value(extra_regex, ft) or has_value(extra_regex, lang) then
            vim.bo[buf].syntax = 'ON'
          end
        end

        if indent.enable and has_parser and not has_value(disabled_indent, ft) and not has_value(disabled_indent, lang) then
          local has_indent_query, query = pcall(vim.treesitter.query.get, lang, 'indents')
          if has_indent_query and query then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end

      local group = vim.api.nvim_create_augroup('ba_treesitter', { clear = true })
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function(args)
          enable(args.buf)
        end,
      })

      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          enable(buf)
        end
      end
    end,
  },
}
