vim.bo.buflisted = false

vim.keymap.set('n', 'p', function()
  local opts = { idx = vim.fn.line('.'), items = 0 }
  local list = vim.fn.win_gettype() == 'loclist' and vim.fn.getloclist(0, opts)
    or vim.fn.getqflist(opts)
  local item = list.items[1]
  if item and item.bufnr > 0 and item.lnum > 0 then
    vim.cmd(('pbuffer +%d %d'):format(item.lnum, item.bufnr))
  end
end, { buffer = true, desc = 'Preview entry' })
