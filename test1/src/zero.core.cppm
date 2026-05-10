module;
#include <iostream>

export module zero.core;

export namespace zero::core {
void print();
}

namespace zero::core {
void print() {
    std::cout << "Hello from module zero::core" << '\n';
}
}
