unit lambda_return_type;

type F = (int) => int;

int main() {
    F f = (int x) => "s";
    return f(1);
}
