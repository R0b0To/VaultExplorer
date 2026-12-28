cmake_minimum_required(VERSION 3.10)
set(PROJECT_NAME "ve_desktop_transfer")
project(${PROJECT_NAME} LANGUAGES CXX)

set(PLUGIN_NAME "ve_desktop_transfer_plugin")

add_library(${PLUGIN_NAME} SHARED
  "ve_desktop_transfer_plugin.cc"
  "ve_engine_bridge_linux.cc"
  "ve_dnd_linux.cc"
  "ve_clipboard_linux.cc"
  "ve_print_job_linux.cc"
  "ve_share_linux.cc"
)

find_package(PkgConfig QUIET)
if(PkgConfig_FOUND)
  pkg_check_modules(GIO_UNIX QUIET IMPORTED_TARGET gio-unix-2.0)
endif()

apply_standard_settings(${PLUGIN_NAME})
set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
if(GIO_UNIX_FOUND)
  target_compile_definitions(${PLUGIN_NAME} PRIVATE VE_HAVE_GIO_UNIX=1)
endif()
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(${PLUGIN_NAME} PRIVATE
  flutter
  PkgConfig::GTK
  ${CMAKE_DL_LIBS}
  pthread)
if(GIO_UNIX_FOUND)
  target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::GIO_UNIX)
endif()

set(ve_desktop_transfer_bundled_libraries
  ""
  PARENT_SCOPE
)
