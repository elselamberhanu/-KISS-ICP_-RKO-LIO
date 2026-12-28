#!/bin/bash
# Print ATE and RPE (10 m) of one trajectory against the ground truth.
# Usage: bash scripts/evaluate.sh <trajectory.txt> [plot folder]
REPO="$(cd "$(dirname "$0")/.." && pwd)"
GT="$REPO/results/gt.tum"
EVO="$HOME/rko_env/bin"
echo "--- ATE (m)"
"$EVO/evo_ape" tum "$GT" "$1" -a --t_max_diff 0.05 | grep -E "mean|rmse"
echo "--- RPE per 10 m (m)"
"$EVO/evo_rpe" tum "$GT" "$1" -a --t_max_diff 0.05 -d 10 -u m --all_pairs --pairs_from_reference | grep -E "mean|rmse"
echo "--- plots"
OUT="${2:-$HOME/data/eval_new}"; mkdir -p "$OUT"; rm -f "$OUT"/*.png
"$EVO/evo_ape" tum "$GT" "$1" -a --t_max_diff 0.05 --plot_mode xy --save_plot "$OUT/ate.png" >/dev/null
"$EVO/evo_rpe" tum "$GT" "$1" -a --t_max_diff 0.05 -d 10 -u m --all_pairs --pairs_from_reference --plot_mode xy --save_plot "$OUT/rpe.png" >/dev/null
"$EVO/evo_traj" tum "$1" --ref "$GT" -a --t_max_diff 0.05 --plot_mode xy --save_plot "$OUT/traj.png" >/dev/null
echo "Plots saved in $OUT"
