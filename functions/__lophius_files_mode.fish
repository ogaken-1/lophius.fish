function __lophius_files_mode
  set -l mode $argv[1]
  test "$FZF_PROMPT" = "$mode> "; and set mode Files
  echo "change-prompt($mode> )+change-preview("(__lophius_files_preview $mode)")+reload("(__lophius_fish_c __lophius_files_source $mode)")"
end
