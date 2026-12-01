// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// cstd.stdio — ISO C <stdio.h> bindings (L1, names and ABI as-is). Calls are unsafe.

extern int printf(char* format, ...);
extern int fprintf(void* stream, char* format, ...);
extern int snprintf(char* buffer, usize size, char* format, ...);
extern int puts(char* text);
extern int putchar(int character);
extern int getchar();

extern void* stdin;
extern void* stdout;
extern void* stderr;