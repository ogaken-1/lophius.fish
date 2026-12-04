# The fish started by a bind loads the user's config, whose fish_function_path
# may lack this copy of lophius or hold another one, so this copy goes first.
function __lophius_fish_c
  set -l dir (path dirname (functions --details (status function)))
  printf 'fish -c "set -p fish_function_path %s; %s"' (string escape -- $dir) "$argv"
end
