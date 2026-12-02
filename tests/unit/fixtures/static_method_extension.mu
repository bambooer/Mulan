// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

struct S {
    int x;
}

extend S {
    static int bad() { return 1; }
}

int main() { return 0; }
