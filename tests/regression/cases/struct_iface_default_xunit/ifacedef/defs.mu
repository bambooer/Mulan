// Helper unit: the default body names a unit-private struct, so a struct in another unit can
// only be satisfied by resolving the body in this unit.
public unit;

struct Tag { int v; }

public interface Named {
    int id();
    int tagv() {
        Tag t = { this.id() };
        return t.v;
    }
    int offset() { return this.tagv() + 1; }
}
