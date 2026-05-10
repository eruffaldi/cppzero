// Minimal C++ entry point: runs global constructors, calls main(), runs
// global destructors, then exits via syscall. No libc dependency.
//
// Provides: _start, __dso_handle, atexit (stub), __cxa_atexit (stub)

extern "C" {

// Linker-defined .init_array / .fini_array boundaries.
using init_fn = void (*)();
extern init_fn __init_array_start[];
extern init_fn __init_array_end[];
extern init_fn __fini_array_start[];
extern init_fn __fini_array_end[];

// Required by GCC for global object registration.
void* __dso_handle = nullptr;

// Stubs — sufficient for static linking without libc.
int __cxa_atexit(void (*)(void*), void*, void*) { return 0; }
int atexit(void (*)()) { return 0; }

} // extern "C"

extern int main();

#if defined(__x86_64__)
static inline __attribute__((noreturn)) void _exit_syscall(int code) {
    asm volatile("syscall" :: "a"(60L), "D"((long)code));
    __builtin_unreachable();
}
#elif defined(__aarch64__)
static inline __attribute__((noreturn)) void _exit_syscall(int code) {
    register long x8 asm("x8") = 93; // __NR_exit
    register long x0 asm("x0") = code;
    asm volatile("svc #0" :: "r"(x8), "r"(x0));
    __builtin_unreachable();
}
#endif

extern "C" __attribute__((noreturn)) void _start() {
    // Run global constructors (.init_array)
    for (init_fn* fn = __init_array_start; fn < __init_array_end; ++fn)
        (*fn)();

    int ret = main();

    // Run global destructors (.fini_array)
    for (init_fn* fn = __fini_array_start; fn < __fini_array_end; ++fn)
        (*fn)();

    _exit_syscall(ret);
}
