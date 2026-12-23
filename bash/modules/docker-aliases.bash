# shellcheck shell=bash
# =============================================================================
# docker-aliases.bash
#
# SPDX-License-Identifier: MIT
#
# Docker-specific interactive Bash aliases.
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
# =============================================================================

# ---------------------------------------------------------------------------
# Docker availability
# ---------------------------------------------------------------------------

command -v docker >/dev/null 2>&1 || return 0

# ---------------------------------------------------------------------------
# Idempotency
# ---------------------------------------------------------------------------

if [[ -n ${__HETFS_DOCKER_ALIASES_LOADED-} ]]; then
  return 0
fi

__HETFS_DOCKER_ALIASES_LOADED=1

# ---------------------------------------------------------------------------
# Docker CLI
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias d 'docker'
__hetfs_bash_define_alias dver 'docker version'
__hetfs_bash_define_alias dinfo 'docker info'
__hetfs_bash_define_alias dhelp 'docker --help'

# ---------------------------------------------------------------------------
# Containers
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dps 'docker ps'
__hetfs_bash_define_alias dpsa 'docker ps --all'
__hetfs_bash_define_alias dpsq 'docker ps --quiet'
__hetfs_bash_define_alias dpsaq 'docker ps --all --quiet'

__hetfs_bash_define_alias dins 'docker inspect'
__hetfs_bash_define_alias dports 'docker port'
__hetfs_bash_define_alias dtop 'docker top'
__hetfs_bash_define_alias dstats 'docker stats'
__hetfs_bash_define_alias dstatsn 'docker stats --no-stream'

__hetfs_bash_define_alias dcreate 'docker create'
__hetfs_bash_define_alias drun 'docker run'
__hetfs_bash_define_alias druni 'docker run --interactive'
__hetfs_bash_define_alias drunit 'docker run --interactive --tty'
__hetfs_bash_define_alias drunrm 'docker run --rm'
__hetfs_bash_define_alias dstart 'docker start'
__hetfs_bash_define_alias drestart 'docker restart'
__hetfs_bash_define_alias dstop 'docker stop'
__hetfs_bash_define_alias dkill 'docker kill'
__hetfs_bash_define_alias drm 'docker rm'
__hetfs_bash_define_alias drmf 'docker rm --force'
__hetfs_bash_define_alias drename 'docker rename'
__hetfs_bash_define_alias dupdate 'docker update'
__hetfs_bash_define_alias dwait 'docker wait'

__hetfs_bash_define_alias dexec 'docker exec --interactive --tty'
__hetfs_bash_define_alias dexecn 'docker exec'
__hetfs_bash_define_alias dlogs 'docker logs'
__hetfs_bash_define_alias dlogsf 'docker logs --follow'
__hetfs_bash_define_alias dlogst 'docker logs --tail 100'
__hetfs_bash_define_alias dlogsf100 'docker logs --follow --tail 100'

__hetfs_bash_define_alias dcp 'docker cp'
__hetfs_bash_define_alias dcommit 'docker commit'
__hetfs_bash_define_alias dattach 'docker attach'
__hetfs_bash_define_alias dattachn 'docker attach --no-stdin'

# ---------------------------------------------------------------------------
# Images
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dimg 'docker images'
__hetfs_bash_define_alias dimgall 'docker images --all'
__hetfs_bash_define_alias dimgq 'docker images --quiet'
__hetfs_bash_define_alias dinspectimg 'docker image inspect'

__hetfs_bash_define_alias dbuild 'docker build'
__hetfs_bash_define_alias dbuildnc 'docker build --no-cache'
__hetfs_bash_define_alias dbuildx 'docker buildx build'
__hetfs_bash_define_alias dtag 'docker tag'
__hetfs_bash_define_alias dpull 'docker pull'
__hetfs_bash_define_alias dpush 'docker push'
__hetfs_bash_define_alias drmi 'docker rmi'
__hetfs_bash_define_alias drmif 'docker rmi --force'
__hetfs_bash_define_alias dsave 'docker save'
__hetfs_bash_define_alias dload 'docker load'

# ---------------------------------------------------------------------------
# Networks
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dnet 'docker network ls'
__hetfs_bash_define_alias dnetinspect 'docker network inspect'
__hetfs_bash_define_alias dnetcreate 'docker network create'
__hetfs_bash_define_alias dnetconnect 'docker network connect'
__hetfs_bash_define_alias dnetdisconnect 'docker network disconnect'
__hetfs_bash_define_alias dnetrm 'docker network rm'

# ---------------------------------------------------------------------------
# Volumes
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dvol 'docker volume ls'
__hetfs_bash_define_alias dvolinspect 'docker volume inspect'
__hetfs_bash_define_alias dvolcreate 'docker volume create'
__hetfs_bash_define_alias dvolrm 'docker volume rm'

# ---------------------------------------------------------------------------
# Docker Compose
# ---------------------------------------------------------------------------
# Requires the Docker Compose v2 plugin.

__hetfs_bash_define_alias dc 'docker compose'
__hetfs_bash_define_alias dcver 'docker compose version'
__hetfs_bash_define_alias dcps 'docker compose ps'
__hetfs_bash_define_alias dcpsa 'docker compose ps --all'

__hetfs_bash_define_alias dcup 'docker compose up'
__hetfs_bash_define_alias dcupd 'docker compose up --detach'
__hetfs_bash_define_alias dcbuild 'docker compose build'
__hetfs_bash_define_alias dcbuildup 'docker compose up --build'
__hetfs_bash_define_alias dcbuildupd 'docker compose up --build --detach'

__hetfs_bash_define_alias dcdown 'docker compose down'
# Removes Compose-managed volumes. This operation does not prompt separately.
__hetfs_bash_define_alias dcdownv 'docker compose down --volumes'
__hetfs_bash_define_alias dcstop 'docker compose stop'
__hetfs_bash_define_alias dcstart 'docker compose start'
__hetfs_bash_define_alias dcrestart 'docker compose restart'
__hetfs_bash_define_alias dcpull 'docker compose pull'
__hetfs_bash_define_alias dcpush 'docker compose push'

__hetfs_bash_define_alias dclogs 'docker compose logs'
__hetfs_bash_define_alias dclogsf 'docker compose logs --follow'
__hetfs_bash_define_alias dclogst 'docker compose logs --tail 100'
__hetfs_bash_define_alias dclogsf100 'docker compose logs --follow --tail 100'

__hetfs_bash_define_alias dcexec 'docker compose exec'
__hetfs_bash_define_alias dcrun 'docker compose run'
__hetfs_bash_define_alias dcrm 'docker compose rm'
__hetfs_bash_define_alias dcconfig 'docker compose config'
__hetfs_bash_define_alias dcpause 'docker compose pause'
__hetfs_bash_define_alias dcunpause 'docker compose unpause'
__hetfs_bash_define_alias dckill 'docker compose kill'

# ---------------------------------------------------------------------------
# Docker Contexts
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dctx 'docker context ls'
__hetfs_bash_define_alias dctxshow 'docker context show'
__hetfs_bash_define_alias dctxuse 'docker context use'
__hetfs_bash_define_alias dctxinspect 'docker context inspect'
__hetfs_bash_define_alias dctxcreate 'docker context create'
__hetfs_bash_define_alias dctxrm 'docker context rm'

# ---------------------------------------------------------------------------
# Docker System
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dspace 'docker system df'
__hetfs_bash_define_alias dspacev 'docker system df --verbose'
__hetfs_bash_define_alias devents 'docker events'
__hetfs_bash_define_alias dversion 'docker version'
__hetfs_bash_define_alias dlogin 'docker login'
__hetfs_bash_define_alias dlogout 'docker logout'
__hetfs_bash_define_alias dsearch 'docker search'

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------
# Force aliases can remove resources without a confirmation prompt.
# Prune aliases retain Docker's normal confirmation behavior.
# Review the target resources before using cleanup commands.

__hetfs_bash_define_alias dprune-containers 'docker container prune'
__hetfs_bash_define_alias dprune-images 'docker image prune'
__hetfs_bash_define_alias dprune-images-all 'docker image prune --all'
__hetfs_bash_define_alias dprune-networks 'docker network prune'
__hetfs_bash_define_alias dprune-volumes 'docker volume prune'
__hetfs_bash_define_alias dprune-build 'docker builder prune'
__hetfs_bash_define_alias dprune-system 'docker system prune'
__hetfs_bash_define_alias dprune-system-all 'docker system prune --all'

# ---------------------------------------------------------------------------
# Docker Help
# ---------------------------------------------------------------------------

__hetfs_bash_define_alias dcontainer-help 'docker container --help'
__hetfs_bash_define_alias dimage-help 'docker image --help'
__hetfs_bash_define_alias dnetwork-help 'docker network --help'
__hetfs_bash_define_alias dvolume-help 'docker volume --help'
__hetfs_bash_define_alias dcompose-help 'docker compose --help'
