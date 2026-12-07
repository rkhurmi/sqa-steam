#!/bin/bash
#
# daily.sh - one day of the Digital Games Distribution System
#
#   1. runs the Front End once per session, each with its own transaction file
#   2. concatenates those files into a merged daily transaction file
#   3. runs the Back End on the merged file to write the new data files
#
# Usage:
#   ./full_run/daily.sh <old_data_dir> <out_dir> [sessions_dir]
#
#   old_data_dir  holds users.txt, games.txt and collection.txt (not changed)
#   out_dir       receives the session files, merged.txt and the new data files
#   sessions_dir  holds one .txt input file per session, run in name order.
#                 Leave it out to type the sessions in yourself; SESSIONS sets
#                 how many (default 3), and "end" finishes each one.
#
# Examples:
#   ./full_run/daily.sh new_frontend/sample_data full_run/output/day1 full_run/input/day1
#   SESSIONS=2 ./full_run/daily.sh new_frontend/sample_data full_run/output/day1

set -eu

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
    echo "Usage: $0 <old_data_dir> <out_dir> [sessions_dir]" >&2
    exit 1
fi

PROJECT_DIR=$(cd "$(dirname "$0")/.." && pwd)
FRONT_END="$PROJECT_DIR/new_frontend/frontend"

OLD_DIR=$(cd "$1" && pwd)
for name in users.txt games.txt collection.txt; do
    if [ ! -f "$OLD_DIR/$name" ]; then
        echo "Missing data file: $OLD_DIR/$name" >&2
        exit 1
    fi
done

mkdir -p "$2"
OUT_DIR=$(cd "$2" && pwd)
if [ "$OUT_DIR" = "$OLD_DIR" ]; then
    echo "out_dir must be different from old_data_dir" >&2
    exit 1
fi

# collect the session inputs, or count how many to type in
inputs=()
if [ $# -eq 3 ]; then
    for input in "$3"/*.txt; do
        [ -f "$input" ] && inputs+=("$input")
    done
    session_count=${#inputs[@]}
else
    session_count=${SESSIONS:-3}
fi
case "$session_count" in
    ''|*[!0-9]*|0) echo "No sessions to run" >&2; exit 1 ;;
esac

# the backend/.venv Python is used when it exists
PYTHON="$PROJECT_DIR/backend/.venv/bin/python"
[ -x "$PYTHON" ] || PYTHON=python3

make -C "$PROJECT_DIR/new_frontend"

# remove results of an earlier run, so nothing stale gets merged
rm -f "$OUT_DIR"/session_*.txt "$OUT_DIR/merged.txt" \
    "$OUT_DIR/users.txt" "$OUT_DIR/games.txt" "$OUT_DIR/collection.txt"

# ---- step 1: Front End, once per session -----------------------------------
session_files=()
for ((i = 0; i < session_count; i++)); do
    number=$(printf %03d $((i + 1)))
    session_file="$OUT_DIR/session_$number.txt"
    # create it now, so a session that records nothing still has a file
    : > "$session_file"
    session_files+=("$session_file")

    if [ $# -eq 3 ]; then
        echo "--- Session $((i + 1)) of $session_count: $(basename "${inputs[$i]}") ---"
        "$FRONT_END" "$OLD_DIR/users.txt" "$OLD_DIR/games.txt" "$OLD_DIR/collection.txt" \
            "$session_file" < "${inputs[$i]}"
    else
        echo "--- Session $((i + 1)) of $session_count: type commands, 'end' to finish ---"
        "$FRONT_END" "$OLD_DIR/users.txt" "$OLD_DIR/games.txt" "$OLD_DIR/collection.txt" \
            "$session_file"
    fi
done

# ---- step 2: merge ---------------------------------------------------------
cat "${session_files[@]}" > "$OUT_DIR/merged.txt"

# ---- step 3: Back End ------------------------------------------------------
echo "--- Back End ---"
PYTHONPATH="$PROJECT_DIR" "$PYTHON" -m backend.src.backend "$OUT_DIR/merged.txt" \
    "$OLD_DIR/users.txt" "$OLD_DIR/games.txt" "$OLD_DIR/collection.txt" \
    "$OUT_DIR/users.txt" "$OUT_DIR/games.txt" "$OUT_DIR/collection.txt"

echo "=== Day done: results in $OUT_DIR ==="
