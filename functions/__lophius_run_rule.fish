# Usage: __lophius_run_rule <name> [guard command...]
# Runs __lophius_<name>_parse_cmdline on the current command. When it matches
# (and the optional guard succeeds), feeds its tab-separated fields to
# __lophius_<name>_build_config, whose NUL-separated output is the argument
# list of __lophius_run.
function __lophius_run_rule
  set -l name $argv[1]
  set -l guard $argv[2..]

  set -l parsed (__lophius_{$name}_parse_cmdline (__lophius_current_cmd))
  test -n "$parsed"; or return 1

  if set -q guard[1]
    $guard >/dev/null 2>&1; or return 1
  end

  __lophius_run (__lophius_{$name}_build_config (string split \t -- $parsed) | string split0)
  return 0
end
