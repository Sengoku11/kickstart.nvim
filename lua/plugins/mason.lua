return {
  {
    'mason-org/mason.nvim',
    event = 'VeryLazy',
    cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonLog', 'MasonEnsureInstalled' },
    opts_extend = { 'ensure_installed' },
    opts = {
      ensure_installed = {},
    },
    config = function(_, opts)
      local ensure_installed = vim.list.unique(opts.ensure_installed or {})
      opts = vim.deepcopy(opts)
      opts.ensure_installed = nil
      require('mason').setup(opts)

      vim.api.nvim_create_user_command('MasonEnsureInstalled', function()
        if #ensure_installed == 0 then
          vim.notify('[mason] No packages configured in ensure_installed.', vim.log.levels.INFO)
          return
        end

        local mr = require 'mason-registry'
        local missing = vim.tbl_filter(function(tool)
          return not mr.is_installed(tool)
        end, ensure_installed)
        if #missing == 0 then
          vim.notify('[mason] All ensure_installed packages are already installed.', vim.log.levels.INFO)
          return
        end

        local function install_missing()
          for _, tool in ipairs(missing) do
            if mr.has_package(tool) then
              local pkg = mr.get_package(tool)
              if not pkg:is_installed() and not pkg:is_installing() then
                pkg:install()
              end
            end
          end
        end

        if mr.refresh then
          mr.refresh(install_missing)
        else
          install_missing()
        end
      end, { desc = 'Install missing Mason packages from opts.ensure_installed' })
    end,
  },

  {
    'mason-org/mason-lspconfig.nvim',
    event = 'VeryLazy',
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
    },
    opts = {
      ensure_installed = {
        'lua_ls',
        'harper_ls',
      },

      -- NOTE:
      -- mason-lspconfig auto-enables installed servers by default.
      -- Disable it completely, OR exclude, OR whitelist only.
      -- Pick ONE of the following:

      -- (A) Disable auto-enable entirely:
      automatic_enable = false,

      -- (B) Exclude specific tools only:
      -- automatic_enable = {
      --   exclude = { 'harper_ls' },
      -- },

      -- (C) Only auto-enable these servers:
      -- automatic_enable = { "lua_ls" },
    },
  },
}
