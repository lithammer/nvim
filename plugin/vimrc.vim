" :h last-position-jump
augroup restore_cursor_position
  autocmd!
  autocmd BufReadPre * autocmd FileType <buffer> ++once
    \ let s:line = line("'\"")
    \ | if s:line >= 1 && s:line <= line("$") && &filetype !~# 'commit'
    \      && index(['xxd', 'gitrebase'], &filetype) == -1
    \ |   execute "normal! g`\""
    \ | endif
augroup END

" :h vim.hl
augroup highlight_op
  autocmd!
  autocmd TextYankPost,TextPutPost * silent! lua vim.hl.hl_op()
augroup END

" Ensure relative paths in :buffers.
augroup buffer_relative_paths
  autocmd!
  autocmd BufReadPost * call chdir(getcwd())
augroup END

command W w

augroup quickfix
  autocmd!
  autocmd QuickFixCmdPost [^l]* ++nested botright cwindow
  autocmd QuickFixCmdPost l* ++nested botright lwindow
augroup END
