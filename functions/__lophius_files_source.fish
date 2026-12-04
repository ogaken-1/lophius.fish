function __lophius_files_source
  set -l mode $argv[1]
  if test "$mode" = Git
    # -z keeps odd names intact but makes paths repo-relative, and puts a
    # rename's source in its own record.
    set -l prefix_len (string length -- (git rev-parse --show-prefix 2>/dev/null))
    set -l skip_next
    for record in (git -c color.status=always status --short -uall -z -- . 2>/dev/null | string split0)
      if set -q skip_next[1]
        set -e skip_next
        continue
      end
      string match -rq -- '^(?<xy>(?:\e\[[0-9;]*m)*.(?:\e\[[0-9;]*m)*.(?:\e\[[0-9;]*m)*) (?<file>.*)$' $record; or continue
      string match -q -- '[RC]*' (string replace -ra -- '\e\[[0-9;]*m' '' $xy); and set skip_next 1
      printf '%s\t%s\0' $xy (string sub -s (math $prefix_len + 1) -- $file)
    end
    return
  end

  set -l hidden
  test "$mode" = Hidden; and set hidden --hidden
  if not command -q perl
    __lophius_files_list $hidden | string split0 | string replace -r -- "^" \t | string join0
    return
  end

  set -l recent
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1
    set recent (
      begin
        git ls-files -z --modified --others --exclude-standard
        git log -z --name-only --format= -n 100 --relative
      end 2>/dev/null | string split0 | path filter -f)
    test -z "$hidden"; and set recent (string match -rv -- '(^|/)\.' $recent)
  else
    set recent (__lophius_files_list $hidden --recent \
      | perl -0ne 'chomp; push @f, [(stat)[9] // 0, $_]; END { print map { "$$_[1]\0" } sort { $$b[0] <=> $$a[0] } @f }' \
      | string split0)
  end

  begin
    string join0 -- $recent
    __lophius_files_list $hidden
  end | perl -0ne '
    BEGIN { $| = 1 }
    chomp;
    print "\t$_\0" unless $s{$_}++;'
end
