// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

struct S {
    int x;

    static int operator+(int v) const { return v; }
}

int main() { return 0; }
