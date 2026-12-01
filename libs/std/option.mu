// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.option — helpers over the builtin `Option<T>` variant.

public bool is_some<T>(Option<T> value) {
    match value {
        Some(_): { return true; }
        None: { return false; }
    }
    return false;
}

public bool is_none<T>(Option<T> value) {
    return not is_some(value);
}

public T unwrap_or<T>(Option<T> value, T fallback) {
    match value {
        Some(item): { return item; }
        None: { return fallback; }
    }
    return fallback;
}