function __lophius_files_complete
  set -l -- result (__lophius_files_source Files \
    | __lophius_fzf --multi --read0 --prompt='Files> ' \
        (__lophius_preview_bind) \
        "--bind=ctrl-h:transform("(__lophius_fish_c __lophius_files_mode Hidden)")" \
        "--bind=ctrl-g:transform("(__lophius_fish_c __lophius_files_mode Git)")" \
        '--header=C-h: hidden files, C-g: git changes' \
        --preview=(__lophius_files_preview Files) --delimiter=\t --tabstop=3 \
    | string split0)
  set -- result (string replace -r -- '^[^\t]*\t' '' $result)

  if test -n "$result"
    set -l -- tail ' '
    test (count $result) -eq 1
    and string match -q -- '*/' "$result"
    and set -- tail ''

    commandline -rt -- (string join -- ' ' (string escape -- $result))$tail
  end

  commandline -f repaint
end
