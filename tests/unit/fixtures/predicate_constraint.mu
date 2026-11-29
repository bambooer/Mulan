interface Action {
    int run();
}

class Job : Action {
    int value;

    Job(int v) {
        this.value = v;
    }

    int run() {
        return this.value;
    }
}

int run_job<T: is_class(T) & Action>(T job) {
    return job.run();
}

int double_it<T: is_value(T)>(T x) {
    return x * 2;
}

int main() {
    Job job = new Job(5);
    return run_job(job) - 5 + double_it(4) - 8;
}
