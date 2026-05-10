#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build-static"
CXX_BIN="${CXX:-g++}"

if ! command -v "${CXX_BIN}" >/dev/null 2>&1; then
    echo "Error: compiler not found: ${CXX_BIN}" >&2
    exit 1
fi

mkdir -p "${BUILD_DIR}"

cd "${ROOT_DIR}"
rm -rf gcm.cache

"${CXX_BIN}" -x c++ -std=c++20 -fmodules-ts -O2 -c src/zero.linux.cppm -o "${BUILD_DIR}/zero.linux.o"
"${CXX_BIN}" -std=c++20 -fmodules-ts -O2 src/main.cpp "${BUILD_DIR}/zero.linux.o" -static -static-libgcc -static-libstdc++ -o "${BUILD_DIR}/app"

echo "Built static app at: ${BUILD_DIR}/app"
