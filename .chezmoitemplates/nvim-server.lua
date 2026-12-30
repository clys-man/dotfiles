-- Perfil servidor: sem plugins, LSPs ou compilacao
require 'core.options'
vim.o.showmode = true -- sem lualine para mostrar o modo

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set
map({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
map('n', '<leader>w', '<cmd>w<CR>')
map('n', '<C-q>', '<cmd>q<CR>')
map('n', 'x', '"_x')
map('v', 'p', '"_dP')
map('n', '<C-d>', '<C-d>zz')
map('n', '<C-u>', '<C-u>zz')
map('n', 'n', 'nzzzv')
map('n', 'N', 'Nzzzv')
map('v', '<', '<gv')
map('v', '>', '>gv')
map('n', '<S-l>', '<cmd>bnext<CR>')
map('n', '<S-h>', '<cmd>bprevious<CR>')
map('n', '<leader>bd', '<cmd>bdelete<CR>')
map('n', '<leader>sv', '<C-w>v')
map('n', '<leader>sh', '<C-w>s')
for _, key in ipairs { 'h', 'j', 'k', 'l' } do
  map('n', '<C-' .. key .. '>', '<C-w>' .. key)
end

vim.cmd.colorscheme 'catppuccin'
