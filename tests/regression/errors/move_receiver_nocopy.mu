unit move_receiver_nocopy;

nocopy struct Owned { int v; Owned take() move { return move this; } }

int main() {
    Owned o = {1};
    Owned p = o.take();
    return p.v - 1;
}
