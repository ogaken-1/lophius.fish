function __lophius_current_cmd
  set -l tokenize --tokens-expanded
  string match -q -- '3.*' $version
  and set tokenize --tokenize
  __lophius_normalize_cmd "$(commandline -t)" (commandline -pc $tokenize)
end
