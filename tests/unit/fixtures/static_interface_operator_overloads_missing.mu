// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// Missing one of multiple static operator signatures must fail conformance.

interface Addable<T> {
    static Self operator+(Self left, T right);
    static Self operator+(Self left, Self right);
}

struct S : Addable<int> {
    int value;

    S(int v) { value = v; }

    static S operator+(const ref S left, int right) { return {left.value + right}; }
}

int main() { return 0; }
