#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 3 ]]; then
    echo "Usage: $0 <program.s> [test_number] [--stress]" >&2
    exit 2
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
program="$1"
if [[ ! -f "$program" ]]; then
    program="$root/src/$program"
fi
shift

test_number=""
if [[ $# -gt 0 && "$1" != "--stress" ]]; then
    test_number="$1"
    shift
    if [[ ! "$test_number" =~ ^[1-7]$ ]]; then
        echo "Test number must be between 1 and 7." >&2
        exit 2
    fi
fi

stress=false
if [[ $# -eq 1 && "$1" == "--stress" ]]; then
    stress=true
elif [[ $# -gt 0 ]]; then
    echo "Expected --stress." >&2
    exit 2
fi

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
gcc -m32 -no-pie "$program" -o "$scratch/program"

compare_output() {
    sed 's/[[:space:]]*$//' "$1" > "$scratch/expected"
    sed 's/[[:space:]]*$//' "$2" > "$scratch/actual"
    diff -u "$scratch/expected" "$scratch/actual"
}

failed=0
for input in "$root"/tests/fixtures/*.in; do
    number="$(basename "$input" .in)"
    if [[ -n "$test_number" && "$number" != "$test_number" ]]; then
        continue
    fi

    if "$scratch/program" < "$input" > "$scratch/output" &&
        compare_output "${input%.in}.ok" "$scratch/output"; then
        echo "Test $number: OK"
    else
        echo "Test $number: FAILED" >&2
        failed=1
    fi
done

if [[ "$failed" -ne 0 ]]; then
    exit 1
fi

if [[ "$stress" == true ]]; then
    g++ "$root/src/generator.cpp" -o "$scratch/generator"
    g++ "$root/src/solutie.cpp" -o "$scratch/reference"
    index=1
    while true; do
        "$scratch/generator" > "$scratch/input"
        "$scratch/reference" < "$scratch/input" > "$scratch/reference-output"
        "$scratch/program" < "$scratch/input" > "$scratch/output"
        compare_output "$scratch/reference-output" "$scratch/output"
        echo "Stress test $index: OK"
        ((index += 1))
    done
fi
