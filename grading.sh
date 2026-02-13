#!/bin/bash
# Grading script for Assignment 3
# Usage: ./grading.sh expected_output.txt output.txt < student_keys.txt
#   $1 = path to expected output from students' Java code
#   $2 = name of file where student's Java program writes its output

EXPECTED_FILE="$1"
OUTPUT_FILENAME="$2"
DEADLINE="2026-02-12 10:00:00 -0600"
REPO_BASE="https://github.com/CSE2307SP26"
WORK_DIR="grading_work"

if [ $# -ne 2 ]; then
    echo "Usage: $0 expected_output.txt output.txt < student_keys.txt" >&2
    exit 1
fi

if [ ! -f "$EXPECTED_FILE" ]; then
    echo "Expected output file not found: $EXPECTED_FILE" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$(dirname "$EXPECTED_FILE")" ]; then
    EXPECTED_ABS="$(cd "$(dirname "$EXPECTED_FILE")" && pwd)/$(basename "$EXPECTED_FILE")"
else
    EXPECTED_ABS="$SCRIPT_DIR/$EXPECTED_FILE"
fi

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
            # Get latest commit on cipher before deadline (use date string, not UNIX time)
            commit_before=$(git rev-list -n 1 --before="$DEADLINE" cipher 2>/dev/null)
            if [ -n "$commit_before" ]; then
                git checkout -q "$commit_before" 2>/dev/null
                if [ -f "Cipher.java" ]; then
                    if javac Cipher.java 2>/dev/null; then
                        java Cipher >/dev/null 2>&1
                        if [ -f "$OUTPUT_FILENAME" ]; then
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
