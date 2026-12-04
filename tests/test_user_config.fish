source (status dirname)/../functions/__lophius_preview_bind.fish
source (status dirname)/../functions/__lophius_rule_git.fish
source (status dirname)/../functions/__lophius_rule_dotnet.fish
set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path

function _preview_of
  $argv | string split0 | string match -e -- --preview=
end

set -g LOPHIUS_CAT 'before-cat'
source (status dirname)/../conf.d/lophius.fish

@test "LOPHIUS_CAT set before conf.d survives sourcing" "$LOPHIUS_CAT" = before-cat

set -g LOPHIUS_CAT 'bat --plain'
set -g LOPHIUS_TREE 'eza -T'
set -g LOPHIUS_DIFF_PAGER 'delta --width=$FZF_PREVIEW_COLUMNS'

@test "git ls_file preview uses LOPHIUS_CAT set after conf.d" (
  _preview_of __lophius_git_build_config ls_file true file 'p> '
) = '--preview=bat --plain {}'

@test "git status_file preview uses LOPHIUS_TREE set after conf.d" (
  _preview_of __lophius_git_build_config status_file true file 'p> ' | string match -q -- '*eza -T {-1}*'
) $status -eq 0

@test "git modified_file preview uses LOPHIUS_DIFF_PAGER set after conf.d" (
  _preview_of __lophius_git_build_config modified_file true file 'p> '
) = '--preview=git diff --color=always -- {} | delta --width=$FZF_PREVIEW_COLUMNS'

@test "dotnet csproj preview uses LOPHIUS_CAT set after conf.d" (
  _preview_of __lophius_dotnet_build_config csproj 'p> '
) = '--preview=bat --plain {}'

@test "dotnet solution preview uses LOPHIUS_CAT set after conf.d" (
  _preview_of __lophius_dotnet_build_config solution 'p> '
) = '--preview=bat --plain {}'

set -e LOPHIUS_CAT LOPHIUS_TREE LOPHIUS_DIFF_PAGER
functions -e _preview_of

set -g _conf (status dirname)/../conf.d/lophius.fish
set -l bin (mkdir -p $PWD/tmp; mktemp -d $PWD/tmp/bin.XXXXXX)
function _detect_with -a bin
  set -l saved_path $PATH
  set -e -g LOPHIUS_CAT LOPHIUS_TREE LOPHIUS_DIFF_PAGER
  set -e -U LOPHIUS_CAT LOPHIUS_TREE LOPHIUS_DIFF_PAGER
  set -g PATH $bin
  source $_conf
  set -g PATH $saved_path
  string join ' | ' -- $LOPHIUS_CAT $LOPHIUS_TREE $LOPHIUS_DIFF_PAGER
end

@test "falls back to plain commands when no fancy tool is installed" (
  _detect_with $bin
) = 'cat | tree | cat'

touch $bin/batcat; chmod +x $bin/batcat
@test "uses batcat when bat is installed under the Debian name" (
  _detect_with $bin
) = 'batcat --color=always --plain | tree | cat'

touch $bin/bat $bin/eza $bin/delta; chmod +x $bin/bat $bin/eza $bin/delta
@test "prefers bat, eza and delta when they are installed" (
  _detect_with $bin
) = 'bat --color=always --plain | eza -T --color=always | delta --width=$FZF_PREVIEW_COLUMNS'

rm -r $bin
set -e _conf
set -e LOPHIUS_CAT LOPHIUS_TREE LOPHIUS_DIFF_PAGER
functions -e _detect_with
