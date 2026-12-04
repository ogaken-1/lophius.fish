source (status dirname)/../functions/__lophius_normalize_cmd.fish
source (status dirname)/../functions/__lophius_rule_git.fish

# Arguments mirror __lophius_current_cmd: current token, then the tokens before it.
@test "plain tokens are joined with a trailing space" (__lophius_normalize_cmd '' git add) = 'git add '
@test "current option stub is kept" (__lophius_normalize_cmd - git add) = 'git add -'
@test "no tokens yields an empty command" (__lophius_normalize_cmd '') = ''

@test "spaces inside a quoted token are escaped" (__lophius_normalize_cmd '' git log --grep 'x -- y') = 'git log --grep x\ --\ y '
@test "quoted ' -- ' no longer looks like a pathspec separator" (
  __lophius_git_parse_cmdline (__lophius_normalize_cmd '' git log --grep 'x -- y') | string split -f1 \t
) = branch
@test "quoted option-like text no longer looks like an option" (
  __lophius_git_parse_cmdline (__lophius_normalize_cmd '' git log --grep 'a --author b') | string split -f1 \t
) = branch

@test "fish keywords are stripped" (__lophius_normalize_cmd '' and not time git add) = 'git add '
@test "variable assignments are stripped" (__lophius_normalize_cmd '' FOO=1 BAR=x git add) = 'git add '
@test "sudo flag without value is stripped" (__lophius_normalize_cmd '' sudo -E kill) = 'kill '
@test "sudo -u takes a value" (__lophius_normalize_cmd '' sudo -u root kill) = 'kill '
@test "sudo --user=value is one token" (__lophius_normalize_cmd '' sudo --user=root kill) = 'kill '
@test "sudo --user takes a separate value" (__lophius_normalize_cmd '' sudo --user root git add) = 'git add '
@test "sudo --preserve-env takes no separate value" (__lophius_normalize_cmd '' sudo --preserve-env git add) = 'git add '
@test "doas -u takes a value" (__lophius_normalize_cmd '' doas -u root kill) = 'kill '
@test "env -u takes a value" (__lophius_normalize_cmd '' env -u HOME FOO=1 git add) = 'git add '
@test "env --unset takes a separate value" (__lophius_normalize_cmd '' env --unset HOME git add) = 'git add '
@test "a value option of another launcher does not eat the command" (__lophius_normalize_cmd '' command -u git add) = 'git add '
@test "a word that only starts like a prefix is the command" (__lophius_normalize_cmd '' sudoedit git add) = 'sudoedit git add '
