// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      a value-or-error return type for recoverable failures
// not:       diagnostics (reported through the DiagnosticSink) or exceptions
// pass:      cross-cutting
// concept:   fallible return

#pragma once

#include <cassert>
#include <utility>
#include <variant>

namespace muc {

template <class T, class E>
class Result {
 public:
  static Result ok(T value) { return Result(std::in_place_index<0>, std::move(value)); }
  static Result err(E error) { return Result(std::in_place_index<1>, std::move(error)); }

  [[nodiscard]] bool has_value() const noexcept { return data_.index() == 0; }
  explicit operator bool() const noexcept { return has_value(); }

  T& value() & {
    assert(has_value());
    return std::get<0>(data_);
  }
  const T& value() const& {
    assert(has_value());
    return std::get<0>(data_);
  }
  E& error() & {
    assert(!has_value());
    return std::get<1>(data_);
  }
  const E& error() const& {
    assert(!has_value());
    return std::get<1>(data_);
  }

 private:
  template <std::size_t Index, class U>
  explicit Result(std::in_place_index_t<Index> index, U&& value)
      : data_(index, std::forward<U>(value)) {}

  std::variant<T, E> data_;
};

}  // namespace muc
