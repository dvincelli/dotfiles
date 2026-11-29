" file explorer preferences
let g:netrw_list_hide = ".*\.pyc$,^darcs.*,.*patch$,_darcs,*.egg-info,\.svn,\.hg,\.git,\.swp,\.swo,_build"
let g:netrw_noretmap = 1 " do not make double click return to netrw browser
let g:netrw_use_noswf = 1
let g:netrw_keepdir = 0    " ensures actions happens in dir
let g:netrw_liststyle = 3  " tree view instead of flat list
let g:netrw_banner = 0     " no giant banner

nnoremap - :Explore<CR>

" Safe recursive delete with a confirmation prompt
function! NetrwSafeDelete()
    let l:item = expand('<cfile>')
    if empty(l:item) || l:item ==# './' || l:item ==# '../'
        return
    endif

    let l:path = b:netrw_curdir . '/' . l:item

    if isdirectory(l:path)
        if confirm("Recursively delete directory '" . l:item . "'?", "&Yes\n&No", 2) == 1
            call system('rm -rf ' . shellescape(l:path))
            execute "normal \<C-l>"
        endif
    else
        call delete(l:path)
        execute "normal \<C-l>"
    endif
endfunction

augroup NetrwCustom
    autocmd!
    " Persistent cheat sheet in the statusline (only when inside netrw)
    autocmd FileType netrw setlocal statusline=\ [%%]\ New\ File\ \ [d]\ New\ Dir\ \ [R]\ Rename\ \ [D]\ Delete\ \ [mf]\ Mark\ \ [-]\ Up\ %=\ %{b:netrw_curdir}\
    " Override 'D' with smart single-file / prompted-directory delete
    autocmd FileType netrw nnoremap <buffer> <silent> D :call NetrwSafeDelete()<CR>
augroup END


