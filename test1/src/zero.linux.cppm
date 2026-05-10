module;
#include <cstddef>
#include <cerrno>
#include <cstdio>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

export module zero.linux;

import zero.linux.syscalls;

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

i64 open(const char* path, i64 flags, i64 mode) {
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    return syscall::invoke4(syscall::NR_openat, AT_FDCWD,
                            reinterpret_cast<i64>(path), flags, mode);
#else
    (void)path;
    (void)flags;
    (void)mode;
    errno = ENOSYS;
    return -1;
#endif
}

i64 close(i64 fd) {
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    return syscall::invoke2(syscall::NR_close, fd, 0);
#else
    (void)fd;
    errno = ENOSYS;
    return -1;
#endif
}

i64 read(i64 fd, char* buffer, i64 len) {
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    return syscall::invoke3(syscall::NR_read, fd,
                            reinterpret_cast<i64>(buffer), len);
#else
    (void)fd;
    (void)buffer;
    (void)len;
    errno = ENOSYS;
    return -1;
#endif
}

void write(const char* data, i64 len) {
#if defined(__linux__) && (defined(__x86_64__) || defined(__aarch64__))
    (void)syscall::invoke3(syscall::NR_write, syscall::STDOUT_FD,
                           reinterpret_cast<i64>(data), len);
#else
    (void)data;
    (void)len;
    errno = ENOSYS;
#endif
}
}