# RKO-LIO on the Leg-KILO corridor sequence

Odometry assignment, combination 2 (KISS-ICP and RKO-LIO). RKO-LIO (LiDAR + IMU) is run
on a quadruped corridor recording and compared with ground truth.

## Folders
- `config/`: sensor extrinsics (`go1.yaml`) and the configuration saved by the main run
- `scripts/`: conversion, run and evaluation scripts (they wrap the commands used for the work)
- `results/`: trajectory, ground truth, error tables and plots

## 1. Requirements
Ubuntu 24.04 (WSL2 works) with ROS 2 Jazzy. Used here: `ros-jazzy-rko-lio` 0.4.2
(commit `4b46678ecc0fcbd7d651faa833c064e8d27c9c4e`, 2026-09-29). apt may now give a newer version.

    sudo apt update && sudo apt install -y git ros-jazzy-rko-lio python3.12-venv
    python3 -m venv ~/rko_env
    ~/rko_env/bin/pip install rosbags evo

## 2. Get this repository
    git clone https://github.com/elselamberhanu/-KISS-ICP_-RKO-LIO.git ~/odom_repo
    cd ~/odom_repo

All commands below are run from `~/odom_repo`.

## 3. Data
From https://github.com/ouguangjun/legkilo-dataset open the Drive link and download
`corridor.bag` (3 GB) and `corridor_tum.txt` (G. Ou et al., CC BY 4.0).
`results/gt.tum` is a copy of `corridor_tum.txt`.

    bash scripts/convert_data.sh /path/to/corridor.bag

## 4. Run and evaluate
    bash scripts/run_odometry.sh
    bash scripts/evaluate.sh ~/data/results/rko_lio_run_0/rko_lio_run_tum_0.txt

RViz opens during the run; close it (or press Ctrl+C) when the path stops growing.
The run number in the path goes up with each run.

Main result: ATE RMSE 0.207 m, mean RPE 0.143 m per 10 m (1.43%).

