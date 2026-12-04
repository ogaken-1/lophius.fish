function __lophius_files_list
  argparse hidden recent -- $argv; or return

  if command -q fd
    set -l opts
    set -q _flag_hidden; and set -a opts --hidden
    set -q _flag_recent; and set -a opts --type f --changed-within 7d
    fd --strip-cwd-prefix --exclude .git --print0 $opts
    return
  end

  set -l pattern '.*'
  set -q _flag_hidden; and set pattern .git
  set -l select -type d -exec printf '%s/\0' {} + -o -print0
  set -q _flag_recent; and set select -type f -mtime -7 -print0
  # -exec printf instead of GNU -printf, so BSD find works too
  find . -mindepth 1 -name $pattern -prune -o $select \
    | string split0 | string replace -r -- '^\./' '' | string join0
end
