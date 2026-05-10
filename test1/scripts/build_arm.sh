#!/usr/bin/env bash
# Build for Linux aarch64.
#
# Usage:
#   ./build_arm.sh [--docker|--local]
#
#   --docker  (default) Cross-compile inside a Docker container with GCC 14.
#             Only requires Docker to be installed.
#
#   --local   Cross-compile on the host using CMake + the aarch64 toolchain file.
#             Requires: cmake >= 3.28, ninja, and g++-14-aarch64-linux-gnu.
#             Install with: sudo apt-get install g++-14-aarch64-linux-gnu
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build-arm64"
TOOLCHAIN="${ROOT_DIR}/cmake/toolchains/linux-aarch64.cmake"
MODE="${1:---docker}"

mkdir -p "${BUILD_DIR}"

# ---------------------------------------------------------------------------
case "${MODE}" in

    --local)
        echo "=== Local cross-compile (CMake + Ninja) ==="

        for req in cmake ninja aarch64-linux-gnu-g++; do
            if ! command -v "${req}" >/dev/null 2>&1; then
                echo "Error: '${req}' not found." >&2
                exit 1
            fi
        done

        cmake -G Ninja \
            -S "${ROOT_DIR}" \
            -B "${BUILD_DIR}" \
            -DCMAKE_BUILD_TYPE=Release \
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
            echo "Building Docker image '${IMAGE_NAME}' (GCC 14 + CMake + Ninja)..."
            docker build -t "${IMAGE_NAME}" -f "${DOCKERFILE}" "${ROOT_DIR}/docker"
        fi

        cd "${ROOT_DIR}"
        docker run --rm -v "${ROOT_DIR}:/work" -w /work "${IMAGE_NAME}" bash -c '
            set -euo pipefail
            cmake -G Ninja \
                -S /work \
                -B /work/build-arm64 \
                -DCMAKE_BUILD_TYPE=Release \
                -DCMAKE_TOOLCHAIN_FILE=/work/cmake/toolchains/linux-aarch64.cmake
            cmake --build /work/build-arm64 --config Release -j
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
