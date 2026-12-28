#ifndef VE_DESKTOP_TRANSFER_SHARE_WIN_H_
#define VE_DESKTOP_TRANSFER_SHARE_WIN_H_

#include <windows.h>

#include <atomic>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "ve_engine_bridge_win.h"
#include "ve_transfer_callbacks_win.h"

namespace ve_transfer {

// Opens Windows' native Share Sheet (IDataTransferManagerInterop) for a top-level window.
//
// Two steps on two threads (matching rustyfiles' rf-win::share):
//   1. A worker thread stages encrypted vault items (when vol_id >= 0) and resolves every path
//      into a WinRT StorageFile / StorageFolder without pumping the UI message loop.
//   2. The UI thread attaches the agile storage-item list to the window's DataTransferManager
//      and calls ShowShareUIForWindow outside Flutter's synchronous method-call frame.
class VeShareWin {
 public:
  VeShareWin();
  ~VeShareWin();

  VeShareWin(const VeShareWin&) = delete;
  VeShareWin& operator=(const VeShareWin&) = delete;

  using UiPoster = std::function<void(std::function<void()>)>;
  using DoneCallback = std::function<void(bool)>;

  void StartShare(HWND owner_hwnd,
                  std::shared_ptr<TransferBatch> batch,
                  std::string title_utf8,
                  const EngineBridgeWin* bridge,
                  TransferCallbacksWin* callbacks,
                  UiPoster post_ui,
                  DoneCallback done);

  // Removes any registered DataRequested handlers and cancels/joins in-flight worker threads.
  // Call on the UI thread before destroying the owning plugin's engine/callbacks.
  void Shutdown();

 private:
  struct Impl;
  struct WorkerEntry {
    std::weak_ptr<TransferBatch> batch;
    std::shared_ptr<std::atomic<bool>> finished;
    std::thread thread;
  };

  void PruneFinishedWorkers();

  std::unique_ptr<Impl> impl_;
  std::shared_ptr<std::atomic<bool>> alive_;
  std::mutex workers_mu_;
  std::vector<WorkerEntry> workers_;
  bool shut_down_ = false;
};

}  // namespace ve_transfer

#endif  // VE_DESKTOP_TRANSFER_SHARE_WIN_H_
