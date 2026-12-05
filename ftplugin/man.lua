if vim.b.did_ftplugin then
  return
end

vim.keymap.set('n', 'K', function()
  local word = vim.fn.expand '<cword>'
  vim.cmd.Man { args = { word } }
end, { silent = true, buf = 0, desc = 'Man: Jump to man page of current word' })
