// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.string — byte-oriented helpers over the builtin `String` (UTF-8/byte API, S02).

public bool starts_with(String s, String prefix) {
    if prefix.length() > s.length() { return false; }
    isize i = 0;
    while i < prefix.length() {
        if s.at(i) != prefix.at(i) { return false; }
        i = i + 1;
    }
    return true;
}

public bool ends_with(String s, String suffix) {
    if suffix.length() > s.length() { return false; }
    const isize offset = s.length() - suffix.length();
    isize i = 0;
    while i < suffix.length() {
        if s.at(offset + i) != suffix.at(i) { return false; }
        i = i + 1;
    }
    return true;
}

public isize index_of(String s, String needle) {
    if needle.length() == 0 { return 0; }
    if needle.length() > s.length() { return -1 as isize; }
    const isize last = s.length() - needle.length();
    isize start = 0;
    while start <= last {
        bool matched = true;
        isize j = 0;
        while j < needle.length() {
            if s.at(start + j) != needle.at(j) {
                matched = false;
                break;
            }
            j = j + 1;
        }
        if matched { return start; }
        start = start + 1;
    }
    return -1 as isize;
}

public bool contains(String s, String needle) {
    return index_of(s, needle) >= 0;
}

public String repeat(String s, isize count) {
    String result = "";
    isize i = 0;
    while i < count {
        result = result.concat(s);
        i = i + 1;
    }
    return result;
}