// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// cstd.stdlib — ISO C <stdlib.h> bindings (L1, names and ABI as-is). Calls are unsafe.

extern void* malloc(usize size);
extern void* calloc(usize count, usize size);
extern void* realloc(void* pointer, usize size);
extern void free(void* pointer);

extern void abort();
extern void exit(int status);

extern int atoi(char* text);
extern long atol(char* text);