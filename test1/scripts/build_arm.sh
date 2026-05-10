#!/usr/bin/env bash
# Build for Linux aarch64.
#
# Usage:
#   ./build_arm.sh [--docker|--local]
#
#   --docker  (default) Cross-compile inside a dockcross/linux-arm64 container.
#             Only requires Docker to be installed; no local cross-toolchain needed.
#
#   --local   Cross-compile on the host using CMake + the aarch64 toolchain file.
#             Requires: cmake >= 3.28, ninja, and g++-aarch64-linux-gnu.
#             Install with: sudo apt-get install g++-aarch64-linux-gnu
#
set -euo pipefail

COMPILER=aarch64-linux-gnu-g++
COMPILER_PACKAGE=g++-aarch64-linux-gnu
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build-arm64"
MODE="${1:---docker}"

mkdir -p "${BUILD_DIR}"

# ---------------------------------------------------------------------------
# Helper: direct compile of the module + app into OUTPUT_DIR.
# Expects CXX to be set to the correct cross-compiler.
# Runs in a temp dir so gcm.cache stays isolated per build.
# ---------------------------------------------------------------------------
_direct_build() {
    local CXX_BIN="${CXX}"
    local OUT_DIR="${BUILD_DIR}"

    TMPDIR_BUILD="$(mktemp -d)"
    trap 'rm -rf "${TMPDIR_BUILD}"' EXIT

    echo "Compiling zero.linux.syscalls..."
    (cd "${TMPDIR_BUILD}" && \
        "${CXX_BIN}" -x c++ -std=c++20 -fmodules-ts -O2 \
            -c "${ROOT_DIR}/src/zero.linux.syscalls.cppm" \
            -o "${OUT_DIR}/zero.linux.syscalls.o")

    echo "Compiling zero.linux..."
    (cd "${TMPDIR_BUILD}" && \
        "${CXX_BIN}" -x c++ -std=c++20 -fmodules-ts -O2 \
            -c "${ROOT_DIR}/src/zero.linux.cppm" \
            -o "${OUT_DIR}/zero.linux.o")

    echo "Linking app..."
    (cd "${TMPDIR_BUILD}" && \
        "${CXX_BIN}" -std=c++20 -fmodules-ts -O2 \
            "${ROOT_DIR}/src/main.cpp" \
            "${OUT_DIR}/zero.linux.o" \
            "${OUT_DIR}/zero.linux.syscalls.o" \
            -static -static-libgcc -static-libstdc++ \
            -o "${OUT_DIR}/app")
}

# ---------------------------------------------------------------------------
case "${MODE}" in

    --local)
        echo "=== Local cross-compile (cmake) ==="

        for req in cmake ninja ${COMPILER}; do
            if ! command -v "${req}" >/dev/null 2>&1; then
                echo "Error: '${req}' not found." >&2
                [[ "${req}" == "${COMPILER}" ]] && \
                    echo "  Install: sudo apt-get install ${COMPILER_PACKAGE}" >&2
                exit 1
            fi
        done

        cmake_ver=$(cmake --version | head -1 | grep -oP '\d+\.\d+' | head -1)
        cmake_major=$(echo "${cmake_ver}" | cut -d. -f1)
        cmake_minor=$(echo "${cmake_ver}" | cut -d. -f2)
        if [[ ${cmake_major} -lt 3 ]] || [[ ${cmake_major} -eq 3 && ${cmake_minor} -lt 28 ]]; then
            echo "Error: cmake >= 3.28 required for C++20 modules (found ${cmake_ver})." >&2
            exit 1
        fi

        TOOLCHAIN="${ROOT_DIR}/cmake/toolchains/linux-aarch64.cmake"

        cmake -G Ninja \
            -S "${ROOT_DIR}" \
            -B "${BUILD_DIR}" \
            -DCMAKE_BUILD_TYPE=Release \
            -DZERO_FULLY_STATIC=ON \
            -DCMAKE_TOOLCHAIN_FILE="${TOOLCHAIN}"

        cmake --build "${BUILD_DIR}" --config Release -j
        ;;

    --docker)
        echo "=== Docker cross-compile (GCC 14, aarch64) ==="

        if ! command -v docker >/dev/null 2>&1; then
            echo "Error: docker not found. Install Docker or use --local." >&2
            exit 1
        fi

        IMAGE_NAME="zero-cross-arm64"
        DOCKERFILE="${ROOT_DIR}/docker/Dockerfile.arm64"

        # Build the Docker image if it doesn't exist yet.
        if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
            echo "Building Docker image '${IMAGE_NAME}' (GCC 14 aarch64 cross-compiler)..."
            docker build -t "${IMAGE_NAME}" -f "${DOCKERFILE}" "${ROOT_DIR}/docker"
        fi

        cd "${ROOT_DIR}"
        docker run --rm -v "${ROOT_DIR}:/work" -w /work "${IMAGE_NAME}" bash -c '
            set -euo pipefail
            TMPB=$(mktemp -d)
            trap "rm -rf ${TMPB}" EXIT
            echo "Compiling zero.linux.syscalls..."
            (cd "${TMPB}" && ${CXX} -x c++ -std=c++20 -fmodules-ts -O2 \
                -c /work/src/zero.linux.syscalls.cppm \
                -o /work/build-arm64/zero.linux.syscalls.o)
            echo "Compiling zero.linux..."
            (cd "${TMPB}" && ${CXX} -x c++ -std=c++20 -fmodules-ts -O2 \
                -c /work/src/zero.linux.cppm \
                -o /work/build-arm64/zero.linux.o)
            echo "Linking app..."
            (cd "${TMPB}" && ${CXX} -std=c++20 -fmodules-ts -O2 \
                /work/src/main.cpp \
                /work/build-arm64/zero.linux.o \
                /work/build-arm64/zero.linux.syscalls.o \
                -static -static-libgcc -static-libstdc++ \
                -o /work/build-arm64/app)
        '
        ;;

    *)
        echo "Usage: $0 [--docker|--local]" >&2
        exit 1
        ;;
esac

echo ""
echo "Built ARM64 app at: ${BUILD_DIR}/app"
file "${BUILD_DIR}/app" 2>/dev/null || true
