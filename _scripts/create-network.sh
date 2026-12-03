#!/usr/bin/env bash

set -Eumo pipefail

SELF_DIR="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source "$SELF_DIR/colors.sh"

NAME=$1

RUNNER="${RUNNER:-}"
SUDO="${SUDO:-}"

DOCKER="docker"
PODMAN="podman"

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

NETWORK_FLAGS=''
if [ "${RUNNER}" = "${DOCKER}" ] ; then
  NETWORK_FLAGS="--attachable"
fi

if ! $SUDO $RUNNER network inspect $NAME &> /dev/null; then
  echo -n "[~] Creating external $RUNNER network '${_bold_}$NAME${_normal_}': "
  $SUDO $RUNNER network create $NETWORK_FLAGS $NAME
fi
