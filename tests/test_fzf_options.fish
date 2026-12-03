source (status dirname)/../functions/__lophius_fzf_default_opts.fish
source (status dirname)/../functions/__lophius_fzf.fish

function fzf
  echo "env=$FZF_DEFAULT_OPTS"
  echo "file=$FZF_DEFAULT_OPTS_FILE"
  echo "argv=$argv"
end

function _run_fzf
  set -e FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE LOPHIUS_COMMON_OPTS
  __lophius_fzf --prompt=rule
end

@test "lophius defaults go into FZF_DEFAULT_OPTS" (
  _run_fzf | string match -q -- "env=*--height=80%*--border=rounded*"
) $status -eq 0

@test "required options are passed last" (
  _run_fzf | string match -q -- "argv=--prompt=rule --ansi --print0"
) $status -eq 0

@test "user FZF_DEFAULT_OPTS comes after lophius defaults" (
  set -e FZF_DEFAULT_OPTS_FILE LOPHIUS_COMMON_OPTS
  set -gx FZF_DEFAULT_OPTS '--height=10 --no-border'
  __lophius_fzf | string match -q -r -- '^env=.*--border=rounded.* --height=10 --no-border$'
) $status -eq 0

set -l optsfile (mktemp)
echo '--layout=reverse' > $optsfile
@test "FZF_DEFAULT_OPTS_FILE is inlined between defaults and FZF_DEFAULT_OPTS, then cleared" (
  set -e LOPHIUS_COMMON_OPTS
  set -gx FZF_DEFAULT_OPTS '--no-border'
  set -gx FZF_DEFAULT_OPTS_FILE $optsfile
  set -l out (__lophius_fzf)
  string match -q -r -- '^env=.*--border=rounded.* --layout=reverse --no-border$' $out
  and contains -- 'file=' $out
) $status -eq 0
rm $optsfile

@test "LOPHIUS_COMMON_OPTS precedes rule options" (
  set -e FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE
  set -g LOPHIUS_COMMON_OPTS --height=50%
  __lophius_fzf --prompt=rule | string match -q -- 'argv=--height=50% --prompt=rule --ansi --print0'
) $status -eq 0

set -e FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE LOPHIUS_COMMON_OPTS
functions -e fzf _run_fzf
