-- Preview the current Markdown file in Inlyne (auto-reloads on save).

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'mdx' },
  callback = function(ev)
    vim.keymap.set('n', '<leader>mp', function()
      local file = vim.api.nvim_buf_get_name(ev.buf)
      if file == '' then
        vim.notify('Save the file before previewing in Inlyne', vim.log.levels.WARN)
        return
      end
      vim.fn.jobstart({ 'inlyne', file }, { detach = true })
    end, { buffer = ev.buf, desc = '[M]arkdown [P]review (Inlyne)' })
  end,
})
