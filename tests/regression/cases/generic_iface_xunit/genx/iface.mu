// A generic interface and a generic struct implementing it, declared in a library unit.
public unit;

public interface IVal<T> {
    T get();
    int twice() { return 2; }
}

public struct Wrap<T> : IVal<T> {
    T v;
    Wrap() { }
    T get() { return v; }
}