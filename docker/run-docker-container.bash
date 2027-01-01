#!/bin/bash
# Start the container (its name is ros-jazzy-esasim-sample).
#
#   ./run-docker-container.bash
#
# ros2_ws of this repository is ~/ros2_ws in the container, and worker/ is ~/esasim:
# the EsaSim worker and its pairing stay in worker/ when the container is removed.

file_dir=$(cd "$(dirname "$0")" && pwd)
user=`id -un`
mkdir -p ${file_dir}/../worker

# The simulator's window (gui:=true) needs the host's X server; without one, leave it out.
if [ -n "$DISPLAY" ]; then
  xhost +local:root >/dev/null 2>&1
  X_OPT="-v /tmp/.X11-unix:/tmp/.X11-unix:rw -e DISPLAY=$DISPLAY -e QT_X11_NO_MITSHM=1"
fi

if type nvidia-container-runtime >/dev/null 2>&1; then
  GPU_OPT="--gpus all"
fi

docker run -it --rm \
  --net=host \
  --ipc=host \
  ${GPU_OPT} \
  ${X_OPT} \
  -v ${file_dir}/../ros2_ws:/home/esasim/ros2_ws \
  -v ${file_dir}/../worker:/home/esasim/esasim \
  --name "ros-jazzy-esasim-sample" ${user}/ros-jazzy-esasim-sample
