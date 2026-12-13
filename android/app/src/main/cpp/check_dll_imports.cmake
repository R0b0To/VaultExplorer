# Usage: cmake -DOBJDUMP=<objdump> -DDLL=<file> -P check_dll_imports.cmake
# Fails when DLL imports a library that sits next to the toolchain (MSYS2's ucrt64/bin). Such a DLL loads only while
# that folder is on PATH: it works when started by scripts/build_windows.ps1 and nowhere else.
execute_process(COMMAND "${OBJDUMP}" -p "${DLL}" OUTPUT_VARIABLE dump RESULT_VARIABLE result)
if(NOT result EQUAL 0)
    message(FATAL_ERROR "Could not read the imports of ${DLL}")
endif()
get_filename_component(toolchain_bin "${OBJDUMP}" DIRECTORY)

string(REGEX MATCHALL "DLL Name: [^\r\n]+" imports "${dump}")
set(foreign "")
foreach(line IN LISTS imports)
    string(REGEX REPLACE "^DLL Name: " "" name "${line}")
    string(STRIP "${name}" name)
    if(EXISTS "${toolchain_bin}/${name}")
        set(foreign "${foreign} ${name}")
    endif()
endforeach()

if(foreign)
    message(FATAL_ERROR "${DLL} depends on toolchain DLLs:${foreign}")
endif()
