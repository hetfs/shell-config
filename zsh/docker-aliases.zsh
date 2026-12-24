# HETFS Shell Config — Docker aliases.
# SPDX-License-Identifier: MIT
#
# Docker-specific interactive Zsh aliases.
#
# Requirements:
#   - Docker CLI
#   - Docker Compose v2 for Compose aliases
#
# Notes:
#   - This module only defines aliases.
#   - It does not install Docker or modify Docker configuration.
#   - Compose aliases require the Docker Compose v2 plugin.
#   - Force and volume-removal aliases can delete resources without
#     an additional confirmation prompt.
#   - Docker prune commands retain Docker's normal confirmation behavior.

# ---------------------------------------------------------------------------
# Docker availability
# ---------------------------------------------------------------------------

(( $+commands[docker] )) || return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

(( ${+_HETFS_DOCKER_ALIASES_LOADED} )) && return 0

# ---------------------------------------------------------------------------
# Configuration precedence
# ---------------------------------------------------------------------------
#
# user (default):
#   Preserve existing user aliases and functions.
#
# hetfs:
#   HETFS definitions take precedence over conflicting aliases and functions.
#
# Invalid values:
#   Warn and fall back to user precedence.
#
# External executables do not participate in ownership decisions.

() {
  local precedence="${HETFS_CONFIG_PRECEDENCE:-user}"
  local name
  local definition

  case "$precedence" in
    user|hetfs)
      ;;
    *)
      print -u2 -- \
        "HETFS Zsh: invalid HETFS_CONFIG_PRECEDENCE '${precedence}'; using 'user'."
      precedence=user
      ;;
  esac

  # -------------------------------------------------------------------------
  # Docker alias definitions
  # -------------------------------------------------------------------------
  #
  # Keep this collection aligned with bash/modules/docker-aliases.bash.
  #
  # The associative array keeps definitions local to this module and avoids
  # introducing a global helper function.

  local -A docker_aliases=(
    # Docker CLI
    d 'docker'
    dver 'docker version'
    dinfo 'docker info'
    dhelp 'docker --help'

    # Containers
    dps 'docker ps'
    dpsa 'docker ps --all'
    dpsq 'docker ps --quiet'
    dpsaq 'docker ps --all --quiet'

    dins 'docker inspect'
    dports 'docker port'
    dtop 'docker top'
    dstats 'docker stats'
    dstatsn 'docker stats --no-stream'

    dcreate 'docker create'
    drun 'docker run'
    druni 'docker run --interactive'
    drunit 'docker run --interactive --tty'
    drunrm 'docker run --rm'
    dstart 'docker start'
    drestart 'docker restart'
    dstop 'docker stop'
    dkill 'docker kill'
    drm 'docker rm'
    drmf 'docker rm --force'
    drename 'docker rename'
    dupdate 'docker update'
    dwait 'docker wait'

    dexec 'docker exec --interactive --tty'
    dexecn 'docker exec'
    dlogs 'docker logs'
    dlogsf 'docker logs --follow'
    dlogst 'docker logs --tail 100'
    dlogsf100 'docker logs --follow --tail 100'

    dcp 'docker cp'
    dcommit 'docker commit'
    dattach 'docker attach'
    dattachn 'docker attach --no-stdin'

    # Images
    dimg 'docker images'
    dimgall 'docker images --all'
    dimgq 'docker images --quiet'
    dinspectimg 'docker image inspect'

    dbuild 'docker build'
    dbuildnc 'docker build --no-cache'
    dbuildx 'docker buildx build'
    dtag 'docker tag'
    dpull 'docker pull'
    dpush 'docker push'
    drmi 'docker rmi'
    drmif 'docker rmi --force'
    dsave 'docker save'
    dload 'docker load'

    # Networks
    dnet 'docker network ls'
    dnetinspect 'docker network inspect'
    dnetcreate 'docker network create'
    dnetconnect 'docker network connect'
    dnetdisconnect 'docker network disconnect'
    dnetrm 'docker network rm'

    # Volumes
    dvol 'docker volume ls'
    dvolinspect 'docker volume inspect'
    dvolcreate 'docker volume create'
    dvolrm 'docker volume rm'

    # Docker Compose
    dc 'docker compose'
    dcver 'docker compose version'
    dcps 'docker compose ps'
    dcpsa 'docker compose ps --all'

    dcup 'docker compose up'
    dcupd 'docker compose up --detach'
    dcbuild 'docker compose build'
    dcbuildup 'docker compose up --build'
    dcbuildupd 'docker compose up --build --detach'

    dcdown 'docker compose down'
    dcdownv 'docker compose down --volumes'
    dcstop 'docker compose stop'
    dcstart 'docker compose start'
    dcrestart 'docker compose restart'
    dcpull 'docker compose pull'
    dcpush 'docker compose push'

    dclogs 'docker compose logs'
    dclogsf 'docker compose logs --follow'
    dclogst 'docker compose logs --tail 100'
    dclogsf100 'docker compose logs --follow --tail 100'

    dcexec 'docker compose exec'
    dcrun 'docker compose run'
    dcrm 'docker compose rm'
    dcconfig 'docker compose config'
    dcpause 'docker compose pause'
    dcunpause 'docker compose unpause'
    dckill 'docker compose kill'

    # Docker Contexts
    dctx 'docker context ls'
    dctxshow 'docker context show'
    dctxuse 'docker context use'
    dctxinspect 'docker context inspect'
    dctxcreate 'docker context create'
    dctxrm 'docker context rm'

    # Docker System
    dspace 'docker system df'
    dspacev 'docker system df --verbose'
    devents 'docker events'
    dversion 'docker version'
    dlogin 'docker login'
    dlogout 'docker logout'
    dsearch 'docker search'

    # Cleanup
    dprune-containers 'docker container prune'
    dprune-images 'docker image prune'
    dprune-images-all 'docker image prune --all'
    dprune-networks 'docker network prune'
    dprune-volumes 'docker volume prune'
    dprune-build 'docker builder prune'
    dprune-system 'docker system prune'
    dprune-system-all 'docker system prune --all'

    # Docker Help
    dcontainer-help 'docker container --help'
    dimage-help 'docker image --help'
    dnetwork-help 'docker network --help'
    dvolume-help 'docker volume --help'
    dcompose-help 'docker compose --help'
  )

  # -------------------------------------------------------------------------
  # Apply ownership policy
  # -------------------------------------------------------------------------

  for name in ${(k)docker_aliases}; do
    definition="${docker_aliases[$name]}"

    if [[ "$precedence" == hetfs ]]; then
      if (( ${+aliases[$name]} )); then
        unalias "$name"
      fi

      if (( ${+functions[$name]} )); then
        unfunction "$name"
      fi
    fi

    if (( ! ${+aliases[$name]} && ! ${+functions[$name]} )); then
      alias "${name}=${definition}"
    fi
  done

  # -------------------------------------------------------------------------
  # Completion marker
  # -------------------------------------------------------------------------
  #
  # Set only after all definitions have been processed.

  typeset -g _HETFS_DOCKER_ALIASES_LOADED=1
}
