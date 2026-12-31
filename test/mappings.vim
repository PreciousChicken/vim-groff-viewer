" Run from the repository root with vim -Nu NONE -i NONE -n -es -V1 -S test/mappings.vim
set nocompatible
if index(split(&runtimepath, ','), '.') < 0
  set runtimepath+=.
endif
filetype plugin on
let maplocalleader = ','
nnoremap ,o :echo 'global'<CR>

function! s:CheckGroff()
  call assert_true(exists('#savetemp#BufWritePost#<buffer>'))
  for [key, action] in [['o', 'OpenViewer'], ['p', 'PrintPS'], ['wc', 'CountWords']]
    let mapping = maparg(',' . key, 'n', 0, 1)
    call assert_equal(1, get(mapping, 'buffer', 0), key)
    call assert_match(action, get(mapping, 'rhs', ''), key)
  endfor
endfunction

function! s:CheckOther()
  call assert_equal(":echo 'global'<CR>", maparg(',o', 'n'))
  call assert_equal('', maparg(',p', 'n'))
  call assert_equal('', maparg(',wc', 'n'))
endfunction

setlocal filetype=nroff
call s:CheckGroff()
new
setlocal filetype=html
call s:CheckOther()
setlocal filetype=nroff
call s:CheckGroff()
setlocal filetype=text
call s:CheckOther()
call assert_false(exists('b:did_ftplugin_groff_viewer'))
call assert_false(exists('#savetemp#BufWritePost#<buffer>'))
setlocal filetype=nroff
call s:CheckGroff()
nnoremap <buffer> ,p :echo 'mine'<CR>
setlocal filetype=text
call assert_equal(":echo 'mine'<CR>", maparg(',p', 'n'))
close
call s:CheckGroff()

let g:groffviewer_no_mappings = v:true
new
setlocal filetype=nroff
call s:CheckOther()

let g:groffviewer_no_mappings = v:false
let g:no_plugin_maps = 1
new
setlocal filetype=nroff
call s:CheckOther()

if !empty(v:errors)
  for error in v:errors
    echom error
  endfor
  cquit
endif
echom "Buffer-local groff mappings passed"
qa!
