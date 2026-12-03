// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

class C {
    int value;

    C(int v) { value = v; }

    static bool operator==(const ref C left, const ref C right) {
        return left.value == right.value;
    }
}

int main() { return 0; }
