// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

interface Factory<T> {
    static Self create(T value);
}

struct S : Factory<int> {
    int value;

    S(int v) { value = v; }
}

int main() { return 0; }
