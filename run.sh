#!/bin/bash
set -e

export HOST_UID=$(id -u)
export HOST_GID=$(id -g)

echo "Running with UID=$HOST_UID GID=$HOST_GID"

# 拦截 run 子命令：先以 root 更新 skills CLI，再降权执行用户命令
if [ "$1" = "run" ]; then
  shift
  opts=()
  cmd=()
  found=false
  for arg in "$@"; do
    if $found; then
      cmd+=("$arg")
    elif [ "$arg" = "skills-manager" ]; then
      found=true
    else
      opts+=("$arg")
    fi
  done

  if [ ${#cmd[@]} -eq 0 ]; then
    exec docker compose run "${opts[@]}" --user root skills-manager \
      sh -c "npm install -g skills --cache /tmp/npm-cache 2>/dev/null; setpriv --reuid=$HOST_UID --regid=$HOST_GID --clear-groups sh -i"
  else
    printf -v cmd_str '%q ' "${cmd[@]}"
    exec docker compose run "${opts[@]}" --user root skills-manager \
      sh -c "npm install -g skills --cache /tmp/npm-cache 2>/dev/null; exec setpriv --reuid=$HOST_UID --regid=$HOST_GID --clear-groups $cmd_str"
  fi
fi

docker compose "$@"
