#!/bin/bash
set -e

export HOST_UID=$(id -u)
export HOST_GID=$(id -g)

echo "Running with UID=$HOST_UID GID=$HOST_GID"

docker compose "$@"
