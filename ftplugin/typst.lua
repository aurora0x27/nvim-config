if vim.b.did_ftplugin then
  return
end

if Lang.is_plugin_enabled('typst-preview') then
  vim.keymap.set('n', '<leader>lcp', '<cmd>TypstPreviewToggle<CR>', {
    desc = '[P]review',
    noremap = true,
    silent = true,
    buf = 0,
  })
end
