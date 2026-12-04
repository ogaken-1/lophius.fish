function __lophius_is_plain_file_listing
  set -l -- probe (complete -C --escape -- '__lophius_files_probe ')
  test "$argv" = "$probe"
end
