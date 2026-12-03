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

# === Common Options
set -g LOPHIUS_COMMON_OPTS \
  --ansi \
  --height='80%' \
  --print0 \
  --no-separator \
  --select-1 \
  --border=rounded \
  --prompt='❯ ' \
  --pointer='▶' \
  --marker='✓'

if [ -z "$LOPHIUS_NO_DEFAULT_BINDING" ]
  bind -M default tab lophius
  bind -M insert tab lophius
end
