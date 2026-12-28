#include "ve_share_win.h"

#include <objbase.h>

// C++/WinRT and Shell interop headers are noisy at the plugin's /W4 /WX level.
#pragma warning(push, 0)
#include <shobjidl_core.h>
#include <unknwn.h>
#include <winrt/Windows.ApplicationModel.DataTransfer.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Storage.h>
#include <winrt/base.h>
#pragma warning(pop)

#include <algorithm>
#include <utility>

namespace ve_transfer {

namespace {

using winrt::Windows::ApplicationModel::DataTransfer::DataPackageOperation;
using winrt::Windows::ApplicationModel::DataTransfer::DataRequestedEventArgs;
using winrt::Windows::ApplicationModel::DataTransfer::DataTransferManager;
using winrt::Windows::ApplicationModel::DataTransfer::IDataTransferManager;
using winrt::Windows::ApplicationModel::DataTransfer::OperationCompletedEventArgs;
using winrt::Windows::Foundation::Collections::IIterable;
using winrt::Windows::Storage::IStorageItem;
using winrt::Windows::Storage::StorageFile;
using winrt::Windows::Storage::StorageFolder;

std::wstring NormalizeWindowsPath(const std::wstring& raw) {
  if (raw.empty()) return std::wstring();
  std::wstring replaced = raw;
  std::replace(replaced.begin(), replaced.end(), L'/', L'\\');

  DWORD needed = GetFullPathNameW(replaced.c_str(), 0, nullptr, nullptr);
  if (needed > 0) {
    std::wstring full(needed, L'\0');
    const DWORD written =
        GetFullPathNameW(replaced.c_str(), needed, &full[0], nullptr);
    if (written > 0 && written < needed) {
      full.resize(written);
      replaced = std::move(full);
    }
  }
  while (replaced.size() > 3 && replaced.back() == L'\\') {
    replaced.pop_back();
  }
  return replaced;
}

std::wstring DefaultTitle(const std::string& title_utf8,
                          const std::vector<TransferItemSpec>& items) {
  if (!title_utf8.empty()) return Utf8ToWide(title_utf8);
  if (items.size() == 1) {
    if (!items[0].name.empty()) return Utf8ToWide(items[0].name);
  }
  return std::to_wstring(items.size()) + L" items";
}

struct PreparedShareItem {
  std::wstring path;
  bool is_dir = false;
};

struct RegisteredManager {
  DataTransferManager manager{nullptr};
  winrt::event_token token{};
};

void LogShareError(const wchar_t* stage, winrt::hresult hr) {
  wchar_t buf[160];
  wsprintfW(buf, L"[ve_desktop_transfer] share %s failed: 0x%08X\n",
            stage, static_cast<unsigned int>(hr.value));
  OutputDebugStringW(buf);
}

}  // namespace

struct VeShareWin::Impl {
  // Owned and accessed exclusively on the UI thread.
  std::map<HWND, RegisteredManager> managers;

  void RemoveDeadManagers() {
    for (auto it = managers.begin(); it != managers.end();) {
      if (!IsWindow(it->first)) {
        try {
          if (it->second.manager) {
            it->second.manager.DataRequested(it->second.token);
          }
        } catch (const winrt::hresult_error&) {
        }
        it = managers.erase(it);
      } else {
        ++it;
      }
    }
  }

  void RemoveManagerFor(HWND hwnd) {
    const auto it = managers.find(hwnd);
    if (it == managers.end()) return;
    try {
      if (it->second.manager) {
        it->second.manager.DataRequested(it->second.token);
      }
    } catch (const winrt::hresult_error&) {
    }
    managers.erase(it);
  }

  void ClearAll() {
    for (auto& kv : managers) {
      try {
        if (kv.second.manager) {
          kv.second.manager.DataRequested(kv.second.token);
        }
      } catch (const winrt::hresult_error&) {
      }
    }
    managers.clear();
  }
};

VeShareWin::VeShareWin()
    : impl_(std::make_unique<Impl>()),
      alive_(std::make_shared<std::atomic<bool>>(true)) {}

VeShareWin::~VeShareWin() {
  Shutdown();
}

void VeShareWin::PruneFinishedWorkers() {
  std::lock_guard<std::mutex> lock(workers_mu_);
  for (auto it = workers_.begin(); it != workers_.end();) {
    if (it->finished->load()) {
      if (it->thread.joinable()) it->thread.join();
      it = workers_.erase(it);
    } else {
      ++it;
    }
  }
}

void VeShareWin::Shutdown() {
  std::vector<WorkerEntry> to_join;
  {
    std::lock_guard<std::mutex> lock(workers_mu_);
    if (shut_down_) return;
    shut_down_ = true;
    alive_->store(false);
    to_join.swap(workers_);
  }
  for (auto& entry : to_join) {
    if (auto b = entry.batch.lock()) {
      b->cancelled.store(true);
    }
  }
  for (auto& entry : to_join) {
    if (entry.thread.joinable()) {
      entry.thread.join();
    }
  }
  if (impl_) {
    impl_->ClearAll();
  }
}

void VeShareWin::StartShare(HWND owner_hwnd,
                            std::shared_ptr<TransferBatch> batch,
                            std::string title_utf8,
                            const EngineBridgeWin* bridge,
                            TransferCallbacksWin* callbacks,
                            UiPoster post_ui,
                            DoneCallback done) {
  if (!owner_hwnd || !IsWindow(owner_hwnd) || !batch || batch->items.empty() || !done) {
    if (done) done(false);
    return;
  }

  PruneFinishedWorkers();

  auto finished = std::make_shared<std::atomic<bool>>(false);
  auto alive = alive_;
  std::wstring title = DefaultTitle(title_utf8, batch->items);
  std::string batch_id = batch->batch_id;
  bool track_batch_completion = batch->vol_id >= 0;

  std::lock_guard<std::mutex> lock(workers_mu_);
  if (shut_down_) {
    done(false);
    return;
  }

  Impl* impl = impl_.get();
  std::thread worker([=]() {
    struct FinishGuard {
      std::shared_ptr<std::atomic<bool>> flag;
      ~FinishGuard() { flag->store(true); }
    } finish_guard{finished};

    // Make sure this worker joins the process MTA so blocking WinRT .get()
    // calls work safely without pumping a window message loop.
    CO_MTA_USAGE_COOKIE mta_cookie = nullptr;
    const HRESULT mta_hr = CoIncrementMTAUsage(&mta_cookie);
    struct MtaGuard {
      CO_MTA_USAGE_COOKIE cookie;
      ~MtaGuard() {
        if (cookie != nullptr) CoDecrementMTAUsage(cookie);
      }
    } mta_guard{SUCCEEDED(mta_hr) ? mta_cookie : nullptr};

    if (!alive->load()) return;

    std::vector<PreparedShareItem> resolved_paths;
    if (batch->vol_id >= 0) {
      if (!bridge) {
        if (alive->load()) post_ui([done]() { done(false); });
        return;
      }
      std::vector<std::string> staged_utf8;
      if (!bridge->StageBatch(batch.get(), &staged_utf8) || staged_utf8.empty()) {
        if (alive->load()) post_ui([done]() { done(false); });
        return;
      }
      if (callbacks && alive->load()) {
        callbacks->PostBatchRealized(batch->batch_id, staged_utf8);
      }
      for (const std::string& p : staged_utf8) {
        resolved_paths.push_back(PreparedShareItem{NormalizeWindowsPath(Utf8ToWide(p)), false});
      }
    } else {
      for (const auto& item : batch->items) {
        if (item.local_path.empty()) continue;
        resolved_paths.push_back(
            PreparedShareItem{NormalizeWindowsPath(Utf8ToWide(item.local_path)), item.is_dir});
      }
    }

    if (resolved_paths.empty() || !alive->load()) {
      if (alive->load()) post_ui([done]() { done(false); });
      return;
    }

    winrt::agile_ref<IIterable<IStorageItem>> agile_items{nullptr};
    try {
      auto items = winrt::single_threaded_vector<IStorageItem>();
      for (const auto& entry : resolved_paths) {
        if (!alive->load()) return;
        const DWORD attrs = GetFileAttributesW(entry.path.c_str());
        if (attrs == INVALID_FILE_ATTRIBUTES) {
          OutputDebugStringW(L"[ve_desktop_transfer] share item does not exist\n");
          if (alive->load()) post_ui([done]() { done(false); });
          return;
        }
        const bool is_dir = (attrs & FILE_ATTRIBUTE_DIRECTORY) != 0;
        winrt::hstring hpath(entry.path);
        IStorageItem storage_item{nullptr};
        if (is_dir) {
          storage_item = StorageFolder::GetFolderFromPathAsync(hpath).get();
        } else {
          storage_item = StorageFile::GetFileFromPathAsync(hpath).get();
        }
        items.Append(storage_item);
      }
      if (items.Size() == 0) {
        if (alive->load()) post_ui([done]() { done(false); });
        return;
      }
      agile_items = winrt::agile_ref<IIterable<IStorageItem>>(items);
    } catch (const winrt::hresult_error& err) {
      LogShareError(L"prepare", err.code());
      if (alive->load()) post_ui([done]() { done(false); });
      return;
    }

    if (!alive->load()) return;

    post_ui([impl, alive, owner_hwnd, agile_items, title, callbacks, batch_id,
             track_batch_completion, done]() {
      if (!alive->load() || !IsWindow(owner_hwnd)) {
        done(false);
        return;
      }
      try {
        impl->RemoveDeadManagers();
        auto interop =
            winrt::get_activation_factory<DataTransferManager, IDataTransferManagerInterop>();
        DataTransferManager manager{nullptr};
        winrt::check_hresult(interop->GetForWindow(
            owner_hwnd, winrt::guid_of<IDataTransferManager>(), winrt::put_abi(manager)));

        impl->RemoveManagerFor(owner_hwnd);

        const winrt::event_token token = manager.DataRequested(
            [alive, agile_items, title, callbacks, batch_id, track_batch_completion](
                DataTransferManager const&, DataRequestedEventArgs const& args) {
              if (!alive->load()) return;
              try {
                auto data = args.Request().Data();
                data.Properties().Title(winrt::hstring(title));
                data.SetStorageItems(agile_items.get(), true);
                if (track_batch_completion && callbacks != nullptr) {
                  data.OperationCompleted(
                      [alive, callbacks, batch_id](
                          auto const&, OperationCompletedEventArgs const& op_args) {
                        if (!alive->load()) return;
                        const bool ok = op_args.Operation() != DataPackageOperation::None;
                        callbacks->PostBatchTransferFinished(batch_id, ok, false);
                      });
                }
              } catch (const winrt::hresult_error& err) {
                LogShareError(L"data_requested", err.code());
                try {
                  args.Request().FailWithDisplayText(err.message());
                } catch (const winrt::hresult_error&) {
                }
              }
            });

        impl->managers[owner_hwnd] = RegisteredManager{manager, token};
        winrt::check_hresult(interop->ShowShareUIForWindow(owner_hwnd));
        done(true);
      } catch (const winrt::hresult_error& err) {
        LogShareError(L"show", err.code());
        impl->RemoveManagerFor(owner_hwnd);
        done(false);
      }
    });
  });

  workers_.push_back(WorkerEntry{batch, finished, std::move(worker)});
}

}  // namespace ve_transfer
