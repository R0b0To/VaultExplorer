#include "ve_print_job_linux.h"

#include <memory>
#include <utility>

namespace ve_transfer {
namespace {

// The resolution pages are asked for at. Printers go higher; a page picture does not need to.
constexpr double kRenderDpi = 300.0;
constexpr double kPointsPerInch = 72.0;

bool g_print_active = false;

struct Job {
  GtkPrintOperation* operation = nullptr;
  int page_count = 0;
  PrintPageRequest request;
  std::function<void(PrintOutcome)> done;
  bool stopped = false;
  bool failed = false;
  bool finished = false;
};

using JobPtr = std::shared_ptr<Job>;

void Finish(const JobPtr& job, PrintOutcome outcome) {
  if (job->finished) return;
  job->finished = true;
  g_print_active = false;
  // Drops the cycle operation -> signal handlers -> job -> operation.
  g_clear_object(&job->operation);
  if (job->done) job->done(outcome);
}

bool DrawPng(GtkPrintContext* context, const uint8_t* png, size_t length) {
  g_autoptr(GdkPixbufLoader) loader = gdk_pixbuf_loader_new_with_type("png", nullptr);
  if (loader == nullptr) return false;
  const bool written = gdk_pixbuf_loader_write(loader, png, length, nullptr);
  const bool closed = gdk_pixbuf_loader_close(loader, nullptr);
  GdkPixbuf* picture = gdk_pixbuf_loader_get_pixbuf(loader);
  if (!written || !closed || picture == nullptr) return false;

  cairo_t* cr = gtk_print_context_get_cairo_context(context);
  const double scale = kPointsPerInch / kRenderDpi;
  const double width = gdk_pixbuf_get_width(picture) * scale;
  const double height = gdk_pixbuf_get_height(picture) * scale;
  cairo_save(cr);
  cairo_translate(cr, (gtk_print_context_get_width(context) - width) / 2,
                  (gtk_print_context_get_height(context) - height) / 2);
  cairo_scale(cr, scale, scale);
  gdk_cairo_set_source_pixbuf(cr, picture, 0, 0);
  cairo_paint(cr);
  cairo_restore(cr);
  return true;
}

void OnBeginPrint(GtkPrintOperation* operation, GtkPrintContext*, gpointer data) {
  const JobPtr& job = *static_cast<JobPtr*>(data);
  gtk_print_operation_set_n_pages(operation, job->page_count);
}

void OnDrawPage(GtkPrintOperation* operation, GtkPrintContext* context, gint page, gpointer data) {
  const JobPtr job = *static_cast<JobPtr*>(data);
  if (job->stopped) return;
  // The picture comes back later; GTK waits for draw_page_finish.
  gtk_print_operation_set_defer_drawing(operation);
  const int width = static_cast<int>(gtk_print_context_get_width(context) * kRenderDpi / kPointsPerInch);
  const int height = static_cast<int>(gtk_print_context_get_height(context) * kRenderDpi / kPointsPerInch);
  std::shared_ptr<GtkPrintContext> held(GTK_PRINT_CONTEXT(g_object_ref(context)),
                                        [](GtkPrintContext* c) { g_object_unref(c); });
  job->request(page, width, height, [job, held](const uint8_t* png, size_t length) {
    if (job->operation == nullptr) return;
    // Finishing may end the job and release the operation under this call.
    g_autoptr(GtkPrintOperation) running = GTK_PRINT_OPERATION(g_object_ref(job->operation));
    const bool drawn = png != nullptr && DrawPng(held.get(), png, length);
    if (!drawn) {
      job->stopped = true;
      job->failed = png != nullptr;
      gtk_print_operation_cancel(running);
    }
    gtk_print_operation_draw_page_finish(running);
  });
}

void OnDone(GtkPrintOperation*, GtkPrintOperationResult result, gpointer data) {
  const JobPtr job = *static_cast<JobPtr*>(data);
  if (job->failed || result == GTK_PRINT_OPERATION_RESULT_ERROR) {
    Finish(job, PrintOutcome::kFailed);
  } else if (job->stopped || result != GTK_PRINT_OPERATION_RESULT_APPLY) {
    Finish(job, PrintOutcome::kCancelled);
  } else {
    Finish(job, PrintOutcome::kPrinted);
  }
}

// GTK's own preview writes the pages to a file and hands it to another program. Nothing of the sort happens here.
gboolean OnPreview(GtkPrintOperation*,
                   GtkPrintOperationPreview* preview,
                   GtkPrintContext*,
                   GtkWindow*,
                   gpointer) {
  gtk_print_operation_preview_end_preview(preview);
  return TRUE;
}

// Takes the Preview button (see OnPreview) off the dialog that is now open.
void HidePreviewButton() {
  GList* windows = gtk_window_list_toplevels();
  for (GList* l = windows; l != nullptr; l = l->next) {
    if (g_strcmp0(G_OBJECT_TYPE_NAME(l->data), "GtkPrintUnixDialog") != 0) continue;
    GParamSpec* spec = g_object_class_find_property(G_OBJECT_GET_CLASS(l->data), "manual-capabilities");
    if (spec == nullptr || !G_IS_PARAM_SPEC_FLAGS(spec)) continue;
    const GFlagsValue* preview = g_flags_get_value_by_nick(G_PARAM_SPEC_FLAGS(spec)->flags_class, "preview");
    if (preview == nullptr) continue;
    guint capabilities = 0;
    g_object_get(l->data, "manual-capabilities", &capabilities, nullptr);
    g_object_set(l->data, "manual-capabilities", capabilities & ~preview->value, nullptr);
  }
  g_list_free(windows);
}

void Connect(GtkPrintOperation* operation, const char* signal, GCallback callback, const JobPtr& job) {
  g_signal_connect_data(
      operation, signal, callback, new JobPtr(job),
      [](gpointer data, GClosure*) { delete static_cast<JobPtr*>(data); }, static_cast<GConnectFlags>(0));
}

}  // namespace

void RunPrintJobLinux(GtkWindow* parent,
                      const PrintJobRequest& request,
                      PrintPageRequest page_request,
                      std::function<void(PrintOutcome)> done) {
  if (g_print_active || request.page_count <= 0) {
    done(PrintOutcome::kFailed);
    return;
  }
  g_print_active = true;

  JobPtr job = std::make_shared<Job>();
  job->operation = gtk_print_operation_new();
  job->page_count = request.page_count;
  job->request = std::move(page_request);
  job->done = std::move(done);
  g_autoptr(GtkPrintOperation) operation = GTK_PRINT_OPERATION(g_object_ref(job->operation));

  gtk_print_operation_set_job_name(operation, request.job_name.c_str());
  gtk_print_operation_set_current_page(operation, request.current_page);
  gtk_print_operation_set_unit(operation, GTK_UNIT_POINTS);
  gtk_print_operation_set_embed_page_setup(operation, TRUE);
  gtk_print_operation_set_allow_async(operation, TRUE);
  Connect(operation, "begin-print", G_CALLBACK(OnBeginPrint), job);
  Connect(operation, "draw-page", G_CALLBACK(OnDrawPage), job);
  Connect(operation, "done", G_CALLBACK(OnDone), job);
  g_signal_connect(operation, "preview", G_CALLBACK(OnPreview), nullptr);

  GtkPrintOperationAction action = GTK_PRINT_OPERATION_ACTION_PRINT_DIALOG;
  if (!request.export_path.empty()) {
    gtk_print_operation_set_export_filename(operation, request.export_path.c_str());
    action = GTK_PRINT_OPERATION_ACTION_EXPORT;
  }
  const GtkPrintOperationResult result = gtk_print_operation_run(operation, action, parent, nullptr);
  if (result == GTK_PRINT_OPERATION_RESULT_ERROR) {
    Finish(job, PrintOutcome::kFailed);
  } else if (result == GTK_PRINT_OPERATION_RESULT_IN_PROGRESS) {
    HidePreviewButton();
  }
}

}  // namespace ve_transfer
