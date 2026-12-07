#!/bin/bash
#
# weekly.sh - five days of operation, using daily.sh for each day
#
# Usage:
#   ./scripts/weekly.sh [start_data_dir] [out_dir]
#
#   start_data_dir  data for day 1 (default new_frontend/sample_data)
#   out_dir         receives day1 ... day5 (default output)
#
# Day N runs the inputs in sessions/dayN. Each day after the first starts from
# the data files written by the day before.

set -eu

PROJECT_DIR=$(cd "$(dirname "$0")/.." && pwd)
old_dir=${1:-"$PROJECT_DIR/new_frontend/sample_data"}
out_dir=${2:-"$PROJECT_DIR/output"}

for day in 1 2 3 4 5; do
    echo
    echo "################ Day $day ################"
    "$PROJECT_DIR/scripts/daily.sh" "$old_dir" "$out_dir/day$day" "$PROJECT_DIR/sessions/day$day"
    old_dir="$out_dir/day$day"
done

echo "=== Week done: results in $out_dir ==="
