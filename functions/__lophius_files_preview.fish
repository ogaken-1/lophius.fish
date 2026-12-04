function __lophius_files_preview
  switch $argv[1]
    case Git
      echo 'git ls-files --error-unmatch -- {-1} >/dev/null 2>&1 && git diff --color=always -- {-1} || git diff --no-index --color=always -- /dev/null {-1}'
    case '*'
      echo "test -d {2..} && $LOPHIUS_TREE {2..} 2>/dev/null || ls -A {2..}/ 2>/dev/null || $LOPHIUS_CAT {2..}"
  end
end
