// Host test for ve_host_safe_name.h: runs the shared known-answer table test/fixtures/host_safe_name_golden.tsv, the
// same file desktop_import_policy_test.dart runs against hostSafeExportName (Dart). It needs no Windows header, so it
// builds and runs anywhere:
//
//   g++ -std=c++17 -Wall -Wextra -Werror -I packages/ve_desktop_transfer/windows
//       packages/ve_desktop_transfer/windows/test/ve_host_safe_name_test.cpp -o /tmp/ve_host_safe_name_test
//   (one command; wrapped here for width)
//   /tmp/ve_host_safe_name_test test/fixtures/host_safe_name_golden.tsv
//
// (from the repository root). Exit code 0 = every row agrees.
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>

#include "ve_host_safe_name.h"

namespace {

int HexValue(char c) {
  if (c >= '0' && c <= '9') return c - '0';
  if (c >= 'a' && c <= 'f') return c - 'a' + 10;
  if (c >= 'A' && c <= 'F') return c - 'A' + 10;
  return -1;
}

// UTF-8 text with the table's escapes (\t, \\, \uXXXX) -> UTF-16 code units. Returns false on a malformed row.
bool ParseField(const std::string& field, std::u16string* out) {
  out->clear();
  for (size_t i = 0; i < field.size();) {
    const unsigned char c = static_cast<unsigned char>(field[i]);
    if (c == '\\') {
      if (i + 1 >= field.size()) return false;
      const char e = field[i + 1];
      if (e == 't') { out->push_back(u'\t'); i += 2; continue; }
      if (e == '\\') { out->push_back(u'\\'); i += 2; continue; }
      if (e == 'u' && i + 5 < field.size()) {
        unsigned v = 0;
        for (size_t k = 0; k < 4; ++k) {
          const int h = HexValue(field[i + 2 + k]);
          if (h < 0) return false;
          v = v * 16 + static_cast<unsigned>(h);
        }
        out->push_back(static_cast<char16_t>(v));
        i += 6;
        continue;
      }
      return false;
    }
    // Plain UTF-8 -> code point -> one or two UTF-16 units.
    unsigned cp = 0;
    size_t extra = 0;
    if (c < 0x80) { cp = c; }
    else if ((c & 0xE0) == 0xC0) { cp = c & 0x1F; extra = 1; }
    else if ((c & 0xF0) == 0xE0) { cp = c & 0x0F; extra = 2; }
    else if ((c & 0xF8) == 0xF0) { cp = c & 0x07; extra = 3; }
    else return false;
    if (i + extra >= field.size()) return false;  // truncated UTF-8 sequence
    for (size_t k = 1; k <= extra; ++k) cp = (cp << 6) | (static_cast<unsigned char>(field[i + k]) & 0x3F);
    if (cp >= 0x10000) {
      cp -= 0x10000;
      out->push_back(static_cast<char16_t>(0xD800 + (cp >> 10)));
      out->push_back(static_cast<char16_t>(0xDC00 + (cp & 0x3FF)));
    } else {
      out->push_back(static_cast<char16_t>(cp));
    }
    i += extra + 1;
  }
  return true;
}

std::string Show(const std::u16string& s) {
  std::string r;
  char buf[8];
  for (const char16_t u : s) {
    if (u >= 0x20 && u < 0x7F) r.push_back(static_cast<char>(u));
    else { std::snprintf(buf, sizeof buf, "\\u%04X", static_cast<unsigned>(u)); r += buf; }
  }
  return r;
}

}  // namespace

int main(int argc, char** argv) {
  if (argc != 2) {
    std::fprintf(stderr, "usage: %s <host_safe_name_golden.tsv>\n", argv[0]);
    return 2;
  }
  std::ifstream in(argv[1], std::ios::binary);
  if (!in) {
    std::fprintf(stderr, "cannot read %s\n", argv[1]);
    return 2;
  }
  int rows = 0, failures = 0;
  std::string line;
  while (std::getline(in, line)) {
    if (!line.empty() && line.back() == '\r') line.pop_back();
    if (line.empty() || line[0] == '#') continue;
    const size_t tab = line.find('\t');
    std::u16string input, expected;
    if (tab == std::string::npos || !ParseField(line.substr(0, tab), &input) ||
        !ParseField(line.substr(tab + 1), &expected)) {
      std::printf("FAIL malformed row: %s\n", line.c_str());
      ++failures;
      continue;
    }
    ++rows;
    const std::u16string got16 = ve_transfer::HostSafeName(input);
    // The Windows code instantiates it for std::wstring; the answer must be the same there.
    const std::wstring input_w(input.begin(), input.end());
    const std::wstring got_w = ve_transfer::HostSafeName(input_w);
    const std::u16string got_w16(got_w.begin(), got_w.end());
    if (got16 != expected || got_w16 != expected) {
      std::printf("FAIL \"%s\": expected \"%s\", got \"%s\" (wstring: \"%s\")\n", Show(input).c_str(),
                  Show(expected).c_str(), Show(got16).c_str(), Show(got_w16).c_str());
      ++failures;
    }
  }
  std::printf("%d rows, %d failed\n", rows, failures);
  return (rows > 0 && failures == 0) ? 0 : 1;
}
