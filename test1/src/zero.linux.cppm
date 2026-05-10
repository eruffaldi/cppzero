module;
#include <cstddef>
#include <cerrno>
#include <cstdio>
#include <fcntl.h>
#include <sys/stat.h>

#if defined(ZERO_TARGET_WASI) || !defined(__linux__) || !defined(__x86_64__)
#include <unistd.h>
#endif

export module zero.linux;

export namespace linux {
using i64 = long;

// Common open flags and mode bits exported for callers.
constexpr i64 O_RDONLY_F = O_RDONLY;
constexpr i64 O_WRONLY_F = O_WRONLY;
constexpr i64 O_RDWR_F = O_RDWR;
constexpr i64 O_CREAT_F = O_CREAT;
constexpr i64 O_TRUNC_F = O_TRUNC;
constexpr i64 O_APPEND_F = O_APPEND;

constexpr i64 S_IRUSR_F = S_IRUSR;
constexpr i64 S_IWUSR_F = S_IWUSR;
constexpr i64 S_IRGRP_F = S_IRGRP;
constexpr i64 S_IROTH_F = S_IROTH;

i64 open(const char* path, i64 flags, i64 mode = 0);
i64 close(i64 fd);
i64 read(i64 fd, char* buffer, i64 len);
void write(const char* data, i64 len);
}

namespace linux {
#if defined(__linux__) && defined(__x86_64__) && !defined(ZERO_TARGET_WASI)
constexpr i64 SYS_read = 0;
constexpr i64 SYS_write = 1;
constexpr i64 SYS_openat = 257;
constexpr i64 SYS_close = 3;
constexpr i64 STDOUT = 1;

inline i64 syscall2(i64 n, i64 a1, i64 a2) {
    i64 ret;

    asm volatile(
        "syscall"
        : "=a"(ret)
        : "a"(n), "D"(a1), "S"(a2)
        : "rcx", "r11", "memory"
    );

    return ret;
}

inline i64 syscall3(i64 n, i64 a1, i64 a2, i64 a3) {
    i64 ret;

    asm volatile(
        "syscall"
        : "=a"(ret)
        : "a"(n), "D"(a1), "S"(a2), "d"(a3)
        : "rcx", "r11", "memory"
    );

    return ret;
}

inline i64 syscall4(i64 n, i64 a1, i64 a2, i64 a3, i64 a4) {
    i64 ret;
    register i64 arg4 asm("r10") = a4;

    asm volatile(
        "syscall"
        : "=a"(ret)
        : "a"(n), "D"(a1), "S"(a2), "d"(a3), "r"(arg4)
        : "rcx", "r11", "memory"
    );

    return ret;
}
#endif

i64 open(const char* path, i64 flags, i64 mode) {
#if defined(__linux__) && defined(__x86_64__) && !defined(ZERO_TARGET_WASI)
    return syscall4(SYS_openat, AT_FDCWD, reinterpret_cast<i64>(path), flags, mode);
#elif defined(ZERO_TARGET_WASI) || defined(__unix__) || defined(__APPLE__)
    return static_cast<i64>(::open(path, static_cast<int>(flags), static_cast<int>(mode)));
#else
    (void)path;
    (void)flags;
    (void)mode;
    errno = ENOSYS;
    return -1;
#endif
}

i64 close(i64 fd) {
#if defined(__linux__) && defined(__x86_64__) && !defined(ZERO_TARGET_WASI)
    return syscall2(SYS_close, fd, 0);
#elif defined(ZERO_TARGET_WASI) || defined(__unix__) || defined(__APPLE__)
    return static_cast<i64>(::close(static_cast<int>(fd)));
#else
    (void)fd;
    errno = ENOSYS;
    return -1;
#endif
}

i64 read(i64 fd, char* buffer, i64 len) {
#if defined(__linux__) && defined(__x86_64__) && !defined(ZERO_TARGET_WASI)
    return syscall3(SYS_read, fd, reinterpret_cast<i64>(buffer), len);
#elif defined(ZERO_TARGET_WASI) || defined(__unix__) || defined(__APPLE__)
    return static_cast<i64>(::read(static_cast<int>(fd), buffer, static_cast<std::size_t>(len)));
#else
    (void)fd;
    (void)buffer;
    (void)len;
    errno = ENOSYS;
    return -1;
#endif
}

void write(const char* data, i64 len) {
#if defined(__linux__) && defined(__x86_64__) && !defined(ZERO_TARGET_WASI)
    (void)syscall3(SYS_write, STDOUT, reinterpret_cast<i64>(data), len);
#elif defined(ZERO_TARGET_WASI)
    (void)::write(1, data, static_cast<std::size_t>(len));
#else
    std::fwrite(data, 1, static_cast<std::size_t>(len), stdout);
    std::fflush(stdout);
#endif
}
}