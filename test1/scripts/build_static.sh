#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build-static"

if ! command -v ninja >/dev/null 2>&1; then
	echo "Error: ninja is required for C++20 modules with CMake." >&2
	exit 1
fi

cmake -G Ninja -S "${ROOT_DIR}" -B "${BUILD_DIR}" -DCMAKE_BUILD_TYPE=Release -DZERO_FULLY_STATIC=ON
cmake --build "${BUILD_DIR}" --config Release -j

echo "Built static app at: ${BUILD_DIR}/app"
