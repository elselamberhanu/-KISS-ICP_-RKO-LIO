#!/bin/bash
# Convert the ROS 1 bag to ROS 2, keeping only LiDAR and IMU.
# Usage: bash scripts/convert_data.sh /path/to/corridor.bag
if [ -z "$1" ]; then echo "Give the path to corridor.bag"; exit 1; fi
if [ -e "$HOME/data/corridor" ]; then echo "~/data/corridor already exists, nothing to do"; exit 0; fi
mkdir -p "$HOME/data"
"$HOME/rko_env/bin/rosbags-convert" --src "$1" --dst "$HOME/data/corridor" --include-topic /points_raw /imu_raw
