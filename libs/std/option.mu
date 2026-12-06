// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.option — helpers over the builtin `Option<T>` variant.

extend Option<T> {
    bool is_some() const {
        match this {
            Some(_): { return true; }
            None: { return false; }
        }
        return false;
    }

    bool is_none() const {
        return not this.is_some();
    }

    T unwrap_or(T fallback) const {
        match this {
            Some(item): { return item; }
            None: { }
        }
        return move fallback;
    }

    T unwrap() const {
        match this {
            Some(item): { return item; }
            None: { throw InvalidOperationError(); }
        }
        throw InvalidOperationError();
    }

    Option<U> map<U>((T) => U f) const {
        match this {
            Some(item): { return Some(f(item)); }
            None: { return None; }
        }
        throw InvalidOperationError();
    }
}

public bool is_some<T>(Option<T> value) {
    return value.is_some();
}

public bool is_none<T>(Option<T> value) {
    return value.is_none();
}

public T unwrap_or<T>(Option<T> value, T fallback) {
    return value.unwrap_or(fallback);
}

// Consume the option and move the payload out. Use this instead of `unwrap()` when T is
// move-only: `unwrap()` borrows the option and can only copy the payload.
public T take<T>(Option<T> value) {
    match move value {
        Some(item): { return move item; }
        None: { throw InvalidOperationError(); }
    }
    throw InvalidOperationError();
}

// Consuming variant of `unwrap_or` for move-only payloads/fallbacks.
public T take_or<T>(Option<T> value, T fallback) {
    match move value {
        Some(item): { return move item; }
        None: { }
    }
    return move fallback;
}

// Consuming variant of `map`: moves a move-only payload into `f`.
public Option<U> take_map<T, U>(Option<T> value, (T) => U f) {
    match move value {
        Some(item): { return Some(f(move item)); }
        None: { return None; }
    }
}
