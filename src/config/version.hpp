// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      compiler version/build numbers as compile-time constants
// not:       the source of truth itself (the root VERSION file, injected by CMake)
// pass:      driver
// concept:   version

#pragma once

#ifndef MUC_VERSION
#error "MUC_VERSION must be defined by the build system (see CMakeLists.txt / VERSION)"
#endif
#ifndef MUC_BUILD
#error "MUC_BUILD must be defined by the build system (see CMakeLists.txt / VERSION)"
#endif

namespace muc {

inline constexpr const char* kVersion = MUC_VERSION;
inline constexpr int kBuild = MUC_BUILD;

}  // namespace muc
