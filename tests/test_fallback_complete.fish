source (status dirname)/../functions/__lophius_fzf_default_opts.fish
source (status dirname)/../functions/__lophius_fallback_complete.fish
set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path

@test "__lophius_fallback_complete is defined" (functions -q __lophius_fallback_complete) $status -eq 0

function commandline
  contains -- -pc $argv; and echo foo
end
function complete
  contains -- '__lophius_files_probe ' $argv; and return
  printf 'a\tdesc\n'
end
function __lophius_fzf
  set -g _fzf_argv $argv
end
set -g COLUMNS 200

function _tabstop
  set -e FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE LOPHIUS_COMMON_OPTS
  $argv
  __lophius_fallback_complete
  string match -r -- '^--tabstop=.*' $_fzf_argv
end

set -l optsfile (mktemp)
echo '--tabstop=12' > $optsfile

@test "tabstop defaults to 8" (_tabstop true) = --tabstop=8
@test "tabstop from FZF_DEFAULT_OPTS is honoured" (_tabstop set -gx FZF_DEFAULT_OPTS --tabstop=12) = --tabstop=12
@test "tabstop from FZF_DEFAULT_OPTS_FILE is honoured" (_tabstop set -gx FZF_DEFAULT_OPTS_FILE $optsfile) = --tabstop=12
@test "tabstop from LOPHIUS_COMMON_OPTS is honoured" (_tabstop set -g LOPHIUS_COMMON_OPTS --tabstop 12) = --tabstop=12

rm $optsfile
set -e FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE LOPHIUS_COMMON_OPTS COLUMNS _fzf_argv
functions -e commandline complete __lophius_fzf _tabstop
