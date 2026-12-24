#!/usr/bin/env bash
# Runs once after the container is created: Git identity, then compile_commands.json for clangd.
set -euo pipefail

dev_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(dirname "$dev_dir")"

[ -f "$dev_dir/git-config.sh" ] || cp "$dev_dir/git-config.sh.example" "$dev_dir/git-config.sh"
bash "$dev_dir/git-config.sh"

if [ -f "$project_dir/src/CMakeLists.txt" ]; then
    source_dir="$project_dir/src"
elif [ -f "$project_dir/CMakeLists.txt" ]; then
    source_dir="$project_dir"
else
    echo "No CMakeLists.txt found, skipping cmake."
    exit 0
fi

# The CMake package sits in an architecture-specific folder (x86_64 or ARM).
libcudacxx_config="$(find /usr/local/cuda/ -name libcudacxx-config.cmake -print -quit)"

cmake -S "$source_dir" -B "$source_dir/build" \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
    -DCMAKE_PROJECT_INCLUDE="$dev_dir/clangd.cmake" \
    -Dlibcudacxx_DIR="$(dirname "$libcudacxx_config")"
