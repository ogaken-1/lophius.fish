# Precedence (later wins): __lophius_fzf_default_opts < LOPHIUS_COMMON_OPTS
#   < rule options < options lophius depends on
function __lophius_fzf
  set -lx FZF_DEFAULT_OPTS (__lophius_fzf_default_opts)
  set -lx FZF_DEFAULT_OPTS_FILE
  fzf $LOPHIUS_COMMON_OPTS $argv --ansi --print0
end
