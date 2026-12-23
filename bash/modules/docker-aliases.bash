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

alias d='docker'
alias dver='docker version'
alias dinfo='docker info'
alias dhelp='docker --help'

# ---------------------------------------------------------------------------
# Containers
# ---------------------------------------------------------------------------

alias dps='docker ps'
alias dpsa='docker ps --all'
alias dpsq='docker ps --quiet'
alias dpsaq='docker ps --all --quiet'

alias dins='docker inspect'
alias dports='docker port'
alias dtop='docker top'
alias dstats='docker stats'
alias dstatsn='docker stats --no-stream'

alias dcreate='docker create'
alias drun='docker run'
alias druni='docker run --interactive'
alias drunit='docker run --interactive --tty'
alias drunrm='docker run --rm'
alias dstart='docker start'
alias drestart='docker restart'
alias dstop='docker stop'
alias dkill='docker kill'
alias drm='docker rm'
alias drmf='docker rm --force'
alias drename='docker rename'
alias dupdate='docker update'
alias dwait='docker wait'

alias dexec='docker exec --interactive --tty'
alias dexecn='docker exec'
alias dlogs='docker logs'
alias dlogsf='docker logs --follow'
alias dlogst='docker logs --tail 100'
alias dlogsf100='docker logs --follow --tail 100'

alias dcp='docker cp'
alias dcommit='docker commit'
alias dattach='docker attach'
alias dattachn='docker attach --no-stdin'

# ---------------------------------------------------------------------------
# Images
# ---------------------------------------------------------------------------

alias dimg='docker images'
alias dimgall='docker images --all'
alias dimgq='docker images --quiet'
alias dinspectimg='docker image inspect'

alias dbuild='docker build'
alias dbuildnc='docker build --no-cache'
alias dbuildx='docker buildx build'
alias dtag='docker tag'
alias dpull='docker pull'
alias dpush='docker push'
alias drmi='docker rmi'
alias drmif='docker rmi --force'
alias dsave='docker save'
alias dload='docker load'

# ---------------------------------------------------------------------------
# Networks
# ---------------------------------------------------------------------------

alias dnet='docker network ls'
alias dnetinspect='docker network inspect'
alias dnetcreate='docker network create'
alias dnetconnect='docker network connect'
alias dnetdisconnect='docker network disconnect'
alias dnetrm='docker network rm'

# ---------------------------------------------------------------------------
# Volumes
# ---------------------------------------------------------------------------

alias dvol='docker volume ls'
alias dvolinspect='docker volume inspect'
alias dvolcreate='docker volume create'
alias dvolrm='docker volume rm'

# ---------------------------------------------------------------------------
# Docker Compose
# ---------------------------------------------------------------------------
# Requires the Docker Compose v2 plugin.

alias dc='docker compose'
alias dcver='docker compose version'
alias dcps='docker compose ps'
alias dcpsa='docker compose ps --all'

alias dcup='docker compose up'
alias dcupd='docker compose up --detach'
alias dcbuild='docker compose build'
alias dcbuildup='docker compose up --build'
alias dcbuildupd='docker compose up --build --detach'

alias dcdown='docker compose down'
# Removes Compose-managed volumes. This operation does not prompt separately.
alias dcdownv='docker compose down --volumes'
alias dcstop='docker compose stop'
alias dcstart='docker compose start'
alias dcrestart='docker compose restart'
alias dcpull='docker compose pull'
alias dcpush='docker compose push'

alias dclogs='docker compose logs'
alias dclogsf='docker compose logs --follow'
alias dclogst='docker compose logs --tail 100'
alias dclogsf100='docker compose logs --follow --tail 100'

alias dcexec='docker compose exec'
alias dcrun='docker compose run'
alias dcrm='docker compose rm'
alias dcconfig='docker compose config'
alias dcpause='docker compose pause'
alias dcunpause='docker compose unpause'
alias dckill='docker compose kill'

# ---------------------------------------------------------------------------
# Docker Contexts
# ---------------------------------------------------------------------------

alias dctx='docker context ls'
alias dctxshow='docker context show'
alias dctxuse='docker context use'
alias dctxinspect='docker context inspect'
alias dctxcreate='docker context create'
alias dctxrm='docker context rm'

# ---------------------------------------------------------------------------
# Docker System
# ---------------------------------------------------------------------------

alias dspace='docker system df'
alias dspacev='docker system df --verbose'
alias devents='docker events'
alias dversion='docker version'
alias dlogin='docker login'
alias dlogout='docker logout'
alias dsearch='docker search'

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------
# Force aliases can remove resources without a confirmation prompt.
# Prune aliases retain Docker's normal confirmation behavior.
# Review the target resources before using cleanup commands.

alias dprune-containers='docker container prune'
alias dprune-images='docker image prune'
alias dprune-images-all='docker image prune --all'
alias dprune-networks='docker network prune'
alias dprune-volumes='docker volume prune'
alias dprune-build='docker builder prune'
alias dprune-system='docker system prune'
alias dprune-system-all='docker system prune --all'

# ---------------------------------------------------------------------------
# Docker Help
# ---------------------------------------------------------------------------

alias dcontainer-help='docker container --help'
alias dimage-help='docker image --help'
alias dnetwork-help='docker network --help'
alias dvolume-help='docker volume --help'
alias dcompose-help='docker compose --help'
