# Introduction

The objective of this little project is to EXPERIMENT/LEARN with C++ modern features as modules and concepts to create foundational library that:

- expose functionalities on modules
- expose functionalities built on concepts
- avoids as much as possible macros
- no exceptions
- limited and focused use of standard library

Manifesto:

- no accidental complexity
- modules over headers
- syscall over libc

Scope:

The scope of the library is working at system level hence limiting to Linux (Intel x86_64 and Arm aarch64) for system level tools, and then leave space for execution in the WebAssembly WASI environment.

# Risks

There will be a lot of wheel reinvented here.

# Requirements

- GCC(>=14) for Intal and Arm
- CMake and ninja for building
- Docker for cross compiling to Arm

# Results

- minimal hello world with stripped runtime (9KB Intel, 6KB Arm)

# Roadmap

- core modules
- workable network app