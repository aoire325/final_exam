#!/usr/bin/env bash
set -eu

project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

g++ -std=c++14 -Wall -O2 "$project_dir/encrypt.cpp" \
   "$project_dir/ReallyLongInt.cpp" -o "$test_dir/encrypt"

key_file="$test_dir/public.key"
input_file="$test_dir/missing.txt"
output_file="$test_dir/encrypted.txt"
error_log="$test_dir/stderr.log"
printf '17 3233\n' > "$key_file"

if "$test_dir/encrypt" "$key_file" "$input_file" "$output_file" \
   >/dev/null 2>"$error_log"; then
   echo 'FAIL: encrypt returned success for a missing input file' >&2
   exit 1
fi

if ! grep -Fxq -- "Could not open input file '$input_file'." "$error_log"; then
   echo 'FAIL: encrypt did not identify the missing input file on stderr' >&2
   cat "$error_log" >&2
   exit 1
fi

if [[ -e "$output_file" ]]; then
   echo 'FAIL: encrypt created an output file for a missing input file' >&2
   exit 1
fi

echo 'PASS: encrypt rejects a missing input file'
