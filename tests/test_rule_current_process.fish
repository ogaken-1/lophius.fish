source (status dirname)/../functions/__lophius_preview_bind.fish
source (status dirname)/../functions/__lophius_current_cmd.fish
source (status dirname)/../functions/__lophius_normalize_cmd.fish
source (status dirname)/../functions/__lophius_run_rule.fish
set -g fish_function_path (path resolve (status dirname)/../functions) $fish_function_path
for rule in git cd kill dotnet docker
  source (status dirname)/../functions/__lophius_rule_$rule.fish
end

function __lophius_run
  set -g _lophius_test_ran 1
end

# $argv[1]: what `commandline` returns, $argv[2]: the current process up to the cursor
function _rule_fires
  set -g _lophius_test_full $argv[1]
  set -g _lophius_test_process $argv[2]
  set -g _lophius_test_ran 0
  function commandline
    switch "$argv"
      case "-pc --tokens-expanded"
        string split -n " " -- $_lophius_test_process
      case -t
      case "*"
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

@test "git rule fires after 'and'" (_rule_fires 'true; and git add ' ' and git add ' __lophius_rule_git) = 1
@test "git rule fires after 'or'" (_rule_fires 'false; or git add ' ' or git add ' __lophius_rule_git) = 1
@test "git rule fires after 'not'" (_rule_fires 'not git add ' 'not git add ' __lophius_rule_git) = 1
@test "git rule fires after '!'" (_rule_fires '! git add ' '! git add ' __lophius_rule_git) = 1
@test "git rule fires after 'time'" (_rule_fires 'time git add ' 'time git add ' __lophius_rule_git) = 1
@test "git rule fires after 'command'" (_rule_fires 'command git add ' 'command git add ' __lophius_rule_git) = 1
@test "git rule fires after 'exec'" (_rule_fires 'exec git add ' 'exec git add ' __lophius_rule_git) = 1
@test "git rule fires after variable assignments" (_rule_fires 'FOO=1 BAR=2 git add ' 'FOO=1 BAR=2 git add ' __lophius_rule_git) = 1
@test "git rule fires after 'env' with assignment" (_rule_fires 'env FOO=1 git add ' 'env FOO=1 git add ' __lophius_rule_git) = 1
@test "cd rule fires after 'builtin'" (_rule_fires 'builtin cd ' 'builtin cd ' __lophius_rule_cd) = 1
@test "kill rule fires after 'sudo'" (_rule_fires 'sudo kill ' 'sudo kill ' __lophius_rule_kill) = 1
@test "kill rule fires after 'sudo' with a flag" (_rule_fires 'sudo -E kill ' 'sudo -E kill ' __lophius_rule_kill) = 1
@test "kill rule fires after 'doas'" (_rule_fires 'doas kill ' 'doas kill ' __lophius_rule_kill) = 1
@test "git rule does not fire for a command merely named like a prefix" (_rule_fires 'sudoedit git add ' 'sudoedit git add ' __lophius_rule_git) = 0

function docker
  return 1
end
@test "docker rule falls through when docker is inaccessible" (_rule_fires 'docker stop ' 'docker stop ' __lophius_rule_docker) = 0
function docker
  return 0
end
@test "docker rule fires when docker is accessible" (_rule_fires 'docker stop ' 'docker stop ' __lophius_rule_docker) = 1
functions -e docker

function __lophius_run
  set -g _lophius_test_ran 1
  return 1
end
@test "matched rule claims Tab even if fzf fails" (
  set -g _lophius_test_process 'git add '
  function commandline
    test "$argv" = "-pc --tokens-expanded"; and string split -n " " -- $_lophius_test_process
  end
  __lophius_rule_git
) $status -eq 0
functions -e commandline

functions -e _rule_fires __lophius_run
set -e _lophius_test_full _lophius_test_process _lophius_test_ran
