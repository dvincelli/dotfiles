" enable true color (24-bit color) in term
if has('termguicolors')
  set termguicolors
endif

" use a nice stock colorscheme, i find this one easy on the eyes
silent! colorscheme darkblue

" This belongs after the colorscheme is set
highlight SpecialKey ctermfg=NONE ctermbg=236 guifg=NONE guibg=#21222C
highlight NonText    ctermbg=236 guibg=#21222C
"test:	   	 ....    test 1,2,3   

" hightlight espaces at end of lines
highlight OverLength ctermbg=darkred guibg=darkred
match OverLength /\%81v.*/

" hightlight espaces at end of lines
highlight WhitespaceEOL ctermbg=darkred guibg=darkred
match WhitespaceEOL /\s\+$/

" This will highlight spaces before a tab:
highlight RedundantSpaces ctermbg=darkred guibg=darkred
match RedundantSpaces /\s\+$\| \+\ze\t/

" show trailing spaces, tabs
set list
set listchars=tab:\ \ ,trail:\ ,nbsp:\ 
"test:	   	 ....    test 1,2,3  

" Shortcut to rapidly toggle `set list`
nmap <leader><esc> :set list!<CR>
