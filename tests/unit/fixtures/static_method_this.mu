// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

struct S {
    int x;

    static int bad() { return this.x; }
}

int main() { return 0; }
