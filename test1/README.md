# test1 - Minimal C++ Modules App

This example uses a C++20 module named `zero.linux` and exports namespace `linux` with function `write()`.

## Build (static)

```bash
./scripts/build_static.sh
```

If `ninja` is not available, use the direct GCC fallback:

```bash
./scripts/build_static_direct.sh
```

## Run

```bash
./build-static/app
```

## Build (wasm32-wasi)

Use the helper script (set `WASI_SDK_PATH` first):

```bash
WASI_SDK_PATH=/path/to/wasi-sdk ./scripts/build_wasi.sh
```

The output executable is:

```bash
./build-wasi/app.wasm
```

## Notes

- Requires a compiler + standard library with C++20 modules support.
- Requires CMake 3.28+ for `FILE_SET CXX_MODULES`.
- Requires Ninja generator (`ninja`).
- The direct fallback script requires GCC with `-fmodules-ts` support.
- For wasm output, use a C++ toolchain targeting `wasm32-wasi` (for example wasi-sdk).
