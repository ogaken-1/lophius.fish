source (status dirname)/../functions/__lophius_fzf_default_opts.fish
source (status dirname)/../functions/__lophius_fallback_complete.fish
set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path

function commandline
  contains -- -pc $argv; and echo foo
end
function __lophius_fzf
  true
end
function __lophius_files_complete
  set -g _files_complete_called 1
end
set -g COLUMNS 200

function _dispatch
  set -e _files_complete_called
  function complete
    contains -- '__lophius_files_probe ' $argv
    and printf 'x\n'
    or printf $_real_query
  end
  set -g _real_query $argv[1]
  __lophius_fallback_complete
  set -q _files_complete_called; and echo called; or echo not-called
  functions -e complete
end

@test "plain file listing dispatches to __lophius_files_complete" (_dispatch 'x\n') = called
@test "differing listing stays on the native fallback" (_dispatch 'y\n') = not-called
@test "without fd and find the listing stays native" (PATH= _dispatch 'x\n') = not-called

functions -e __lophius_files_complete
function _mode
  set -lx FZF_PROMPT $argv[1]
  __lophius_files_mode $argv[2] | string replace -r -- 'fish -c "set -p fish_function_path [^;]*; ' 'fish -c "' \
    | string replace -r -- 'change-preview\([^)]*\)\+' ''
end
@test "C-h switches Files to Hidden" (_mode 'Files> ' Hidden) = 'change-prompt(Hidden> )+reload(fish -c "__lophius_files_source Hidden")'
@test "C-h in Hidden returns to Files" (_mode 'Hidden> ' Hidden) = 'change-prompt(Files> )+reload(fish -c "__lophius_files_source Files")'
@test "C-g in Hidden switches to Git" (_mode 'Hidden> ' Git) = 'change-prompt(Git> )+reload(fish -c "__lophius_files_source Git")'
@test "bind commands find this copy of lophius in a fresh fish" (FZF_PROMPT='Files> ' sh -c (__lophius_fish_c __lophius_files_mode Git) | string sub -l 21) = 'change-prompt(Git> )+'
@test "Git mode switches the preview to diff" (FZF_PROMPT='Files> ' __lophius_files_mode Git | string match -q '*change-preview(git ls-files*'; echo $status) = 0
@test "leaving Git mode restores the file preview" (FZF_PROMPT='Git> ' __lophius_files_mode Git | string match -q '*change-preview(test -d*'; echo $status) = 0

set -l orig $PWD
set -l dir (mkdir -p $orig/tmp; mktemp -d $orig/tmp/files.XXXXXX)
mkdir -p $dir/sub $dir/.git
touch $dir/visible $dir/.hidden $dir/sub/inner $dir/.git/config
touch -t 202001010000 $dir/visible
cd $dir
set -l normal (__lophius_files_list | string split0 | sort)
set -l hidden (__lophius_files_list --hidden | string split0 | sort)
set -l recent (__lophius_files_list --recent | string split0)
set -l bin (mktemp -d $orig/tmp/bin.XXXXXX)
ln -s (command -s find) (command -s printf) $bin/
set -l find_normal (PATH=$bin __lophius_files_list | string split0 | sort)
set -l find_hidden (PATH=$bin __lophius_files_list --hidden | string split0 | sort)
set -l find_recent (PATH=$bin __lophius_files_list --recent | string split0)
rm -rf $bin
cd $orig
rm -rf $dir

@test "list shows visible files recursively" (string join , $normal) = sub/,sub/inner,visible
@test "list excludes hidden files" (contains .hidden $normal; echo $status) = 1
@test "hidden list includes hidden files" (contains .hidden $hidden; echo $status) = 0
@test "hidden list excludes .git contents" (string match -q '.git*' -- $hidden; echo $status) = 1
@test "recent list keeps only files changed within 7 days" (string join , $recent) = sub/inner

@test "find list shows visible files recursively" (string join , $find_normal) = sub/,sub/inner,visible
@test "find hidden list includes hidden files and skips .git" (string join , $find_hidden) = .hidden,sub/,sub/inner,visible
@test "find recent list keeps only files changed within 7 days" (string join , $find_recent) = sub/inner

set dir (mktemp -d $orig/tmp/files.XXXXXX)
cd $dir
git init -q .
mkdir sub
printf 'ignored\n' >.gitignore
printf 'x\n' >sub/moved
touch sub/clean sub/modified sub/deleted sub/ignored outside
git add .
git -c user.name=t -c user.email=t@t commit -qm init
printf 'x\n' >>sub/modified
printf 'x\n' >>outside
rm sub/deleted
git mv sub/moved sub/renamed
touch sub/untracked
cd sub
set -l git_changes (__lophius_files_source Git | string split0 | string replace -ra -- '\e\[[0-9;]*m' '' | LC_ALL=C sort)
cd $orig
rm -rf $dir

set dir (mktemp -d $orig/tmp/files.XXXXXX)
cd $dir
git init -q .
printf 'old\n' >tracked
git add tracked
printf 'new\n' >tracked
printf 'fresh\n' >untracked
set -g LOPHIUS_DIFF_PAGER cat
function _git_preview
  sh -c (string replace -a {2..} $argv[1] (__lophius_files_preview Git)) | string replace -ra -- '\e\[[0-9;]*m' ''
end
set -l preview_tracked (_git_preview tracked)
set -l preview_untracked (_git_preview untracked)
cd $orig
rm -rf $dir
functions -e _git_preview
set -e LOPHIUS_DIFF_PAGER

@test "Git lists changes under cwd with their status" (string join , $git_changes) = " D"\t"deleted"," M"\t"modified","??"\t"untracked","R "\t"renamed"
@test "Git preview diffs a modified file" (string match -q -- '+new' $preview_tracked; and string match -q -- '-old' $preview_tracked; echo $status) = 0
@test "Git preview shows an untracked file as added" (string match -q -- '+fresh' $preview_untracked; echo $status) = 0

set dir (mktemp -d $orig/tmp/files.XXXXXX)
cd $dir
git init -q .
touch a b c
git add a b c
git -c user.name=t -c user.email=t@t commit -qm first
printf 'x\n' >>b
touch .h
git add b .h
git -c user.name=t -c user.email=t@t commit -qm second
printf 'x\n' >>c
touch d
set -l git_order (__lophius_files_source Files | string split0 | string replace -rf -- "^\t" "")
set -l git_hidden_order (__lophius_files_source Hidden | string split0 | string replace -rf -- "^\t" "")
cd $orig
rm -rf $dir

@test "in git, working changes come first, then recent commits" (string join , (printf "%s\n" $git_order[1..2] | sort) $git_order[3..]) = c,d,b,a
@test "in git, Hidden also promotes hidden files from recent commits" (string join , $git_hidden_order[3..]) = .h,b,a

set dir (mktemp -d $orig/tmp/files.XXXXXX)
cd $dir
touch -t 202001010000 old
touch new mid
perl -e 'utime time - 60, time - 60, "mid"'
set -l mtime_order (GIT_CEILING_DIRECTORIES=$orig/tmp __lophius_files_source Files | string split0 | string replace -rf -- "^\t" "")
cd $orig
rm -rf $dir

@test "outside git, most recently modified comes first" (string join , $mtime_order) = new,mid,old

set dir (mktemp -d $orig/tmp/files.XXXXXX)
cd $dir
touch a\tb
set -l tab_records (GIT_CEILING_DIRECTORIES=$orig/tmp __lophius_files_source Files | string split0)
set bin (mktemp -d $orig/tmp/bin.XXXXXX)
ln -s (command -s find) (command -s printf) $bin/
set -l tab_records_no_perl (PATH=$bin GIT_CEILING_DIRECTORIES=$orig/tmp __lophius_files_source Files | string split0)
rm -rf $bin
cd $orig
rm -rf $dir

@test "Files keeps a tab in a name after an empty status column" (string escape -- $tab_records) = (string escape -- \ta\tb)
@test "Files without perl keeps the same record shape" (string escape -- $tab_records_no_perl) = (string escape -- \ta\tb)

function __lophius_fzf
  set -g _fzf_argv $argv
end
function __lophius_files_source; end
source (status dirname)/../functions/__lophius_files_complete.fish
__lophius_files_complete
@test "files picker shows the key hints" (string match -- '--header=*' $_fzf_argv) = '--header=C-h: hidden files, C-g: git changes'
@test "files picker previews the entry" (string match -q -- '--preview=*' $_fzf_argv; echo $status) = 0

function __lophius_fzf
  printf '\ta\tb\0 M\tc\0'
end
function commandline
  contains -- -rt $argv; and set -g _inserted $argv[-1]
end
__lophius_files_complete
@test "accepting strips only the status column" "$_inserted" = (string escape -- a\tb)' c '

set -e COLUMNS _real_query _files_complete_called _fzf_argv _inserted
functions -e commandline __lophius_fzf __lophius_files_complete _dispatch complete __lophius_files_source _mode

