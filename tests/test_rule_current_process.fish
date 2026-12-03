for rule in git cd kill dotnet
  source (status dirname)/../functions/__lophius_rule_$rule.fish
end

function __lophius_run
  set -g _lophius_test_ran 1
end

# $argv[1]: what `commandline` returns, $argv[2]: what `commandline -pc` returns
function _rule_fires
  set -g _lophius_test_full $argv[1]
  set -g _lophius_test_process $argv[2]
  set -g _lophius_test_ran 0
  function commandline
    if test "$argv" = -pc
      printf '%s\n' $_lophius_test_process
    else
      printf '%s\n' $_lophius_test_full
    end
  end
  $argv[3] >/dev/null
  functions -e commandline
  echo $_lophius_test_ran
end

@test "git rule fires after a pipe" (_rule_fires 'echo x | git add ' ' git add ' __lophius_rule_git) = 1
@test "git rule fires with cursor before a trailing pipe" (_rule_fires 'git add  | grep x' 'git add ' __lophius_rule_git) = 1
@test "cd rule fires after a pipe" (_rule_fires 'true && cd ' ' cd ' __lophius_rule_cd) = 1
@test "kill rule fires after a pipe" (_rule_fires 'pgrep x | kill ' ' kill ' __lophius_rule_kill) = 1
@test "dotnet rule fires with cursor before a trailing pipe" (_rule_fires 'dotnet run --project  | tee log' 'dotnet run --project ' __lophius_rule_dotnet) = 1
@test "git rule does not fire for an earlier process" (_rule_fires 'git add  | grep ' ' grep ' __lophius_rule_git) = 0

functions -e _rule_fires __lophius_run
set -e _lophius_test_full _lophius_test_process _lophius_test_ran
