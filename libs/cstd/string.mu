// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

public unit;

// cstd.string — ISO C <string.h> bindings (L1, names and ABI as-is). Calls are unsafe.

extern void* memcpy(void* destination, void* source, usize count);
extern void* memmove(void* destination, void* source, usize count);
extern void* memset(void* destination, int value, usize count);
extern int memcmp(void* left, void* right, usize count);

extern usize strlen(char* text);
extern int strcmp(char* left, char* right);
extern int strncmp(char* left, char* right, usize count);
extern char* strcpy(char* destination, char* source);
extern char* strncpy(char* destination, char* source, usize count);
extern char* strcat(char* destination, char* source);