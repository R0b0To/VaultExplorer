// Progress and cancellation of the split / join helpers (xfer/), routed through the engine hooks
// (engine_hooks.h): the same VE_EVENT_SPLITJOIN_PROGRESS events and op-id cancellation the
// single-file encryption tool uses, on Android (JNI -> SplitJoinProgressBridge /
// SplitJoinCancellation) and on desktop (the event queue and ve_op_cancel) alike.
//
// Lives here and not in xfer/ because xfer_core stays free of anything platform-shaped.
#pragma once

#include "../xfer/xfer_io.h"
#include "engine_hooks.h"

class EngineXferObserver final : public xfer::Observer {
public:
    // opId <= 0: no progress, never cancelled.
    explicit EngineXferObserver(int opId) : opId_(opId) {}

    void onProgress(uint64_t done, uint64_t total) override {
        if (opId_ > 0) reportSplitJoinProgress(opId_, done, total);
    }
    bool cancelled() override { return opId_ > 0 && isSplitJoinCancelled(opId_); }

private:
    int opId_;
};
