#!/bin/bash
#
# weekly.sh - five days of operation, using daily.sh for each day
#
# Usage:
#   ./full_run/weekly.sh [start_data_dir] [out_dir]
#
#   start_data_dir  data for day 1 (default new_frontend/sample_data)
#   out_dir         receives day1 ... day5 (default full_run/output)
#
# Day N runs the inputs in full_run/input/dayN. Each day after the first starts from
# the data files written by the day before.

set -eu

FULL_RUN_DIR=$(cd "$(dirname "$0")" && pwd)
PROJECT_DIR=$(cd "$FULL_RUN_DIR/.." && pwd)
old_dir=${1:-"$PROJECT_DIR/new_frontend/sample_data"}
out_dir=${2:-"$FULL_RUN_DIR/output"}

for day in 1 2 3 4 5; do
    echo
    echo "################ Day $day ################"
    "$FULL_RUN_DIR/daily.sh" "$old_dir" "$out_dir/day$day" "$FULL_RUN_DIR/input/day$day"
    old_dir="$out_dir/day$day"
done

echo "=== Week done: results in $out_dir ==="
