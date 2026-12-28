# RKO-LIO on the Leg-KILO corridor sequence

Odometry assignment, combination 2: KISS-ICP (LiDAR) and RKO-LIO (LiDAR + IMU).

This repository reproduces the replication of RKO-LIO: its released ROS 2 package is run on a
corridor recording from a quadruped robot, and the estimated trajectory is compared with the
dataset's ground truth.

## Results

| Error (translation) | Mean | Median | RMSE | Max |
|---|---|---|---|---|
| ATE (m) | 0.189 | 0.172 | 0.207 | 0.456 |
| RPE per 10 m (m) | 0.143 | 0.131 | 0.161 | 0.566 |

The paper reports 0.22 m ATE and 1.51% RPE for this sequence (Table III). The mean RPE here is
1.43% of 10 m. The paper's RPE uses several segment lengths, so the two RPE values are not
computed identically.

![Estimated trajectory and ground truth](results/traj_trajectories.png)

## Repository layout

| Path | Contents |
|---|---|
| `config/go1.yaml` | LiDAR and IMU extrinsics used for the run |
| `config/resolved_config.yaml` | Full configuration saved by RKO-LIO |
| `scripts/convert_data.sh` | Converts the ROS 1 bag to ROS 2 |
| `scripts/run_odometry.sh` | Runs RKO-LIO and saves the trajectory |
| `scripts/evaluate.sh` | Prints ATE and RPE and draws the plots |
| `results/rko_lio_run_tum_1.txt` | Estimated trajectory (TUM format: time, position, quaternion) |
| `results/gt.tum` | Ground truth (copy of `corridor_tum.txt`) |
| `results/ate.txt`, `results/rpe.txt` | Error statistics |
| `results/ate_*.png` | ATE over time (`raw`) and on the path (`map`) |
| `results/rpe_gt_*.png` | RPE over time and on the path |
| `results/traj_*.png` | Path, position (`xyz`), rotation (`rpy`) and speed |

The scripts were written after the main run and wrap the commands that were used.

## Environment used

| Item | Value |
|---|---|
| CPU | Intel Core i5-7200U, 2 cores, 4 threads |
| GPU | Intel HD Graphics 620 |
| Memory | about 7.88 GB host, about 3.8 GB in WSL2 |
| System | Windows 11, WSL2, Ubuntu 24.04.5, ROS 2 Jazzy |
| Code | [RKO-LIO](https://github.com/PRBonn/rko_lio), package `ros-jazzy-rko-lio` 0.4.2 |
| Commit | `4b46678ecc0fcbd7d651faa833c064e8d27c9c4e` (2026-09-29) |

## Step 1: Install

ROS 2 Jazzy must already be installed.

```bash
sudo apt update
sudo apt install -y git ros-jazzy-rko-lio python3.12-venv python3-pip
python3 -m venv ~/rko_env
~/rko_env/bin/pip install rosbags evo
```

Check: `source /opt/ros/jazzy/setup.bash && ros2 pkg list | grep rko` prints `rko_lio`.
apt may now install a newer version than the one used here.

## Step 2: Get this repository

```bash
git clone https://github.com/elselamberhanu/-KISS-ICP_-RKO-LIO.git ~/odom_repo
cd ~/odom_repo
```

Run all the following commands from `~/odom_repo`.

## Step 3: Download the data

Open the Drive link on the [Leg-KILO dataset page](https://github.com/ouguangjun/legkilo-dataset)
and download `corridor.bag` (3 GB). The ground truth is already in `results/gt.tum`
(originally `corridor_tum.txt`). Dataset by G. Ou et al., CC BY 4.0.

The sequence lasts 445 s and was recorded with a Velodyne VLP-16 and the robot's IMU.

## Step 4: Convert the bag

```bash
bash scripts/convert_data.sh /path/to/corridor.bag
```

In WSL, a file in `D:\Downloads` is `/mnt/d/Downloads/corridor.bag`. The conversion keeps
`/points_raw` and `/imu_raw` and writes to `~/data/corridor`. It prints nothing while working
and can take many minutes. Do not press Ctrl+C. Check: `ls ~/data/corridor` shows a `.db3`
file and `metadata.yaml`.

## Step 5: Run RKO-LIO

```bash
bash scripts/run_odometry.sh
```

RViz shows the local map, the current scan and the odometry. To keep the whole path visible,
set **Keep** under Odometry to 0. When the path stops growing, close RViz or press Ctrl+C.

The trajectory is saved under `~/data/results/rko_lio_run_N/`, where `N` goes up with each run.

## Step 6: Evaluate

```bash
bash scripts/evaluate.sh ~/data/results/rko_lio_run_0/rko_lio_run_tum_0.txt
```

Replace `0` with your run number. Plots are written to `~/data/eval_new`.

- ATE: position error after SE(3) Umeyama alignment of the two trajectories.
- RPE: translation error over 10 m of ground-truth distance, using all pairs.
- Poses are matched if their timestamps differ by at most 0.05 s.

## Parameters changed from default

- LiDAR-to-base extrinsic: translation (0.05, 0, -0.09) m, no rotation (from the dataset's `go1.yaml`).
- IMU-to-base extrinsic: identity.
- Launch settings: `mode:=offline`, `autodetect:=false`, `lidar_topic:=/points_raw`,
  `imu_topic:=/imu_raw`, `base_frame:=base_link`, `rviz:=true`, `dump_results:=true`, and the
  data, configuration and result paths.

The odometry algorithm parameters were not changed.

## Troubleshooting

| Problem | What to do |
|---|---|
| RViz: `could not connect to display` (WSL) | Run `export DISPLAY=:0 WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir`, or restart WSL with `wsl --shutdown` |
| Virtual environment cannot be created | Install `python3.12-venv` |
| `metadata.yaml` missing after conversion | The conversion was interrupted: delete `~/data/corridor` and run it again |
| RPE looks different | Keep `--pairs_from_reference`: the estimated path (413.6 m) is much longer than the true one (288.5 m) |
| Red status on the deskewed scan in RViz | Seen in this work; cause not investigated. The saved trajectory and map display worked |

## References

1. I. Vizzo et al., "KISS-ICP: In defense of point-to-point ICP," IEEE RA-L, 2023.
2. M. V. R. Malladi et al., "A robust approach for LiDAR-inertial odometry without sensor-specific modeling," IEEE RA-L, 2026.
3. G. Ou et al., "Leg-KILO: Robust kinematic-inertial-lidar odometry for dynamic legged robots," IEEE RA-L, 2024.
4. M. Grupp, evo, https://github.com/MichaelGrupp/evo
