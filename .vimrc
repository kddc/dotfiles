set nocompatible
filetype plugin indent on
syntax on

" Farben
set background=dark
silent! colorscheme monokai

" Anzeige
set number
set showmatch
set showcmd
set laststatus=2
set title
set encoding=utf-8
set list
set listchars=tab:▸\ ,eol:¬,trail:⋅,extends:❯,precedes:❮
set showbreak=↪
set textwidth=120
set colorcolumn=+1
highlight ColorColumn ctermbg=234
set statusline=%F%m%r%h%w\ [%Y]\ [%{&ff}]%=[%04l,%04v]\ [%p%%]\ [%L]

" Trailing Whitespace rot markieren
highlight WhitespaceEOL ctermbg=Red guibg=Red
match WhitespaceEOL /\s\+$/

" Suche
set ignorecase smartcase incsearch hlsearch

" Einrückung
set expandtab tabstop=2 shiftwidth=2 softtabstop=2

" Verhalten
set mouse=a
set autoread
set autowrite
set backspace=indent,eol,start
set nobackup nowritebackup noswapfile

" Persistentes Undo (außerhalb des Repos)
if has('persistent_undo')
  let s:undodir = expand('~/.local/state/vim/undo')
  if !isdirectory(s:undodir) | call mkdir(s:undodir, 'p') | endif
  let &undodir = s:undodir
  set undofile
endif

" Beim Öffnen an die letzte Position springen
autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

" Mappings
inoremap jj <Esc>
nnoremap <C-J> m`o<Esc>``
nnoremap <C-K> m`O<Esc>``
nnoremap j gj
nnoremap k gk
nnoremap <silent> n nzz
nnoremap <silent> N Nzz
nnoremap <silent> * *zz
nnoremap <silent> # #zz
nnoremap <silent> g* g*zz
