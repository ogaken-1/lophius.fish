set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path

set -l bin (mkdir -p $PWD/tmp; mktemp -d $PWD/tmp/bin.XXXXXX)
set -gx _transform_out $bin/out
printf '%s\n' '#!/bin/sh' \
  'for arg; do case "$arg" in --bind=ctrl-g:transform\(*) cmd=${arg#--bind=ctrl-g:transform(}; cmd=${cmd%)};; esac; done' \
  'FZF_PROMPT="Files> " sh -c "$cmd" >"$_transform_out"' \
  'printf "%s" "$LOPHIUS_PROBE" >"$_transform_out.probe"' >$bin/fzf
chmod +x $bin/fzf

function commandline; end
function __lophius_files_source; end
set -l saved_path $PATH
set -g PATH $bin $PATH
set -g LOPHIUS_DIFF_PAGER 'sed s/^/P:/'
set -g LOPHIUS_PROBE probe
__lophius_files_complete
set -g PATH $saved_path
set -l transformed (string collect <$bin/out)
set -l probe (string collect <$bin/out.probe)

@test "ctrl-g preview in the child fish uses the parent's LOPHIUS_DIFF_PAGER" (
  string match -q -- '*| sed s/^/P:/ ||*' $transformed; echo $status
) = 0

@test "every LOPHIUS_ variable reaches the processes fzf starts" "$probe" = probe

rm -r $bin
set -e LOPHIUS_DIFF_PAGER LOPHIUS_PROBE _transform_out
functions -e commandline __lophius_files_source
