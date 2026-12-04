# lophius.fish
#
# Git completion patterns ported from zeno.zsh
# https://github.com/yuki-yano/zeno.zsh
#
# SPDX-License-Identifier: MIT
# See LICENSE file for full license information

# === User Configuration ===
set -q LOPHIUS_CAT; or set -g LOPHIUS_CAT 'cat'
set -q LOPHIUS_TREE; or set -g LOPHIUS_TREE 'tree'
set -q LOPHIUS_DIFF_PAGER; or set -g LOPHIUS_DIFF_PAGER 'cat'

if [ -z "$LOPHIUS_NO_DEFAULT_BINDING" ]
  bind -M default tab lophius
  bind -M insert tab lophius
end
