return {

  { -- Linting
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function(_, opts)
      local lint = require 'lint'

      -- To allow other plugins to add linters to require('lint').linters_by_ft,
      -- instead set linters_by_ft like this:
      lint.linters_by_ft = lint.linters_by_ft or {}

      -- Disable default linters unless explicitly configured via `opts.linters_by_ft`:
      lint.linters_by_ft['clojure'] = nil
      lint.linters_by_ft['dockerfile'] = nil
      lint.linters_by_ft['inko'] = nil
      lint.linters_by_ft['janet'] = nil
      lint.linters_by_ft['json'] = nil
      lint.linters_by_ft['markdown'] = nil
      lint.linters_by_ft['rst'] = nil
      lint.linters_by_ft['ruby'] = nil
      lint.linters_by_ft['terraform'] = nil
      lint.linters_by_ft['text'] = nil

      if opts and type(opts.linters_by_ft) == 'table' then
        for ft, linters in pairs(opts.linters_by_ft) do
          lint.linters_by_ft[ft] = linters
        end
      end

      -- Create autocommand which carries out the actual linting
      -- on the specified events.
      local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = function()
          -- Only run the linter in buffers that you can modify in order to
          -- avoid superfluous noise, notably within the handy LSP pop-ups that
          -- describe the hovered symbol using Markdown.
          if not vim.bo.modifiable then
            return
          end
          local names = lint._resolve_linter_by_ft(vim.bo.filetype)
          local available = vim.tbl_filter(function(name)
            local linter = lint.linters[name]
            if type(linter) == 'function' then
              linter = linter()
            end
            if type(linter) ~= 'table' then
              return false
            end
            local cmd = type(linter.cmd) == 'function' and linter.cmd() or linter.cmd
            return type(cmd) == 'string' and vim.fn.executable(cmd) == 1
          end, names)
          if #available > 0 then
            lint.try_lint(available)
          end
        end,
      })
    end,
  },
}
