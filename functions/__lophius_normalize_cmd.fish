# Usage: __lophius_normalize_cmd <current token> [tokens before it...]
# Strips launcher prefixes and re-escapes each token, so rule regexes see
# "cmd arg1 arg2 <current>" with no quoting and spaces only between tokens.
function __lophius_normalize_cmd
  set -l current $argv[1]
  set -l tokens $argv[2..]

  set -l value_opts
  while set -q tokens[1]
    switch $tokens[1]
      case and or not '!' time builtin command exec
        set value_opts
      case sudo
        set value_opts -C -D -g -h -p -R -r -T -t -U -u \
          --close-from --chdir --group --host --prompt --chroot --role --type \
          --command-timeout --other-user --user
      case doas
        set value_opts -C -u
      case env
        set value_opts -a -C -S -u --argv0 --chdir --split-string --unset
      case '-*'
        contains -- $tokens[1] $value_opts; and set -e tokens[1]
      case '*'
        string match -qr '^\w+=' -- $tokens[1]; or break
    end
    set -e tokens[1]
  end

  string join ' ' -- (string escape --no-quoted -- $tokens) "$current"
end
