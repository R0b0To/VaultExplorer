// The name a vault entry gets when it is written to a Windows host folder (drag-out, clipboard paste, shell
// virtual files): every problem a Windows file system (FAT32, exFAT, NTFS) has with it is repaired, and a name that
// needs no repair is returned unchanged.
//
// This is the C++ half of `hostSafeExportName` in lib/core/engine/desktop/desktop_import_policy.dart, which the
// export-to-folder path uses. The two must give the same answer for every name; test/fixtures/host_safe_name_golden.tsv
// is the known-answer table that both implementations are checked against (Dart: desktop_import_policy_test.dart,
// C++: windows/test/ve_host_safe_name_test.cpp). Change a rule in one place, change the other and add a row.
//
// Rules, in this order (they are the NTFS rows of lib/core/filesystem/filesystem_type.dart):
//   1. each of  " * / : < > ? \ |  and every control character (0x00-0x1F, 0x7F) becomes '_';
//   2. an empty result is the single name "_";
//   3. a reserved device name (CON PRN AUX NUL COM0-COM9 LPT0-LPT9, case-insensitive, matched against the part before
//      the first '.') gets a leading '_'  ("nul.txt" -> "_nul.txt");
//   4. every trailing space or '.' becomes '_' (Windows would silently strip it, so "notes." would not be "notes.").
// Names over the length limit are left alone. Rule 3 looks at ASCII letters only, which is what Dart's
// toUpperCase() amounts to here: no non-ASCII letter upper-cases to a letter of a reserved name.
//
// Pure code-unit logic with no Windows header: it works on std::wstring (UTF-16 on Windows) and on std::u16string,
// so it also builds and runs on Linux for the host test.
#ifndef VE_HOST_SAFE_NAME_H_
#define VE_HOST_SAFE_NAME_H_

#include <cstddef>
#include <string>

namespace ve_transfer {

namespace host_name_detail {

template <class Ch>
inline unsigned Unit(Ch c) {
  return static_cast<unsigned>(c);
}

inline bool IsIllegalUnit(unsigned c) {
  switch (c) {
    case 0x22: case 0x2A: case 0x2F: case 0x3A: case 0x3C: case 0x3E: case 0x3F: case 0x5C: case 0x7C:
      return true;
    default:
      return c <= 0x1F || c == 0x7F;
  }
}

inline unsigned UpperAscii(unsigned c) { return (c >= 'a' && c <= 'z') ? c - 32 : c; }

// `s[0, n)` is the part of a name before its first '.'.
template <class Ch>
inline bool IsReservedDeviceStem(const Ch* s, size_t n) {
  if (n == 3) {
    const unsigned a = UpperAscii(Unit(s[0])), b = UpperAscii(Unit(s[1])), c = UpperAscii(Unit(s[2]));
    return (a == 'C' && b == 'O' && c == 'N') || (a == 'P' && b == 'R' && c == 'N') ||
           (a == 'A' && b == 'U' && c == 'X') || (a == 'N' && b == 'U' && c == 'L');
  }
  if (n == 4) {
    const unsigned a = UpperAscii(Unit(s[0])), b = UpperAscii(Unit(s[1])), c = UpperAscii(Unit(s[2]));
    const unsigned d = Unit(s[3]);
    const bool digit = d >= '0' && d <= '9';
    return digit && ((a == 'C' && b == 'O' && c == 'M') || (a == 'L' && b == 'P' && c == 'T'));
  }
  return false;
}

}  // namespace host_name_detail

template <class Ch>
std::basic_string<Ch> HostSafeName(const std::basic_string<Ch>& name) {
  using namespace host_name_detail;
  std::basic_string<Ch> safe;
  safe.reserve(name.size() + 1);
  for (const Ch ch : name) safe.push_back(IsIllegalUnit(Unit(ch)) ? static_cast<Ch>('_') : ch);
  if (safe.empty()) return std::basic_string<Ch>(1, static_cast<Ch>('_'));

  size_t stem = 0;
  while (stem < safe.size() && Unit(safe[stem]) != '.') ++stem;
  if (IsReservedDeviceStem(safe.data(), stem)) safe.insert(safe.begin(), static_cast<Ch>('_'));

  for (size_t i = safe.size(); i > 0; --i) {
    const unsigned c = Unit(safe[i - 1]);
    if (c != ' ' && c != '.') break;
    safe[i - 1] = static_cast<Ch>('_');
  }
  return safe;
}

}  // namespace ve_transfer

#endif  // VE_HOST_SAFE_NAME_H_
