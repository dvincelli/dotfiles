" This vimrc is intended to run on a stock reasonably modern version of plain
" VIM like Vim classic, vim 8.x or vim 9.x - it depends on no plugins
" intentionally, it also expects a modern version of XTerm with truecolor and
" mouse support. It is intentionally avoiding languageservers for the time
" being.

" Enable for debugging...
"profile start ~/vim-profile.log

" Prefer utf-8, respect bom encodings
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,latin1
set fileencoding=utf-8

scriptencoding utf-8 " this script is utf-8

set nocompatible     " we don't need vi compatibility, give us all of vim

let mapleader=','
let maplocalleader = ","

set laststatus=2     " always show a status line
"set cmdheight=2

set lazyredraw		" don't redraw when running macros
set ttyfast		" fast local tty

set visualbell		" stop the flashing
set t_vb=
set noerrorbells        " stop the beeping

set history=1000	" keep some history

set guioptions=a	" autoselect in VISUAL mode (ie X11 select)
set clipboard=unnamed,unnamedplus " Uses OS clipboard (shares clipboard accross vim instances)

set backspace=indent,eol,start " backspace over autoident, EOL, and start of insert

set number		" line numbers
set hlsearch		" highlight search matches

" <esc> also turns off highlighted matches
" nnoremap <esc> <esc>:nohl<cr>
" not needed with pack nohlsearch
set incsearch		" incremental search (jump to partial match)
set smartcase		" if I put case variation in my search, it's cause I care
set showmatch		" show matching brackets

set scrolloff=5		" keep at least this many lines above/below cursor
set sidescrolloff=5	" keep at least this many columns left/right of cursor

set showmode		" vim lets us know which mode we're in
set showcmd		" show partial command in last line of screen
set shortmess+=rnixnm	" shorter messages

"set nottybuiltin	" skips internal termcap, uses only system termcap

set title		" setup my title
" mouse support
set mouse=a		" enable mouse in all modes
set ttymouse=xterm2	" scroll, select

" Tell vim to remember certain things when we exit
" '50  :  marks will be remembered for up to 50 previously edited files
" "100 :  will save up to 100 lines for each register
" :1000  :  up to 1000 lines of command-line history will be remembered
" %    :  saves and restores the buffer list
" n... :  where to save the viminfo files
"
set viminfo='50,\"100,:1000,%,n~/.viminfo

" recursive search for files - :find *.py
" excludes default path /usr/include
set path=.,**,,

" fix for broken or slow syntax highlighting
set re=0

" vim-test (no plugins right now, so this is not needed)
set timeoutlen=500
set timeout

" persistent undo
set undofile
set undodir=~/.vim/undo//

if has('patch-9.1.0375')
  packadd comment       " comment lines: gcc for current line
  packadd editorconfig  " honor .editorconfig for indent, etc. settings
  packadd hlyank        " flash the yanked region
  packadd matchit       " filetype aware matching
  packadd osc52         " makes "+y work over SSH without X11 forwarding
  packadd nohlsearch    " remove highlight after brief (4s) timeout
  packadd editexisting  " e brings to already opened file
endif

" enable syntax highliting
syntax on
filetype plugin on
filetype indent on

source ~/.vim/config/ui.vim
source ~/.vim/config/git.vim
source ~/.vim/config/grep.vim
source ~/.vim/config/netrw.vim
source ~/.vim/config/completion.vim

" after reading a file, restore last cursor position
augroup RestoreCursor
  autocmd!
  autocmd BufReadPost *
    \ let line = line("'\"")
    \ | if line >= 1 && line <= line("$") && &filetype !~# 'commit'
    \      && index(['xxd', 'gitrebase'], &filetype) == -1
    \      && !&diff
    \ |   execute "normal! g`\""
    \ | endif
augroup END

" autoreload vimrc edits
augroup reload_vimrc
  autocmd!
  autocmd BufWritePost $MYVIMRC nested source $MYVIMRC
augroup END

" ctags
command! Ctags execute '!uctags -R .'
set tags=./tags,tags;

" Conditional include of ~/.vimrc.local
if filereadable(expand("~/.vimrc.local"))
  source ~/.vimrc.local
endif
