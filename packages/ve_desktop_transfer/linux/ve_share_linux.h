#ifndef VE_DESKTOP_TRANSFER_SHARE_LINUX_H_
#define VE_DESKTOP_TRANSFER_SHARE_LINUX_H_

#include <gtk/gtk.h>

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "ve_engine_bridge_linux.h"
#include "ve_transfer_callbacks_linux.h"

namespace ve_transfer {

// Presents a native GTK3 share chooser on Linux backed by the desktop's real
// sharing services:
//   - Email (`org.freedesktop.portal.Email` with attachment fds, falling back
//     to `xdg-email --attach`)
//   - Bluetooth (`bluetooth-sendto`)
//   - KDE Connect (`kdeconnect-cli` reachable devices or `kdeconnect-handler`)
//   - Send To (`nautilus-sendto`)
//   - Open with app… (`GtkAppChooserDialog`, for a single regular file)
class VeShareLinux {
 public:
  VeShareLinux();
  ~VeShareLinux();

  VeShareLinux(const VeShareLinux&) = delete;
  VeShareLinux& operator=(const VeShareLinux&) = delete;

  using DoneCallback = std::function<void(bool)>;

  void StartShare(GtkWindow* parent,
                  std::shared_ptr<TransferBatch> batch,
                  std::string title,
                  const EngineBridgeLinux* bridge,
                  TransferCallbacksLinux* callbacks,
                  DoneCallback done);

  // Marks shutdown, cancels in-flight share batches, and joins worker threads.
  // Call on the GTK main thread before destroying engine/callbacks.
  void Shutdown();

 private:
  struct WorkerEntry {
    std::weak_ptr<TransferBatch> batch;
    std::shared_ptr<std::atomic<bool>> finished;
    std::thread thread;
  };

  void PruneFinishedWorkers();

  std::shared_ptr<std::atomic<bool>> alive_;
  std::mutex workers_mu_;
  std::vector<WorkerEntry> workers_;
  bool shut_down_ = false;
};

}  // namespace ve_transfer

#endif  // VE_DESKTOP_TRANSFER_SHARE_LINUX_H_
