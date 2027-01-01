#!/bin/bash
# Checks the workspace without EsaSim: starts the simulator (no window), spawns the example
# rover, runs the example controller towards (2, 1) and says whether the rover arrived.
#
#   ./scripts/check_example.sh
#
# Takes about 20 seconds. It uses ROS domain 77 unless ROS_DOMAIN_ID is set.
ws=$(cd "$(dirname "$0")/.." && pwd)
if [ ! -f "$ws/install/setup.bash" ]; then
  echo "Build the workspace first: colcon build --packages-up-to esasim_ros2_sim" >&2
  exit 1
fi
source "$ws/install/setup.bash"
export ROS_DOMAIN_ID=${ROS_DOMAIN_ID:-77}
urdf="$ws/src/mujoco_ros2_sim/mujoco_ros2_sim_tests/test/urdf/rover.urdf"
log=$(mktemp -d)

# Each in its own process group, so that everything it started stops with it.
stop() { for pid in $nodes $sim; do kill -INT -- "-$pid" 2>/dev/null; done; sleep 2
         for pid in $nodes $sim; do kill -KILL -- "-$pid" 2>/dev/null; done; }
trap stop EXIT

setsid ros2 launch esasim_ros2_sim_bringup sim.launch.py > "$log/simulator.log" 2>&1 &
sim=$!
if ! ros2 run esasim_ros2_sim_bridge spawn_urdf "$urdf" rover --timeout 30; then
  echo "FAILED: the rover was not spawned (see $log/simulator.log)" >&2
  exit 1
fi
setsid ros2 launch esasim_ros2_sim_examples rover_go_to_goal.launch.py goal_x:=2.0 goal_y:=1.0 > "$log/nodes.log" 2>&1 &
nodes=$!

echo "driving to (2, 1) ..."
sleep 12
position=$(timeout 10 ros2 topic echo --once --csv --field pose.position /rover/ground_truth | head -1)
if [ -z "$position" ]; then
  echo "FAILED: no pose on /rover/ground_truth (see $log)" >&2
  exit 1
fi
python3 - "$position" <<'PY'
import math, sys
x, y = [float(v) for v in sys.argv[1].split(',')[:2]]
distance = math.hypot(2.0 - x, 1.0 - y)
print('the rover is at (%.2f, %.2f), %.2f m from the goal' % (x, y, distance))
print('OK' if distance < 0.1 else 'FAILED: it did not arrive')
sys.exit(0 if distance < 0.1 else 1)
PY
