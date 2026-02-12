#!/bin/bash

EXPECTED_FILE="$1"
OUTPUT_FILENAME="$2"
DEADLINE="2026-02-12 10:00:00 -0600"
REPO_BASE="https://github.com/CSE2307SP26"
WORK_DIR="grading_work"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXPECTED_ABS="$EXPECTED_FILE"
case "$EXPECTED_FILE" in
    /*) ;;
    *) EXPECTED_ABS="$SCRIPT_DIR/$EXPECTED_FILE" ;;
esac

mkdir -p "$WORK_DIR"
cd "$SCRIPT_DIR/$WORK_DIR" || exit 1

while IFS= read -r key || [ -n "$key" ]; do
    key=$(echo "$key" | tr -d '\r')
    [ -z "$key" ] && continue

    grade=0
    repo_dir="$key"
    rm -rf "$repo_dir"

    if git clone -q "${REPO_BASE}/${key}.git" "$repo_dir" 2>/dev/null; then
        cd "$repo_dir" || { cd ..; echo "$key $grade"; continue; }

        if git checkout -q cipher 2>/dev/null; then
            # Get latest commit on cipher before deadline
            commit_before=$(git log -1 --before="$DEADLINE" --format="%H" cipher 2>/dev/null)
            if [ -n "$commit_before" ]; then
                git checkout -q "$commit_before" 2>/dev/null
                if [ -f "Cipher.java" ]; then
                    if javac Cipher.java 2>/dev/null; then
                        # Capture the student's program output into the requested file name.
                        if java Cipher >"$OUTPUT_FILENAME" 2>/dev/null; then
                            if diff -q "$OUTPUT_FILENAME" "$EXPECTED_ABS" >/dev/null 2>&1; then
                                grade=1
                            fi
                        fi
                    fi
                fi
            fi
        fi
        cd .. || true
    fi

    rm -rf "$repo_dir"
    echo "$key $grade"
done

cd "$SCRIPT_DIR" || true
rm -rf "$SCRIPT_DIR/$WORK_DIR"
