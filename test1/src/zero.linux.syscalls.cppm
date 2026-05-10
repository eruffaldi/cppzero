module;

export module zero.linux.syscalls;

export namespace syscall {

#if defined(__linux__) && defined(__x86_64__)

constexpr long NR_read   = 0;
constexpr long NR_write  = 1;
constexpr long NR_openat = 257;
constexpr long NR_close  = 3;
constexpr long STDOUT_FD = 1;

inline long invoke2(long n, long a1, long a2) {
    long ret;
    asm volatile("syscall"
        : "=a"(ret) : "a"(n), "D"(a1), "S"(a2) : "rcx", "r11", "memory");
    return ret;
}
inline long invoke3(long n, long a1, long a2, long a3) {
    long ret;
    asm volatile("syscall"
        : "=a"(ret) : "a"(n), "D"(a1), "S"(a2), "d"(a3) : "rcx", "r11", "memory");
    return ret;
}
inline long invoke4(long n, long a1, long a2, long a3, long a4) {
    long ret;
    register long r10 asm("r10") = a4;
    asm volatile("syscall"
        : "=a"(ret) : "a"(n), "D"(a1), "S"(a2), "d"(a3), "r"(r10) : "rcx", "r11", "memory");
    return ret;
}

#elif defined(__linux__) && defined(__aarch64__)

constexpr long NR_read   = 63;
constexpr long NR_write  = 64;
constexpr long NR_openat = 56;
constexpr long NR_close  = 57;
constexpr long STDOUT_FD = 1;

inline long invoke2(long n, long a1, long a2) {
    register long x8 asm("x8") = n;
    register long x0 asm("x0") = a1;
    register long x1 asm("x1") = a2;
    asm volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1) : "memory");
    return x0;
}
inline long invoke3(long n, long a1, long a2, long a3) {
    register long x8 asm("x8") = n;
    register long x0 asm("x0") = a1;
    register long x1 asm("x1") = a2;
    register long x2 asm("x2") = a3;
    asm volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2) : "memory");
    return x0;
}
inline long invoke4(long n, long a1, long a2, long a3, long a4) {
    register long x8 asm("x8") = n;
    register long x0 asm("x0") = a1;
    register long x1 asm("x1") = a2;
    register long x2 asm("x2") = a3;
    register long x3 asm("x3") = a4;
    asm volatile("svc #0" : "+r"(x0) : "r"(x8), "r"(x1), "r"(x2), "r"(x3) : "memory");
    return x0;
}

#else

constexpr long NR_read   = -1;
constexpr long NR_write  = -1;
constexpr long NR_openat = -1;
constexpr long NR_close  = -1;
constexpr long STDOUT_FD = 1;

inline long invoke2(long, long, long) { errno = ENOSYS; return -1; }
inline long invoke3(long, long, long, long) { errno = ENOSYS; return -1; }
inline long invoke4(long, long, long, long, long) { errno = ENOSYS; return -1; }

#endif

} // namespace syscall
