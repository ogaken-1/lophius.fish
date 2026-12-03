# __lophius_rule_docker.fish - Docker Completion rules
# See: ../conf.d/lophius.fish ./lophius.fish
#
# Docker completion patterns for containers, images, volumes, and networks

# === Transformers ===
# All docker resources use first column (name/repo:tag)
function __lophius_docker_to_arg
  awk '{ print $1 }'
end

# === Parser ===
# Parse commandline and return completion metadata
# Output format: source_type\tmulti\tprompt
# source_type: container, container_running, image, volume, network
# multi: true or false
# Outputs nothing if no match found
function __lophius_docker_parse_cmdline
  set -l cmd $argv[1]

  # docker exec (running containers only)
  if string match -rq '^docker exec(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container_running false 'Docker Exec> '

  # docker stop/restart/kill (running containers, multi)
  else if string match -rq '^docker (?:stop|restart|kill)(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container_running true 'Docker Container> '

  # docker start (stopped containers, multi) - use all containers
  else if string match -rq '^docker start(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container true 'Docker Start> '

  # docker rm (all containers, multi)
  else if string match -rq '^docker rm(?: .*)? $' -- $cmd
    and not string match -rq '^docker rmi ' -- $cmd
    printf '%s\t%s\t%s\n' container true 'Docker RM> '

  # docker logs (all containers for history)
  else if string match -rq '^docker logs(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container false 'Docker Logs> '

  # docker attach/top/stats (running containers)
  else if string match -rq '^docker (?:attach|top|stats)(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container_running false 'Docker Container> '

  # docker pause/unpause (running containers, multi)
  else if string match -rq '^docker (?:pause|unpause)(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container_running true 'Docker Container> '

  # docker inspect (containers - could also be images, default to container)
  else if string match -rq '^docker inspect(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container true 'Docker Inspect> '

  # docker cp (all containers)
  else if string match -rq '^docker cp(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' container false 'Docker CP> '

  # docker run (images)
  else if string match -rq '^docker run(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' image false 'Docker Run> '

  # docker rmi (images, multi)
  else if string match -rq '^docker rmi(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' image true 'Docker RMI> '

  # docker tag (images)
  else if string match -rq '^docker tag(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' image false 'Docker Tag> '

  # docker push/save/history (images)
  else if string match -rq '^docker (?:push|save|history)(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' image false 'Docker Image> '

  # docker create (images)
  else if string match -rq '^docker create(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' image false 'Docker Create> '

  # docker volume rm (volumes, multi)
  else if string match -rq '^docker volume rm(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' volume true 'Docker Volume RM> '

  # docker volume inspect (volumes, multi)
  else if string match -rq '^docker volume inspect(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' volume true 'Docker Volume> '

  # docker network rm (networks, multi)
  else if string match -rq '^docker network rm(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' network true 'Docker Network RM> '

  # docker network inspect (networks)
  else if string match -rq '^docker network inspect(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' network true 'Docker Network> '

  # docker network connect/disconnect (first arg is network)
  else if string match -rq '^docker network (?:connect|disconnect)(?: .*)? $' -- $cmd
    printf '%s\t%s\t%s\n' network false 'Docker Network> '

  end
end

# === Config Builder ===
# Build fzf configuration for docker completion
# Arguments: source_type multi prompt
# Output: null-separated values: source, transformer, opts...
function __lophius_docker_build_config
  set -l source_type $argv[1]
  set -l multi $argv[2]
  set -l prompt $argv[3]

  set -l source
  set -l transformer __lophius_docker_to_arg
  set -l opts
  set -l bind (__lophius_preview_bind)
  set -l container_opts --no-sort $bind \
    '--preview=docker inspect {1} 2>/dev/null | jq -C ".[0] | {Id, Name, Image, State, Mounts: .Mounts[0:3], Ports: .NetworkSettings.Ports}" 2>/dev/null || docker inspect {1}' \
    --preview-window=right:50%

  switch $source_type
    case container
      set source __lophius_docker_source_container
      set -a opts $container_opts
    case container_running
      set source __lophius_docker_source_container_running
      set -a opts $container_opts
    case image
      set source __lophius_docker_source_image
      set -a opts --no-sort $bind \
        '--preview=docker inspect {1} 2>/dev/null | jq -C ".[0] | {Id, RepoTags, Size, Created, Architecture, Os}" 2>/dev/null || docker inspect {1}' \
        --preview-window=right:50%
    case volume
      set source __lophius_docker_source_volume
      set -a opts $bind \
        '--preview=docker volume inspect {1} 2>/dev/null | jq -C ".[0]" 2>/dev/null || docker volume inspect {1}' \
        --preview-window=right:40%
    case network
      set source __lophius_docker_source_network
      set -a opts $bind \
        '--preview=docker network inspect {1} 2>/dev/null | jq -C ".[0] | {Name, Driver, Scope, IPAM, Containers}" 2>/dev/null || docker network inspect {1}' \
        --preview-window=right:40%
  end

  # Add multi option if needed
  if test "$multi" = true
    set -a opts --multi
  end

  # Add prompt
  set -a opts --prompt=$prompt

  # Output null-separated
  printf '%s\0' $source $transformer $opts
end

function __lophius_rule_docker
  __lophius_run_rule docker docker info
end
