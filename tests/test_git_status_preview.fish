source (status dirname)/../functions/__lophius_preview_bind.fish
source (status dirname)/../functions/__lophius_rule_git.fish
set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path

set -l repo (mktemp -d)
set -l origin $PWD
cd $repo
git init -q
printf 'old\n' > modified.txt
git add modified.txt
printf 'new\n' > modified.txt
printf 'new\n' > staged.txt
git add staged.txt
printf 'hello\n' > untracked.txt
mkdir untracked_dir
touch untracked_dir/x

set -g LOPHIUS_CAT 'echo CAT'
set -g LOPHIUS_TREE 'echo TREE'
set -g LOPHIUS_DIFF_PAGER cat
set -g _preview (__lophius_git_build_config status_file true file 'p> ' | string split0 | string replace -rf -- '^--preview=' '')

function _preview_with
  string replace -a -- '{-1}' $argv[2] $_preview | read -lz cmd
  $argv[1] -c $cmd 2>/dev/null | string replace -ra -- '\e\[[0-9;]*m' '' | string collect
end

for sh in sh fish
  @test "$sh: untracked file is shown with LOPHIUS_CAT" (_preview_with $sh untracked.txt) = 'CAT untracked.txt'
  @test "$sh: untracked directory is shown with LOPHIUS_TREE" (_preview_with $sh untracked_dir/) = 'TREE untracked_dir/'
  @test "$sh: modified file is shown as a diff" (
    _preview_with $sh modified.txt | string match -q -- '*+new*'
  ) $status -eq 0
  @test "$sh: staged file is shown as a cached diff" (
    _preview_with $sh staged.txt | string match -q -- '*+new*'
  ) $status -eq 0
end

set -g LOPHIUS_DIFF_PAGER 'sed s/^/P:/'
set -g _preview (__lophius_git_build_config status_file true file 'p> ' | string split0 | string replace -rf -- '^--preview=' '')
for sh in sh fish
  @test "$sh: LOPHIUS_DIFF_PAGER filters the diff" (
    _preview_with $sh modified.txt | string match -q -- '*P:+new*'
  ) $status -eq 0
  @test "$sh: LOPHIUS_DIFF_PAGER filters the cached diff" (
    _preview_with $sh staged.txt | string match -q -- '*P:+new*'
  ) $status -eq 0
  @test "$sh: untracked file still falls through LOPHIUS_DIFF_PAGER to LOPHIUS_CAT" (_preview_with $sh untracked.txt) = 'CAT untracked.txt'
end
set -g LOPHIUS_DIFF_PAGER cat

set -g LOPHIUS_TREE false
set -g _preview (__lophius_git_build_config status_file true file 'p> ' | string split0 | string replace -rf -- '^--preview=' '')
for sh in sh fish
  @test "$sh: untracked directory is listed when LOPHIUS_TREE fails" (_preview_with $sh untracked_dir/) = x
end

cd $origin
rm -rf $repo
set -e LOPHIUS_CAT LOPHIUS_TREE LOPHIUS_DIFF_PAGER _preview
functions -e _preview_with
