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