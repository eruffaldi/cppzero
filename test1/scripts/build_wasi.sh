#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build-wasi"

if ! command -v ninja >/dev/null 2>&1; then
    echo "Error: ninja is required for C++20 modules with CMake." >&2
    exit 1
fi

if [[ -z "${WASI_SDK_PATH:-}" ]]; then
    echo "Error: set WASI_SDK_PATH (example: /opt/wasi-sdk)." >&2
    exit 1
fi

TOOLCHAIN_FILE="${WASI_SDK_PATH}/share/cmake/wasi-sdk.cmake"
if [[ ! -f "${TOOLCHAIN_FILE}" ]]; then
    echo "Error: toolchain file not found: ${TOOLCHAIN_FILE}" >&2
    exit 1
fi

cmake -G Ninja -S "${ROOT_DIR}" -B "${BUILD_DIR}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN_FILE}"
cmake --build "${BUILD_DIR}" --config Release -j

echo "Built WASI app at: ${BUILD_DIR}/app.wasm"
