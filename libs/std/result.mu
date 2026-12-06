// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// std.result — helpers over the builtin `Result<T, E>` variant.

extend Result<T, E> {
    bool is_ok() const {
        match this {
            Ok(_): { return true; }
            Err(_): { return false; }
        }
        return false;
    }

    bool is_err() const {
        return not this.is_ok();
    }

    T unwrap_or(T fallback) const {
        match this {
            Ok(item): { return item; }
            Err(_): { }
        }
        return move fallback;
    }

    T unwrap() const {
        match this {
            Ok(item): { return item; }
            Err(_): { throw InvalidOperationError(); }
        }
        throw InvalidOperationError();
    }

    Result<U, E> map<U>((T) => U f) const {
        match this {
            Ok(item): { return Ok(f(item)); }
            Err(error): { return Err(error); }
        }
        throw InvalidOperationError();
    }
}

public bool is_ok<T, E>(Result<T, E> value) {
    return value.is_ok();
}

public bool is_err<T, E>(Result<T, E> value) {
    return value.is_err();
}

public T unwrap_or<T, E>(Result<T, E> value, T fallback) {
    return value.unwrap_or(fallback);
}

// Consume the result and move the value out. Use this instead of `unwrap()` when T is
// move-only: `unwrap()` borrows the result and can only copy the value.
public T take<T, E>(Result<T, E> value) {
    match move value {
        Ok(item): { return move item; }
        Err(_): { throw InvalidOperationError(); }
    }
    throw InvalidOperationError();
}

// Consuming variant of `unwrap_or` for move-only values/fallbacks.
public T take_or<T, E>(Result<T, E> value, T fallback) {
    match move value {
        Ok(item): { return move item; }
        Err(_): { }
    }
    return move fallback;
}

// Consuming variant of `map`: moves a move-only payload (and error) into the result.
public Result<U, E> take_map<T, U, E>(Result<T, E> value, (T) => U f) {
    match move value {
        Ok(item): { return Ok(f(move item)); }
        Err(error): { return Err(move error); }
    }
}
