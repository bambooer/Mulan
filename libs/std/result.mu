// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.result — helpers over the builtin `Result<T, E>` variant.

public bool is_ok<T, E>(Result<T, E> value) {
    match value {
        Ok(_): { return true; }
        Err(_): { return false; }
    }
    return false;
}

public bool is_err<T, E>(Result<T, E> value) {
    return not is_ok(value);
}

public T unwrap_or<T, E>(Result<T, E> value, T fallback) {
    match value {
        Ok(item): { return item; }
        Err(_): { return fallback; }
    }
    return fallback;
}