-- Lazygit integration via snacks.nvim (matches Herdr's 85% popup and native Lazygit look).

vim.pack.add { 'https://github.com/folke/snacks.nvim' }

local Snacks = require 'snacks'

-- keep lazygit's native ANSI colors (same as herdr) while enabling host-nvim file edits
local cache_dir = vim.fn.stdpath 'cache'
vim.fn.mkdir(cache_dir, 'p')
local nvim_cfg = vim.fs.joinpath(cache_dir, 'lazygit-nvim.yml')
if not vim.uv.fs_stat(nvim_cfg) then
  vim.fn.writefile({ 'os:', '  editPreset: "nvim-remote"' }, nvim_cfg)
end

local config_files = {}
if vim.env.LG_CONFIG_FILE and vim.env.LG_CONFIG_FILE ~= '' then
  table.insert(config_files, vim.env.LG_CONFIG_FILE)
else
  local user_cfg = vim.fs.joinpath(vim.env.XDG_CONFIG_HOME or vim.fs.joinpath(vim.env.HOME, '.config'), 'lazygit', 'config.yml')
  if vim.uv.fs_stat(user_cfg) then table.insert(config_files, user_cfg) end
end
table.insert(config_files, nvim_cfg)

Snacks.setup {
  lazygit = {
    enabled = true,
    configure = false,
    env = {
      LG_CONFIG_FILE = table.concat(config_files, ','),
    },
    win = {
      style = 'lazygit',
      width = 0.85,
      height = 0.85,
      border = 'rounded',
      wo = {
        winhighlight = 'Normal:Normal,NormalNC:Normal,FloatBorder:WinSeparator',
      },
      -- nowait avoids the 300ms timeoutlen delay from the global <Esc><Esc> terminal map
      keys = {
        term_normal = {
          '<esc>',
          function(self)
            self.esc_timer = self.esc_timer or vim.uv.new_timer()
            if self.esc_timer:is_active() then
              self.esc_timer:stop()
              vim.cmd 'stopinsert'
            else
              self.esc_timer:start(200, 0, function() end)
              return '<esc>'
            end
          end,
          mode = 't',
          expr = true,
          nowait = true,
          desc = 'Double escape to normal mode',
        },
      },
    },
  },
}

vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit() end, { desc = '[G]it Lazy[g]it' })
vim.keymap.set('n', '<leader>gl', function() Snacks.lazygit.log() end, { desc = '[G]it [L]og (Lazygit)' })
vim.keymap.set('n', '<leader>gf', function() Snacks.lazygit.log_file() end, { desc = '[G]it [F]ile history (Lazygit)' })
