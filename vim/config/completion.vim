set completeopt=menuone,noinsert,noselect
set completefunc=SmartComplete

set wildmenu		" enable wildmenu
set wildmode=list:longest,full	" match order
set wildchar=<tab>	" complete on tab
set wildignore+=.git,*.pyc,*.egg,./data/**,./build/**,./dist/**,./*.egg-info/**,./*.egg/,data/*,build/*,dist/*,*.egg-info,*.egg/**

" change default auto-complete menu colors
"highlight Pmenu ctermfg=1 ctermbg=4 guibg=grey30

" do not complete on these
set suffixes+=.bak,~,.swp,.o,.info,.aux,.log,.dvi,.bbl,.blg,.brf,.cb,.ind,.idx,.ilg,.inx,.out,.toc,.cmi,.cmo,.swo,.pyc,TAGS

function! SmartTab()
    if pumvisible()
        let l:ci = complete_info()
        if l:ci.selected >= 0 && l:ci.items[l:ci.selected].abbr ==# '⇥'
            return "\<C-y>"
        endif
        return "\<C-n>"
    endif
    let l:col = col('.') - 1
    if !l:col || getline('.')[l:col - 1] !~ '\k'
        return "\<Tab>"
    endif
    return "\<C-x>\<C-u>"
endfunction

function! SmartComplete(findstart, base)
    if a:findstart
        if !empty(get(b:, 'smart_omni', ''))
            return call(function(b:smart_omni), [1, ''])
        endif
        let l:start = col('.') - 1
        while l:start > 0 && getline('.')[l:start - 1] =~# '\k'
            let l:start -= 1
        endwhile
        return l:start
    endif

    if !empty(get(b:, 'smart_omni', ''))
        let l:items = call(function(b:smart_omni), [0, a:base])
    else
        let l:items = []
        let l:seen = {}
        for l:buf in getbufinfo({'bufloaded': 1})
            for l:line in getbufline(l:buf.bufnr, 1, '$')
                let l:pos = 0
                while 1
                    let l:word = matchstr(l:line, '\k\+', l:pos)
                    if empty(l:word)
                        break
                    endif
                    if stridx(l:word, a:base) == 0 && !has_key(l:seen, l:word)
                        let l:seen[l:word] = 1
                        call add(l:items, l:word)
                    endif
                    let l:pos = matchend(l:line, '\k\+', l:pos)
                endwhile
            endfor
        endfor
    endif

    call add(l:items, {
        \ 'word': a:base . "\t",
        \ 'abbr': '⇥',
        \ 'menu': 'literal Tab'
        \ })

    return l:items
endfunction

function! s:WrapOmni()
    if &l:omnifunc !=# ''
        let b:smart_omni = &l:omnifunc
    endif
endfunction

autocmd FileType * call s:WrapOmni()

inoremap <expr> <Tab>   SmartTab()
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR>    pumvisible() ? (complete_info().selected == -1 ? "\<C-n>" : "\<C-y>") : "\<CR>"
inoremap <expr> <Esc>   pumvisible() ? "\<C-e>" : "\<Esc>"
