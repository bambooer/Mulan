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

// Moves the value out of a slot; the caller's place becomes moved-from on every exit path,
// including exceptional ones (S13.3.R04.4). `nothrow_moveable(T)` keeps the safe signature.
public T take<T: nothrow_moveable(T)>(move ref T slot) {
    return move slot;
}

// Moves the old value out and refills the slot with `T()`; the caller stays initialized.
public T take_or_default<T: has_default(T) & nothrow_default(T) & nothrow_moveable(T)>(
    ref T slot) {
    // SAFETY: the predicates guarantee the move and the refill cannot throw.
    unsafe {
        T old = move slot;
        slot = T();
        return move old;
    }
}

// Writes `value` into the slot and returns what the slot held.
public T replace<T: nothrow_assignable(T)>(ref T slot, T value) {
    // SAFETY: nothrow_assignable(T) guarantees the write cannot throw.
    unsafe {
        T old = move slot;
        slot = move value;
        return move old;
    }
}
