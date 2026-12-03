// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// Static binary operators: both operand positions, struct/class/generic,
// member precedence when both forms are declared.

struct Vec {
    int x;

    static Vec operator+(const ref Vec left, const ref Vec right) {
        return {left.x + right.x};
    }
    static Vec operator+(int left, const ref Vec right) { return {left + right.x}; }
    static Vec operator+(const ref Vec left, int right) { return {left.x + right}; }
    static Vec operator-(int left, const ref Vec right) { return {left - right.x}; }
    static bool operator==(int left, const ref Vec right) { return left == right.x; }
    static bool operator!=(int left, const ref Vec right) { return left != right.x; }
}

struct MemberFirst {
    int x;

    MemberFirst operator+(int right) const { return {x + 100 + right}; }
    static MemberFirst operator+(int left, const ref MemberFirst right) {
        return {left + right.x};
    }
}

class Box {
    int value;

    Box(int v) { value = v; }

    static Box operator+(const ref Box left, int right) {
        return new Box(left.value + right);
    }

    int get() const { return value; }
}

struct Pair<T> {
    T value;

    static Pair<T> operator+(const ref Pair<T> left, const ref Pair<T> right) {
        return {left.value + right.value};
    }
}

int main() {
    Vec v = {2};
    Vec a = v + 1;
    Vec b = 1 + v;
    Vec c = v + v;
    Vec d = 5 - v;
    if a.x != 3 { return 1; }
    if b.x != 3 { return 2; }
    if c.x != 4 { return 3; }
    if d.x != 3 { return 4; }
    if (3 == v) { return 5; }
    if not (3 != v) { return 6; }

    MemberFirst m = {1};
    MemberFirst member = m + 2;
    MemberFirst reversed = 2 + m;
    if member.x != 103 { return 7; }
    if reversed.x != 3 { return 8; }

    Box box = new Box(4);
    Box grown = box + 3;
    if grown.get() != 7 { return 9; }

    Pair<int> p1 = {10};
    Pair<int> p2 = {20};
    Pair<int> p = p1 + p2;
    if p.value != 30 { return 10; }

    return 0;
}
