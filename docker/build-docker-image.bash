#!/bin/bash
# Build the container image (ROS 2 Jazzy on Ubuntu 24.04), tagged <user>/ros-jazzy-esasim-sample.
#
#   ./build-docker-image.bash

set -e

file_dir=`dirname $0`

# get parameter from system
user=`id -un`
group=`id -gn`
uid=`id -u`
gid=`id -g`

echo "Building ${user}/ros-jazzy-esasim-sample"

docker build -t ${user}/ros-jazzy-esasim-sample \
    --build-arg USER=esasim \
    --build-arg UID=${uid} \
    --build-arg GROUP=${group} \
    --build-arg GID=${gid} \
    ${file_dir}
