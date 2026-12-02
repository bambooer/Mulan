// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// Static methods: struct, class, generic type, private access, default args.

struct Point {
    int x;
    int y;

    static Point origin() { return {0, 0}; }

    static Point make(int x, int y) { return {x, y}; }

    static int sum(int a, int b = 2) { return a + b; }

    int length_sq() const { return x * x + y * y; }
}

struct Secret {
private:
    int value;

    Secret(int v) { value = v; }
public:
    static Secret make(int v) { return Secret(v); }

    int get() const { return value; }
}

class Counter {
    int value;

    Counter(int v) { value = v; }

    static Counter make(int v) { return new Counter(v); }

    static int twice(int v) { return v * 2; }

    int get() const { return value; }
}

struct Box<T> {
    T value;

    static Box<T> of(T value) { return {value}; }
}

class Cell<T> {
    T value;

    Cell(T v) { value = v; }

    static Cell<T> of(T value) { return new Cell<T>(value); }

    T get() const { return value; }
}

int main() {
    Point p = Point.make(3, 4);
    if p.x != 3 or p.y != 4 { return 1; }
    if p.length_sq() != 25 { return 2; }

    Point o = Point.origin();
    if o.x != 0 or o.y != 0 { return 3; }

    if Point.sum(5) != 7 { return 4; }
    if Point.sum(5, 3) != 8 { return 5; }

    Secret s = Secret.make(9);
    if s.get() != 9 { return 6; }

    Counter c = Counter.make(5);
    if c.get() != 5 { return 7; }
    if Counter.twice(4) != 8 { return 8; }

    Box<int> b = Box<int>.of(7);
    if b.value != 7 { return 9; }

    Cell<int> cell = Cell<int>.of(11);
    if cell.get() != 11 { return 10; }

    return 0;
}
