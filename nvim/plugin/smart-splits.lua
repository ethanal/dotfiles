local backend

if vim.env.ZELLIJ then
  backend = 'smart-splits-backend-zellij-lua'
elseif vim.env.REX_BLOCK then
  backend = 'smart-splits-backend-rex'
end

if backend then
  require(backend).setup({})
end

require('smart-splits').setup({
  mux = { backend = backend },
})

vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left)
vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down)
vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up)
vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right)
