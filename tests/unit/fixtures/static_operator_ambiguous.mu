// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

struct A {
    int x;

    static A operator+(const ref A left, const ref B right) { return {left.x}; }
}

struct B {
    int x;

    static B operator+(const ref A left, const ref B right) { return {right.x}; }
}

int main() {
    A a = {1};
    B b = {2};
    auto c = a + b;
    return 0;
}
