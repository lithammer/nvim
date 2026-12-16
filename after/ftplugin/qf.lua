vim.bo.buflisted = false

local function preview_window()
  return vim.iter(vim.api.nvim_tabpage_list_wins(0)):find(function(win)
    return vim.wo[win].previewwindow
  end)
end

vim.keymap.set('n', 'p', function()
  local opts = { idx = vim.fn.line('.'), items = 0, id = 0, changedtick = 0 }
  local list = vim.fn.win_gettype() == 'loclist' and vim.fn.getloclist(0, opts)
    or vim.fn.getqflist(opts)
  local item = list.items[1]
  if not item or item.bufnr == 0 or item.lnum == 0 then
    return
  end

  local entry = { list.id, list.changedtick, list.idx }
  local win = preview_window()
  if win and vim.deep_equal(vim.w[win].qf_entry, entry) then
    vim.cmd.pclose()
    return
  end

  vim.cmd(('pbuffer +%d %d'):format(item.lnum, item.bufnr))
  vim.w[preview_window()].qf_entry = entry
end, { buffer = true, desc = 'Toggle entry preview' })
