# Precedence (later wins), following fzf's own shell integration:
# lophius defaults < FZF_DEFAULT_OPTS_FILE < FZF_DEFAULT_OPTS
function __lophius_fzf_default_opts
  string join ' ' -- \
    "--height=80% --no-separator --select-1 --border=rounded --prompt='❯ ' --pointer='▶' --marker='✓'" \
    (test -r "$FZF_DEFAULT_OPTS_FILE"; and string join -- ' ' <$FZF_DEFAULT_OPTS_FILE) \
    $FZF_DEFAULT_OPTS
end
