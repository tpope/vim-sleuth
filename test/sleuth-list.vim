set nocompatible
set runtimepath^=.
let g:sleuth_neighbor_limit = 0
setglobal shiftwidth=4 tabstop=8
runtime plugin/sleuth.vim

function! s:detect(lines, enabled, pattern) abort
  enew!
  setlocal formatoptions&
  if a:enabled
    setlocal formatoptions+=n
  else
    setlocal formatoptions-=n
  endif
  let &l:formatlistpat = a:pattern
  call setline(1, a:lines)
  setlocal filetype=markdown
  Sleuth
  return &l:shiftwidth
endfunction

let s:pattern = '^\s*\d\+[\]:.)}\t ]\s*'
let s:list = ['List', '', '    1 Notes', '', '    2 Some notes', '      continued', '      continued', '    3 Other', '      continued']
call assert_equal(4, s:detect(s:list, 1, s:pattern), 'list continuations')
call assert_equal(2, s:detect(s:list, 0, s:pattern), 'formatoptions without n')
call assert_equal(2, s:detect(['root', '  branch', 'root', '  branch', 'root', '  branch'], 1, s:pattern), 'ordinary indentation')
call assert_equal(2, s:detect(['root', '  branch', 'root', '  branch', 'root', '  branch'], 1, '^\s*'), 'whitespace-only pattern does not identify a list')
call assert_equal(2, s:detect(s:list, 1, '^\s*[-*] \+'), 'nonmatching formatlistpat')
call assert_equal(4, s:detect(['root', '    - Item', '      continuation', '    - Next', '      continuation'], 1, '^\s*[-*] \+'), 'custom list marker')
call assert_equal(4, s:detect(['root', '    1 Item', '      continuation', '        nested ordinary indent'], 1, s:pattern), 'nested indentation remains visible')
call assert_equal(4, s:detect(['root', '    10 Item', '       continuation', '       continuation', '    11 More', '       continuation'], 1, s:pattern), 'multi-digit list marker')
call assert_equal(4, s:detect(['root', "    1\tItem", '        continuation', '    2 Item', '      continuation', '    3 Item', '      continuation'], 1, s:pattern), 'tab after list marker')

" Neighbor files are read as text and do not inherit this buffer's list options.
let s:guess = matchstr(execute('function /_Guess'), '<SNR>\d\+_Guess')
let s:detected = {'bufname': 'current', 'filetype': 'markdown', 'options': {}, 'defaults': {}, 'heuristics': {}}
setlocal formatoptions+=n
let &l:formatlistpat = s:pattern
call call(s:guess, ['neighbor', s:detected, s:list])
call assert_equal(2, s:detected.options.shiftwidth[0], 'neighbor does not use current buffer list settings')
if !empty(v:errors)
  for error in v:errors
    echomsg error
  endfor
  cquit 1
endif
qa!
