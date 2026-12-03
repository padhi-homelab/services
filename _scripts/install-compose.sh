#!/usr/bin/env bash

set -Eumo pipefail

[ ! -e "$1" ] || exit 1
[ "$(uname)" = 'Linux' ] || exit 1

OUTPUT="$1"
RUNNER="${RUNNER:-}"
SUDO="${SUDO:-}"

DOCKER="docker"
DOCKER_COMPOSE_VERSION=5.8.1

PODMAN="podman"
PODMAN_COMPOSE_VERSION=1.6.0

if [ -z "$RUNNER" ] ; then
  if command $SUDO $DOCKER version &> /dev/null ; then
    RUNNER="${DOCKER}"
  elif command $SUDO $PODMAN version &> /dev/null ; then
    RUNNER="${PODMAN}"
  else
    echo "Failed to locate: \`$DOCKER\` or \`$PODMAN\`!"
    exit 1
  fi
fi

if [ "${RUNNER}" = "${DOCKER}" ] ; then
  URL="https://github.com/docker/compose/releases/download/v${DOCKER_COMPOSE_VERSION}/docker-compose-linux-$(uname -m)"
elif [ "${RUNNER}" = "${PODMAN}" ] ; then
  URL="https://raw.githubusercontent.com/containers/podman-compose/v${PODMAN_COMPOSE_VERSION}/podman_compose.py"
fi

mkdir -p "$(dirname "$OUTPUT")"
rm -f "$OUTPUT"

wget -qO "$OUTPUT" "$URL"
chmod +x "$OUTPUT"
