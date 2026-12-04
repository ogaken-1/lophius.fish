# lophius.fish
#
# Git completion patterns ported from zeno.zsh
# https://github.com/yuki-yano/zeno.zsh
#
# SPDX-License-Identifier: MIT
# See LICENSE file for full license information

# === User Configuration ===
function __lophius_set_first_available -a var
  set -q $var; and return
  for candidate in $argv[2..-2]
    if command -q (string split -f1 ' ' -- $candidate)
      set -g $var $candidate
      return
    end
  end
  set -g $var $argv[-1]
end
__lophius_set_first_available LOPHIUS_CAT 'bat --color=always --plain' 'batcat --color=always --plain' cat
__lophius_set_first_available LOPHIUS_TREE 'eza -T --color=always' tree
__lophius_set_first_available LOPHIUS_DIFF_PAGER 'delta --width=$FZF_PREVIEW_COLUMNS' cat
functions -e __lophius_set_first_available

if [ -z "$LOPHIUS_NO_DEFAULT_BINDING" ]
  bind -M default tab lophius
  bind -M insert tab lophius
end
