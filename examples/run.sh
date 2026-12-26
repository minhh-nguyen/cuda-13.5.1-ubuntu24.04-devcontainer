#!/usr/bin/env bash
# Compile every example with cuda4cpu (CPU) and run it.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT

for source_file in *.cu; do
    program="$build_dir/${source_file%.cu}"
    cuda4cpu-nvcc -O2 "$source_file" -o "$program"
    "$program"
done
