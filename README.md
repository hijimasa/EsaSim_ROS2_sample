# EsaSim_ROS2_sample
English | [日本語](README-ja.md)

## Overview
![A rover driving to a goal, replayed after the run](doc/replay.jpg)

A sample workspace for [esasim_ros2_sim](https://github.com/hijimasa/esasim_ros2_sim), which
runs a ROS 2 simulation from an [EsaSim](https://esacode.com) flow and judges what your nodes
did. It holds everything the example needs, at the versions it was checked with, and a Docker
image to build and run it in.

The example drives a rover to a goal in five scenarios (different goals and start poses) in
[mujoco_ros2_sim](https://github.com/hijimasa/mujoco_ros2_sim), then gives a pass or fail
per scenario, a rosbag, a 3D replay and a video.

## Requirements
- Docker, on a machine with a network connection at build time (the MuJoCo release and other
  sources are downloaded). Without Docker: Ubuntu 24.04 with ROS 2 Jazzy.
- An [EsaSim](https://esacode.com) account with a workspace and a project.

## Installation
1. Clone this repository with its submodules:
```
git clone --recursive https://github.com/hijimasa/EsaSim_ROS2_sample.git
```
In an existing clone, run `git submodule update --init --recursive`.

2. Build the Docker image.
```
cd EsaSim_ROS2_sample/docker
./build-docker-image.bash
```

3. Run the Docker container (its name is `ros-jazzy-esasim-sample`). `ros2_ws` of this
   repository is `~/ros2_ws` in the container.
```
./run-docker-container.bash
```

4. In the container, build the ROS 2 packages.
```
colcon build --packages-up-to esasim_ros2_sim
source install/setup.bash
```

5. Check the build. This starts the simulator without its window, spawns the rover, runs the
   example controller and says whether the rover arrived. It does not use EsaSim.
```
./scripts/check_example.sh
```
```
spawned rover
driving to (2, 1) ...
the rover is at (1.96, 0.98), 0.05 m from the goal
OK
```

Without Docker, `ros2_ws` builds as it is on a host with ROS 2 Jazzy; the apt packages it
needs are listed in [docker/dockerfile](docker/dockerfile). Use it as `~/ros2_ws`, or change
the blocks' "Setup file" setting to where it is.

## Connecting to EsaSim
1. **Start a worker in the container.** In the EsaSim dashboard, Computing > My computing >
   Add a machine gives a pairing code. In the container:
```
./scripts/start_worker.sh <CODE>
```
   The first time, this downloads the worker program into `~/esasim` (the `worker/` folder of
   this repository, so it stays when the container is removed) and pairs it. It then runs
   the worker until Ctrl+C. Afterwards, start it without the code. Do not use the install
   line the dashboard shows: it sets up a systemd service, which a container does not have.

2. **Add the blocks to your workspace.** They are in
   `ros2_ws/src/esasim_ros2_sim/blocks/`: one folder per block, with its definition
   (`block.json`) and its code. See
   [Setting up EsaSim](https://github.com/hijimasa/esasim_ros2_sim#setting-up-esasim).

3. **Add the robot to the project's assets** as `robots/rover.urdf`. The file is
   `ros2_ws/src/mujoco_ros2_sim/mujoco_ros2_sim_tests/test/urdf/rover.urdf`.

4. **Make the flow** from `ros2_ws/src/esasim_ros2_sim/flows/rover-drive-to-goal.json`.

Steps 2 to 4 can be left to an AI assistant that is connected to EsaSim's
[MCP server](https://esacode.com/docs/mcp) and can read this repository. For example:

> In my EsaSim project, make the blocks of ros2_ws/src/esasim_ros2_sim/blocks (block.json
> and the code of each), put rover.urdf in the project's assets as robots/rover.urdf, and
> make the flow of ros2_ws/src/esasim_ros2_sim/flows/rover-drive-to-goal.json.

## Usage
Run the flow from EsaSim. The worker in the container takes it; five scenarios of 25 seconds
of simulation take a few minutes with the replay and the videos.

| Where | What you get |
|---|---|
| Summary, Scenarios | Pass or fail and the numbers of each scenario. `far` does not pass: it arrives after the time limit of 15 seconds |
| Time to goal, Paths | Charts of the same results |
| Replay (3D) | The drive of each scenario in the 3D view, with its pass or fail |
| Replay (video) | A video per scenario |
| The result files | `<scenario>.jsonl` (joint states and pose), a rosbag per scenario, `results.csv`, `metrics.json` |

To evaluate your own nodes, put their packages in `ros2_ws/src`, build, and change the
"Launch" setting of the ROS 2 simulation block. The settings, the scenarios and what a run
does are described in the
[README of esasim_ros2_sim](https://github.com/hijimasa/esasim_ros2_sim#evaluating-your-own-nodes).

## What is inside
| Path | What it is |
|---|---|
| `ros2_ws/src/esasim_ros2_sim` | The blocks, their tools and the example nodes (submodule) |
| `ros2_ws/src/mujoco_ros2_sim` | The simulator (submodule) |
| `ros2_ws/src/simulation_interfaces` | simulation_interfaces 2.1.0 (submodule) |
| `ros2_ws/src/simulation_ros2_utils` | Needed by the simulator (submodule) |
| `ros2_ws/scripts/check_example.sh` | Checks the build without EsaSim |
| `ros2_ws/scripts/start_worker.sh` | Gets, pairs and runs the EsaSim worker in the container |
| `docker/` | The image and the scripts that build and run it |
| `worker/` | The EsaSim worker and its pairing (not in the repository) |

## License
Apache-2.0. The submodules have their own licences.
