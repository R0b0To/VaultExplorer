# ─────────────────────────────────────────────────────────────────────────
# Desktop PDF renderer: ve_pdf_renderer(.exe) and the PDFium it loads at run time.
#
# Included only when VAULTEXPLORER_DESKTOP is ON. Android fetches, compiles and ships none of this: it renders PDFs
# with the platform's own PDFium (androidx.pdf, or PdfRenderer in an isolated process).
#
# PDFium is not built from source here (it needs Chromium's toolchain). It is the prebuilt, V8-free and XFA-free
# build of bblanchon/pdfium-binaries, pinned by version and SHA-256. -DVE_PDFIUM_DIR=<dir> uses an unpacked PDFium of
# your own instead (include/, and lib/libpdfium.so or bin/pdfium.dll); -DVE_WITH_PDF=OFF leaves PDF out, and the app
# then says it cannot open the document.
# ─────────────────────────────────────────────────────────────────────────
option(VE_WITH_PDF "Desktop: build the PDF renderer process (PDFium)" ON)
set(VE_PDFIUM_DIR "" CACHE PATH "Desktop: an unpacked PDFium to use instead of downloading the pinned one")

if(NOT VE_WITH_PDF)
    message(WARNING "VE_WITH_PDF=OFF: building WITHOUT the desktop PDF viewer.")
    return()
endif()

set(VE_PDFIUM_ROOT "${VE_PDFIUM_DIR}")
if(NOT VE_PDFIUM_ROOT)
    if(POLICY CMP0135)
        cmake_policy(SET CMP0135 NEW)  # extracted files get today's date, so a version bump is seen by the build
    endif()
    include(FetchContent)
    if(WIN32 AND CMAKE_SIZEOF_VOID_P EQUAL 8)
        FetchContent_Declare(pdfium_bin
            URL https://github.com/bblanchon/pdfium-binaries/releases/download/chromium%2F8206/pdfium-win-x64.tgz  # v161.0.8206.0
            URL_HASH SHA256=6b24b1d1247e2471ef90042546ec8500bffc3d6948b03c367bc148e87dd45489)
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(x86_64|AMD64|amd64)$")
        FetchContent_Declare(pdfium_bin
            URL https://github.com/bblanchon/pdfium-binaries/releases/download/chromium%2F8206/pdfium-linux-x64.tgz  # v161.0.8206.0
            URL_HASH SHA256=d9a0530e58ba813240eb699ad47c1c699e4dd6f967941b4a76ca1e9e61f38d89)
    elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$")
        FetchContent_Declare(pdfium_bin
            URL https://github.com/bblanchon/pdfium-binaries/releases/download/chromium%2F8206/pdfium-linux-arm64.tgz  # v161.0.8206.0
            URL_HASH SHA256=f45c3e58b3d1a478533ac19fd8a508e19c6bb847a98de6b320c0e51b14628971)
    else()
        message(WARNING "No pinned PDFium for ${CMAKE_SYSTEM_PROCESSOR}: building WITHOUT the desktop PDF viewer "
                        "(pass -DVE_PDFIUM_DIR=<dir>).")
        return()
    endif()
    FetchContent_MakeAvailable(pdfium_bin)
    set(VE_PDFIUM_ROOT "${pdfium_bin_SOURCE_DIR}")
endif()

if(WIN32)
    set(VE_PDFIUM_LIBRARY "${VE_PDFIUM_ROOT}/bin/pdfium.dll")
else()
    set(VE_PDFIUM_LIBRARY "${VE_PDFIUM_ROOT}/lib/libpdfium.so")
endif()
if(NOT EXISTS "${VE_PDFIUM_LIBRARY}")
    message(FATAL_ERROR "PDFium library not found: ${VE_PDFIUM_LIBRARY}")
endif()

# The notices of PDFium and of what is built into it, as one file to ship beside the library.
set(VE_PDFIUM_NOTICES "")
file(GLOB _ve_pdfium_notice_files "${VE_PDFIUM_ROOT}/LICENSE" "${VE_PDFIUM_ROOT}/licenses/*")
foreach(_file IN LISTS _ve_pdfium_notice_files)
    get_filename_component(_name "${_file}" NAME)
    file(READ "${_file}" _text)
    string(APPEND VE_PDFIUM_NOTICES "===== ${_name} =====\n\n${_text}\n\n")
endforeach()
file(WRITE "${CMAKE_BINARY_DIR}/pdfium-licenses.txt" "${VE_PDFIUM_NOTICES}")

# PDFium is loaded with dlopen / LoadLibrary from the executable's own folder, so only its headers are used here.
add_executable(ve_pdf_renderer "${CMAKE_CURRENT_LIST_DIR}/ve_pdf_renderer.cpp")
target_compile_features(ve_pdf_renderer PRIVATE cxx_std_17)
target_include_directories(ve_pdf_renderer PRIVATE "${VE_PDFIUM_ROOT}/include" ${VE_ZLIB_INCLUDE_DIRS})
target_link_libraries(ve_pdf_renderer PRIVATE ${VE_ZLIB_LIB} ${CMAKE_DL_LIBS})
if(WIN32)
    # Self-contained like the engine DLL. No console window: the pipes are inherited either way.
    target_link_libraries(ve_pdf_renderer PRIVATE advapi32)
    target_link_options(ve_pdf_renderer PRIVATE -static -mwindows)
endif()
set_target_properties(ve_pdf_renderer PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
# Both files end up side by side at the top of the build folder, where the bundle's install step picks them up.
add_custom_command(TARGET ve_pdf_renderer POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different "${VE_PDFIUM_LIBRARY}" "$<TARGET_FILE_DIR:ve_pdf_renderer>"
    VERBATIM)
# Every script and CI job builds `--target vaultexplorer`; this way they all get the renderer too.
add_dependencies(vaultexplorer ve_pdf_renderer)
