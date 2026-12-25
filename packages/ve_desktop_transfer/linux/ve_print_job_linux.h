#ifndef VE_PRINT_JOB_LINUX_H_
#define VE_PRINT_JOB_LINUX_H_

#include <gtk/gtk.h>

#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>

namespace ve_transfer {

enum class PrintOutcome { kPrinted, kCancelled, kFailed };

// Answers a page request with a PNG, or with null to stop the job.
using PrintPageReply = std::function<void(const uint8_t* png, size_t length)>;

// Asks for page [page] (0-based) as a picture fitting [width] x [height] pixels of the printable area.
using PrintPageRequest = std::function<void(int page, int width, int height, PrintPageReply reply)>;

struct PrintJobRequest {
  std::string job_name;
  int page_count = 0;
  int current_page = 0;
  std::string export_path;  // tests only: write a PDF here instead of showing the dialog
};

// Shows the system print dialog and prints the pages the person picks, asking for each as it is needed, so no copy of
// the document is staged by the app. [done] is called exactly once, on the GTK thread. One job at a time.
void RunPrintJobLinux(GtkWindow* parent,
                      const PrintJobRequest& job,
                      PrintPageRequest request,
                      std::function<void(PrintOutcome)> done);

}  // namespace ve_transfer

#endif  // VE_PRINT_JOB_LINUX_H_
