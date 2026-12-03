function __lophius_current_cmd
  commandline -pc \
    | string trim -l \
    | string replace -r -- '^(?:(?:and|or|not|!|time|builtin|command|exec|doas|sudo|env|\w+=\S*|-\S+)\s+)*' ''
end
