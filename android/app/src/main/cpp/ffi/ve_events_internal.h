// Events the FFI layer itself raises (as opposed to the engine hooks in platform/engine_hooks.h, which each front-end
// implements). Implemented in ve_callbacks.cpp.
#pragma once

#include <cstdint>

// VE_EVENT_MEDIA_PROGRESS: how far a media cut / waveform has got, in millionths, and which part of the work it is
// (0 = decoding or cutting, 1 = writing a finished file into the vault). Latest wins. op_id <= 0: no event.
void veReportMediaProgress(int opId, int phase, int64_t millionths);
