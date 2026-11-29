Option<int> add_one(Option<int> o) {
    int v = o?;
    return Some(v + 1);
}

Result<int, int> divide(int a, int b) {
    if (b == 0) {
        return Err(1);
    }
    return Ok(a / b);
}

Result<int, int> twice(Result<int, int> r) {
    int v = r?;
    return Ok(v * 2);
}

int main() {
    Option<int> a = add_one(Some(4));
    Option<int> b = add_one(None);
    Result<int, int> c = twice(divide(8, 2));
    Result<int, int> d = twice(Err(3));
    int r = 0;
    match a {
        Some(x): { r = r + x; }
        None: { r = r + 100; }
    }
    match b {
        Some(x): { r = r + 1000; }
        None: { r = r + 1; }
    }
    match c {
        Ok(x): { r = r + x; }
        Err(y): { r = r + 10000; }
    }
    match d {
        Ok(x): { r = r + 100000; }
        Err(y): { r = r + y; }
    }
    return r - 17;
}
