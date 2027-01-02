-- Bufferline: IDE-style top tab bar for open buffers (matches LazyVim defaults).
-- Uses mini.bufremove (from mini.nvim) so closing a buffer preserves window splits.

vim.pack.add { 'https://github.com/akinsho/bufferline.nvim' }

local bufremove = require 'mini.bufremove'
bufremove.setup()

local crust = '#0B0C10'
local bg = '#0F1015'
local surface = '#15171D'
local overlay = '#20232B'
local fg = '#A1BDCE'
local fg_strong = '#E8EDF0'
local muted = '#7A8494'
local accent = '#92C6F0'
local teal = '#94E2D5'
local sand = '#E8DBBD'
local red = '#F38BA8'

require('bufferline').setup {
  options = {
    close_command = function(n) bufremove.delete(n, false) end,
    right_mouse_command = function(n) bufremove.delete(n, false) end,
    diagnostics = 'nvim_lsp',
    always_show_bufferline = true,
    show_close_icon = false,
    offsets = {
      {
        filetype = 'neo-tree',
        text = 'Files',
        highlight = 'Directory',
        text_align = 'left',
        separator = true,
      },
    },
  },
  -- keep in sync with colors/excalibur.lua (bufferline overrides TabLine* on setup)
  highlights = {
    fill = { bg = crust },
    background = { fg = muted, bg = surface },
    buffer_visible = { fg = fg, bg = surface },
    buffer_selected = { fg = fg_strong, bg = bg, bold = true, italic = false },
    indicator_visible = { fg = surface, bg = surface },
    indicator_selected = { fg = accent, bg = bg },
    separator = { fg = crust, bg = surface },
    separator_visible = { fg = crust, bg = surface },
    separator_selected = { fg = crust, bg = bg },
    offset_separator = { fg = overlay, bg = crust },
    close_button = { fg = muted, bg = surface },
    close_button_visible = { fg = fg, bg = surface },
    close_button_selected = { fg = fg_strong, bg = bg },
    modified = { fg = sand, bg = surface },
    modified_visible = { fg = sand, bg = surface },
    modified_selected = { fg = sand, bg = bg },
    duplicate = { fg = muted, bg = surface, italic = true },
    duplicate_visible = { fg = fg, bg = surface, italic = true },
    duplicate_selected = { fg = fg, bg = bg, italic = true },
    tab = { fg = muted, bg = surface },
    tab_selected = { fg = fg_strong, bg = bg, bold = true },
    tab_separator = { fg = crust, bg = surface },
    tab_separator_selected = { fg = crust, bg = bg },
    diagnostic = { fg = muted, bg = surface },
    diagnostic_visible = { fg = fg, bg = surface },
    diagnostic_selected = { fg = fg_strong, bg = bg, bold = true },
    hint = { fg = muted, bg = surface },
    hint_visible = { fg = muted, bg = surface },
    hint_selected = { fg = fg, bg = bg, bold = true },
    hint_diagnostic = { fg = muted, bg = surface },
    hint_diagnostic_visible = { fg = muted, bg = surface },
    hint_diagnostic_selected = { fg = muted, bg = bg, bold = true },
    info = { fg = teal, bg = surface },
    info_visible = { fg = teal, bg = surface },
    info_selected = { fg = teal, bg = bg, bold = true },
    info_diagnostic = { fg = teal, bg = surface },
    info_diagnostic_visible = { fg = teal, bg = surface },
    info_diagnostic_selected = { fg = teal, bg = bg, bold = true },
    warning = { fg = sand, bg = surface },
    warning_visible = { fg = sand, bg = surface },
    warning_selected = { fg = sand, bg = bg, bold = true },
    warning_diagnostic = { fg = sand, bg = surface },
    warning_diagnostic_visible = { fg = sand, bg = surface },
    warning_diagnostic_selected = { fg = sand, bg = bg, bold = true },
    error = { fg = red, bg = surface },
    error_visible = { fg = red, bg = surface },
    error_selected = { fg = red, bg = bg, bold = true },
    error_diagnostic = { fg = red, bg = surface },
    error_diagnostic_visible = { fg = red, bg = surface },
    error_diagnostic_selected = { fg = red, bg = bg, bold = true },
    pick = { fg = red, bg = surface, bold = true },
    pick_visible = { fg = red, bg = surface, bold = true },
    pick_selected = { fg = red, bg = bg, bold = true },
  },
}

vim.keymap.set('n', '<S-h>', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Prev buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>BufferLineCycleNext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '[b', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Prev buffer' })
vim.keymap.set('n', ']b', '<cmd>BufferLineCycleNext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '[B', '<cmd>BufferLineMovePrev<CR>', { desc = 'Move buffer left' })
vim.keymap.set('n', ']B', '<cmd>BufferLineMoveNext<CR>', { desc = 'Move buffer right' })

vim.keymap.set('n', '<leader>bd', function() bufremove.delete(0, false) end, { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>bn', '<cmd>enew<CR>', { desc = '[B]uffer [N]ew' })
vim.keymap.set('n', '<leader>bo', '<cmd>BufferLineCloseOthers<CR>', { desc = '[B]uffer close [O]thers' })
vim.keymap.set('n', '<leader>bp', '<cmd>BufferLineTogglePin<CR>', { desc = '[B]uffer toggle [P]in' })
vim.keymap.set('n', '<leader>bP', '<cmd>BufferLineGroupClose ungrouped<CR>', { desc = '[B]uffer close non-[P]inned' })
vim.keymap.set('n', '<leader>br', '<cmd>BufferLineCloseRight<CR>', { desc = '[B]uffer close [R]ight' })
vim.keymap.set('n', '<leader>bl', '<cmd>BufferLineCloseLeft<CR>', { desc = '[B]uffer close [L]eft' })
