// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

struct S {
    int v;

    S operator+(const ref S other) const { return S(0); }
}

int main() { return 0; }
