public unit defs;

struct Tag { int v; }

public interface Named {
    int id();
    int tagv() {
        Tag t = { this.id() };
        return t.v;
    }
    int offset() { return this.tagv() + 1; }
}