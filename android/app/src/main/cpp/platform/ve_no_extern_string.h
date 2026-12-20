// Force-included (-include) into the ZXing sources on MinGW GCC >= 16; see CMakeLists.txt next to
// FetchContent_MakeAvailable(zxing_cpp).
//
// GCC 16's libstdc++ declares `extern template class std::basic_string<char>` for C++20 too (GCC <= 15 only did so for
// C++17 and earlier). A C++20 object that does not inline some std::string member -- ZXing compiles a few files with
// -Os -- then expects that member to come from libstdc++.a, and the static link of the engine DLL fails with
// "undefined reference to std::__cxx11::basic_string<char>::basic_string(basic_string&&)".
//
// Turning the declaration off makes those objects instantiate their own std::string members, which is exactly what
// C++20 code did before GCC 16. It is ABI-neutral (the instantiations are COMDATs) and only affects the objects that
// include this header. -D_GLIBCXX_EXTERN_TEMPLATE=0 does not work: <bits/c++config.h> defines the macro itself.
#pragma once

#include <bits/c++config.h>

#undef _GLIBCXX_EXTERN_TEMPLATE
#define _GLIBCXX_EXTERN_TEMPLATE 0
