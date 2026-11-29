// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      unit tests for base/id.hpp, arena.hpp, hash.hpp, result.hpp, string_interner.hpp
// not:       compiler behavior
// pass:      tests
// concept:   base utilities

#include <string>
#include <string_view>
#include <vector>

#include "base/arena.hpp"
#include "base/hash.hpp"
#include "base/id.hpp"
#include "base/result.hpp"
#include "base/string_interner.hpp"
#include "test_framework.hpp"

MU_TEST(id, default_is_invalid) {
  muc::FileId id;
  CHECK(!id.valid());
  CHECK(id == muc::FileId{});
  CHECK_EQ(id.value(), muc::FileId::kInvalid);
}

MU_TEST(id, explicit_value_is_valid) {
  muc::FileId id{3};
  CHECK(id.valid());
  CHECK_EQ(id.value(), 3u);
  CHECK(muc::FileId{1} == muc::FileId{1});
  CHECK(muc::FileId{1} != muc::FileId{2});
}

MU_TEST(id, is_usable_as_hash_key) {
  std::vector<muc::FileId> ids{muc::FileId{2}, muc::FileId{1}, muc::FileId{2}};
  CHECK_EQ(ids.size(), 3u);
  CHECK(std::hash<muc::FileId>{}(ids[0]) == std::hash<muc::FileId>{}(ids[2]));
}

MU_TEST(arena, assigns_dense_indices_in_insertion_order) {
  muc::Arena<std::string> arena;
  CHECK_EQ(arena.add("alpha"), 0u);
  CHECK_EQ(arena.add("beta"), 1u);
  CHECK_EQ(arena.size(), 2u);
  CHECK_EQ(arena[0], std::string("alpha"));
  CHECK_EQ(arena[1], std::string("beta"));
}

MU_TEST(arena, keeps_addresses_stable_across_growth) {
  muc::Arena<std::string> arena;
  arena.add("first");
  const std::string* first = &arena[0];
  for (int i = 0; i < 1000; ++i) arena.add("filler");
  CHECK(first == &arena[0]);
  CHECK_EQ(*first, std::string("first"));
}

MU_TEST(arena, for_each_visits_in_insertion_order) {
  muc::Arena<int> arena;
  arena.add(3);
  arena.add(1);
  arena.add(2);
  std::vector<int> seen;
  arena.for_each([&](int value) { seen.push_back(value); });
  CHECK_EQ(seen.size(), 3u);
  CHECK_EQ(seen[0], 3);
  CHECK_EQ(seen[1], 1);
  CHECK_EQ(seen[2], 2);
}

MU_TEST(hash, fnv1a_is_deterministic_and_distinguishes_inputs) {
  CHECK_EQ(muc::fnv1a64(""), muc::kFnvOffset64);
  CHECK_EQ(muc::fnv1a64("abc"), muc::fnv1a64(std::string_view("abc")));
  CHECK(muc::fnv1a64("abc") != muc::fnv1a64("abd"));
}

MU_TEST(result, holds_value_or_error) {
  auto ok = muc::Result<int, std::string>::ok(7);
  CHECK(ok.has_value());
  CHECK_EQ(ok.value(), 7);

  auto error = muc::Result<int, std::string>::err("broken");
  CHECK(!error.has_value());
  CHECK_EQ(error.error(), std::string("broken"));
}

MU_TEST(string_interner, deduplicates_and_assigns_ids_in_first_seen_order) {
  muc::StringInterner interner;
  const auto alpha = interner.intern("alpha");
  const auto alpha_again = interner.intern("alpha");
  const auto beta = interner.intern("beta");

  CHECK(alpha == alpha_again);
  CHECK_EQ(alpha.value(), 0u);
  CHECK_EQ(beta.value(), 1u);
  CHECK_EQ(interner.size(), 2u);
  CHECK_EQ(interner.view(alpha), std::string_view("alpha"));
  CHECK_EQ(interner.view(beta), std::string_view("beta"));
}

MU_TEST(string_interner, views_survive_growth) {
  muc::StringInterner interner;
  const auto alpha = interner.intern("alpha");
  const std::string_view view = interner.view(alpha);
  for (int i = 0; i < 1000; ++i) interner.intern("text_" + std::to_string(i));
  CHECK_EQ(view, std::string_view("alpha"));
  CHECK_EQ(interner.view(alpha), std::string_view("alpha"));
  CHECK_EQ(interner.size(), 1001u);
}
