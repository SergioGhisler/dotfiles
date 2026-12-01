local group = vim.api.nvim_create_augroup("MarkdownNavigation", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function(event)
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.showbreak = "↪ "

    vim.keymap.set("n", "j", "gj", {
      buffer = event.buf,
      desc = "Move down one displayed line",
    })
    vim.keymap.set("n", "k", "gk", {
      buffer = event.buf,
      desc = "Move up one displayed line",
    })
  end,
})
