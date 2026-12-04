// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.mem — raw allocation primitives (S13.2, S15.3.R06).
// The Mulan allocator family uses `mu_*` names; C allocator users go through `cstd`.

extern void* malloc(usize size);
extern void free(void* pointer);

public void* mu_alloc(usize size) {
    // SAFETY: the C allocator returns null on failure; callers must check (S14.3.R02).
    unsafe { return malloc(size); }
}

public void mu_free(void* pointer) {
    // SAFETY: the pointer must come from mu_alloc/malloc and be freed exactly once.
    unsafe { free(pointer); }
}

// Element-wise fill: every element is assigned through the language, so a managed element
// is retained/released exactly like a hand-written `dst[i] = value`.
public void fill<T>(T[] dst, T value) {
    for i in 0 as isize..dst.length() {
        dst[i] = value;
    }
}

// Element-wise copy from `src` into `dst`. A destination shorter than the source raises
// `IndexError` at the first out-of-range index (S02.2.R04.6).
public void copy<T>(T[] dst, T[] src) {
    for i in 0 as isize..src.length() {
        dst[i] = src[i];
    }
}

// Rounds `value` up to the next multiple of `alignment`. The alignment must be a positive
// power of two; anything else raises `InvalidOperationError`.
public isize align_up(isize value, isize alignment) {
    if alignment <= 0 or (alignment & (alignment - 1)) != 0 {
        throw InvalidOperationError();
    }
    return (value + alignment - 1) & ~(alignment - 1);
}
