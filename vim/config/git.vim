" git status
" --- no-plugin git statusline (fast + fail-safe) ---
if executable('git')
  " Run git in the buffer's own directory without changing Vim's cwd.
  function! s:GitUpdate()
    let b:git_branch = ''
    let b:git_dirty  = 0
    let l:dir = expand('%:p:h:S')
    let l:out = system('git -C ' . l:dir . ' branch --show-current 2>/dev/null')
    if v:shell_error == 0
      let b:git_branch = trim(l:out)
    endif
    let l:out = system('git -C ' . l:dir . ' status --porcelain 2>/dev/null')
    if v:shell_error == 0
      let b:git_dirty = (l:out !=# '')
    endif
  endfunction

 function! GitStatusline()
    if !exists('b:git_branch') | call s:GitUpdate() | endif
    if b:git_branch ==# '' | return '' | endif
    return ' [⎇ ' . b:git_branch . (b:git_dirty ? ' ✗' : ' ✓') . ']'
  endfunction

  " Refresh only on events that actually change the state.
  augroup GitStatusline
    au!
    au BufEnter,BufWritePost,FocusGained,ShellCmdPost * call s:GitUpdate()
  augroup END
else
 function! GitStatusline()
    return ''
  endfunction
endif

" %F Full path to the file in the buffer ~/src
" %f relative path to the file in the buffer
" %m modified flag: [+]
" %r readonly flag: [RO]
" %h help buffer flag: [help]
" %w Preview window flag: [preview]
" = seperation point between left and right aligned items
" %Y Type of file in the buffer
" %{&ff} line ending style
" %l,%v line, columne
" %p percentage through file in lines as in CTRL_G
" %L Number of lines in the buffer
set statusline=%F%m%r%h%w%{GitStatusline()}%=\ [%Y]\ [%{&ff}]\ [%04l,%04v]\ [%p%%]\ [%L]

" Open a 3-way diff for the current file during a conflict
command! -buffer -nargs=0 GitConflictDiff call s:GitConflictDiff()

function! s:GitConflictDiff()
  let l:file = expand('%:p')
  let l:rel  = fnamemodify(l:file, ':.')

  " Check we're actually in a conflict
  if !filereadable(getcwd() . '/.git/MERGE_HEAD')
        \ && !isdirectory(getcwd() . '/.git/rebase-merge')
        \ && !isdirectory(getcwd() . '/.git/rebase-apply')
    echo 'Not in a merge/rebase conflict'
    return
  endif

  " Open ours vs theirs in a vertical diff
  execute 'diffsplit'
  let l:theirs = systemlist('git show :3:' . l:rel)
  if v:shell_error
    echo 'No "theirs" version for ' . l:rel
    diffoff!
    return
  endif
  setlocal buftype=nofile bufhidden=wipe noswapfile
  silent file '[theirs] ' . l:rel
  %delete
  call setline(1, l:theirs)
  diffthis
  wincmd p
  diffthis

  " Mappings to pick a side
  nnoremap <buffer> <leader>o :diffget 2<CR>  " take ours
  nnoremap <buffer> <leader>t :diffget 3<CR>  " take theirs
  nnoremap <buffer> <leader>a :diffget 1<CR>  " take base (effectively "theirs minus ours")
endfunction

" Auto-detect conflict markers and offer the command
autocmd FileType * if search('^<<<<<<< ', 'nw') | echo 'Conflict detected — :GitConflictDiff' | endif

augroup GitCommitDiff
  au!
  " Fires when Vim detects the commit message buffer
  au FileType gitcommit DiffGitCached | wincmd J
augroup END


