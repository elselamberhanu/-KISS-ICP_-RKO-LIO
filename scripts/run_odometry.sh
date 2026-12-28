#!/bin/bash
# Run RKO-LIO on the converted corridor bag.
# Usage: bash scripts/run_odometry.sh [config file] [output folder] [rviz true|false]
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="${1:-$REPO/config/go1.yaml}"
OUT="${2:-$HOME/data/results}"
RVIZ="${3:-true}"
source /opt/ros/jazzy/setup.bash
ros2 launch rko_lio odometry.launch.py mode:=offline bag_path:="$HOME/data/corridor" \
  autodetect:=false lidar_topic:=/points_raw imu_topic:=/imu_raw base_frame:=base_link \
  config_file:="$CONFIG" rviz:="$RVIZ" dump_results:=true results_dir:="$OUT"
