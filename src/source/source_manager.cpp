// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Zhang Guolong

// owns:      SourceManager implementation
// not:       see source/source_manager.hpp
// pass:      source onwards
// concept:   source text

#include "source/source_manager.hpp"

#include <algorithm>
#include <cassert>
#include <fstream>
#include <iterator>
#include <system_error>

namespace muc {
namespace {

// The grammar requires CRLF and lone CR to be normalized to LF before lexing; doing it here
// keeps one definition of "what a source file is" for lexer, diagnostics, and spans.
std::string normalize_newlines(std::string text) {
  if (text.find('\r') == std::string::npos) return text;
  std::string normalized;
  normalized.reserve(text.size());
  for (std::size_t i = 0; i < text.size(); ++i) {
    if (text[i] == '\r') {
      if (i + 1 < text.size() && text[i + 1] == '\n') ++i;
      normalized.push_back('\n');
    } else {
      normalized.push_back(text[i]);
    }
  }
  return normalized;
}

std::vector<std::uint32_t> build_line_starts(std::string_view contents) {
  std::vector<std::uint32_t> starts{0};
  for (std::size_t i = 0; i < contents.size(); ++i) {
    if (contents[i] == '\n') {
      // Keep the empty final line after a trailing newline so EOF locations map to
      // the next line at column one rather than past the previous line's end.
      starts.push_back(static_cast<std::uint32_t>(i + 1));
    }
  }
  return starts;
}

}  // namespace

FileId SourceManager::add_file(std::string path, std::string contents, bool synthetic) {
  const auto id = static_cast<std::uint32_t>(files_.size());
  File file;
  file.path = std::move(path);
  file.contents = normalize_newlines(std::move(contents));
  file.line_starts = build_line_starts(file.contents);
  file.synthetic = synthetic;
  files_.push_back(std::move(file));
  return FileId{id};
}

Result<FileId, LoadError> SourceManager::load_file(const std::filesystem::path& path) {
  std::error_code ec;
  const auto status = std::filesystem::status(path, ec);
  if (ec || !std::filesystem::exists(status)) {
    return Result<FileId, LoadError>::err(
        {LoadErrorKind::NotFound, "source file not found: " + path.string()});
  }
  if (!std::filesystem::is_regular_file(status)) {
    return Result<FileId, LoadError>::err(
        {LoadErrorKind::NotAFile, "not a regular file: " + path.string()});
  }

  std::ifstream input(path, std::ios::binary);
  if (!input) {
    return Result<FileId, LoadError>::err(
        {LoadErrorKind::Io, "cannot open source file: " + path.string()});
  }
  std::string contents{std::istreambuf_iterator<char>(input),
                       std::istreambuf_iterator<char>()};
  if (input.bad()) {
    return Result<FileId, LoadError>::err(
        {LoadErrorKind::Io, "cannot read source file: " + path.string()});
  }
  return Result<FileId, LoadError>::ok(add_file(path.string(), std::move(contents)));
}

const SourceManager::File& SourceManager::file(FileId id) const {
  assert(id.valid() && id.value() < files_.size());
  return files_[id.value()];
}

std::string_view SourceManager::text(FileId id) const { return file(id).contents; }

std::string_view SourceManager::text(Span span) const {
  assert(span.valid());
  const auto& contents = file(span.file).contents;
  if (span.begin > contents.size() || span.end > contents.size()) return {};
  return std::string_view(contents).substr(span.begin, span.length());
}

Span SourceManager::full_span(FileId id) const {
  return Span{id, 0, static_cast<std::uint32_t>(file(id).contents.size())};
}

std::uint32_t SourceManager::line_of(FileId id, std::uint32_t offset) const {
  const auto& starts = file(id).line_starts;
  const auto it = std::upper_bound(starts.begin(), starts.end(), offset);
  return static_cast<std::uint32_t>(it - starts.begin());
}

LineColumn SourceManager::line_column(FileId id, std::uint32_t offset) const {
  const auto line = line_of(id, offset);
  const auto line_start = file(id).line_starts[line - 1];
  return LineColumn{line, offset - line_start + 1};
}

LineColumn SourceManager::line_column(Span span) const {
  return line_column(span.file, span.begin);
}

std::string_view SourceManager::line_text(FileId id, std::uint32_t line) const {
  const auto& f = file(id);
  assert(line >= 1 && line <= f.line_starts.size());
  const std::size_t begin = f.line_starts[line - 1];
  std::size_t end = (line < f.line_starts.size()) ? f.line_starts[line] : f.contents.size();
  if (end > begin && f.contents[end - 1] == '\n') --end;
  if (end > begin && f.contents[end - 1] == '\r') --end;
  return std::string_view(f.contents).substr(begin, end - begin);
}

}  // namespace muc
