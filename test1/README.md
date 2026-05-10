# test1 - Minimal C++ Modules App

This example uses C++20 modules to implement a zero-dependency system-call layer:

| Module | Description |
|--------|-------------|
| `zero.linux.syscalls` | Raw inline syscall wrappers for x86_64 and aarch64 |
| `zero.linux` | High-level API (`open`, `close`, `read`, `write`) built on top of `zero.linux.syscalls` |
| `zero.wasi` | Portable POSIX/WASI implementation of the same API |

All modules export namespace `linux`.

## Build (static, x86_64)

CMake + Ninja:

```bash
./scripts/build_static.sh
```

Direct GCC fallback (no Ninja required):

```bash
./scripts/build_static_direct.sh
```

Output: `build-static/app`

## Build (Linux aarch64)

### Docker — no local cross-toolchain needed (default)

Requires Docker. The [`dockcross/linux-arm64`](https://github.com/dockcross/dockcross) image is pulled automatically and cached in `build-arm64/`.

```bash
./scripts/build_arm.sh
# or explicitly:
./scripts/build_arm.sh --docker
```

### Local cross-compile

Requires `cmake >= 3.28`, `ninja`, and `g++-aarch64-linux-gnu`:

```bash
sudo apt-get install g++-aarch64-linux-gnu
./scripts/build_arm.sh --local
```

The CMake toolchain file is at `cmake/toolchains/linux-aarch64.cmake` and can also be used directly:

```bash
cmake -G Ninja -S . -B build-arm64 \
  -DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/linux-aarch64.cmake \
  -DZERO_FULLY_STATIC=ON
cmake --build build-arm64 -j
```

Output: `build-arm64/app` (ELF aarch64 static binary)

## Build (wasm32-wasi)

Set `WASI_SDK_PATH` then run:

```bash
WASI_SDK_PATH=/path/to/wasi-sdk ./scripts/build_wasi.sh
```

Output: `build-wasi/app.wasm`

## Run

```bash
./build-static/app        # x86_64
./build-arm64/app         # aarch64 (or via qemu-aarch64-static)
```

## Notes

- Requires a compiler with C++20 modules support (GCC 14+ or Clang 17+ recommended).
- Requires CMake 3.28+ for `FILE_SET CXX_MODULES`.
- `zero.linux` and `zero.linux.syscalls` use raw `syscall` / `svc #0` instructions — no libc dependency.
- `zero.wasi` uses POSIX `open`/`read`/`write` calls suitable for WASI and non-Linux hosts.
- The direct fallback script (`build_static_direct.sh`) uses `-fmodules-ts` and compiles modules in dependency order.
