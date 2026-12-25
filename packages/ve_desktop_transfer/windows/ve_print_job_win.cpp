#include "ve_print_job_win.h"

// commdlg.h declares PrintDlgExW only once COM's headers are in.
#include <objbase.h>

#include <commdlg.h>
#include <wincodec.h>

#include <algorithm>
#include <memory>
#include <utility>

namespace ve_transfer {
namespace {

// Printers go to 600 dpi and beyond; a page picture does not need to.
constexpr int kMaxRenderDpi = 300;
constexpr DWORD kMaxRanges = 16;

bool g_print_active = false;

struct Job {
  HDC dc = nullptr;
  bool document_started = false;
  std::vector<int> pages;
  size_t next = 0;
  int dpi_x = 1, dpi_y = 1;
  int render_dpi_x = 1, render_dpi_y = 1;
  PrintPageRequest request;
  std::function<void(PrintOutcome)> done;

  ~Job() { Close(); }

  // Anything still open here was not finished, so it is thrown away rather than printed.
  void Close() {
    if (dc == nullptr) return;
    if (document_started) AbortDoc(dc);
    DeleteDC(dc);
    dc = nullptr;
    document_started = false;
  }
};

using JobPtr = std::shared_ptr<Job>;

void Finish(const JobPtr& job, PrintOutcome outcome) {
  if (!job->done) return;
  job->Close();
  g_print_active = false;
  const auto done = std::move(job->done);
  job->done = nullptr;
  done(outcome);
}

template <typename T>
struct Release {
  void operator()(T* p) const { p->Release(); }
};
template <typename T>
using Com = std::unique_ptr<T, Release<T>>;

// The PNG as top-down BGRA.
bool Decode(const std::vector<uint8_t>& png, std::vector<uint8_t>& pixels, UINT& width, UINT& height) {
  IWICImagingFactory* raw_factory = nullptr;
  if (FAILED(CoCreateInstance(CLSID_WICImagingFactory, nullptr, CLSCTX_INPROC_SERVER, IID_IWICImagingFactory,
                              reinterpret_cast<void**>(&raw_factory)))) {
    return false;
  }
  const Com<IWICImagingFactory> factory(raw_factory);
  IWICStream* raw_stream = nullptr;
  if (FAILED(factory->CreateStream(&raw_stream))) return false;
  const Com<IWICStream> stream(raw_stream);
  if (FAILED(stream->InitializeFromMemory(const_cast<BYTE*>(png.data()), static_cast<DWORD>(png.size())))) {
    return false;
  }
  IWICBitmapDecoder* raw_decoder = nullptr;
  if (FAILED(factory->CreateDecoderFromStream(stream.get(), nullptr, WICDecodeMetadataCacheOnDemand, &raw_decoder))) {
    return false;
  }
  const Com<IWICBitmapDecoder> decoder(raw_decoder);
  IWICBitmapFrameDecode* raw_frame = nullptr;
  if (FAILED(decoder->GetFrame(0, &raw_frame))) return false;
  const Com<IWICBitmapFrameDecode> frame(raw_frame);
  IWICFormatConverter* raw_converter = nullptr;
  if (FAILED(factory->CreateFormatConverter(&raw_converter))) return false;
  const Com<IWICFormatConverter> converter(raw_converter);
  if (FAILED(converter->Initialize(frame.get(), GUID_WICPixelFormat32bppBGRA, WICBitmapDitherTypeNone, nullptr, 0.0,
                                   WICBitmapPaletteTypeCustom))) {
    return false;
  }
  if (FAILED(converter->GetSize(&width, &height)) || width == 0 || height == 0 || width > 20000 || height > 20000) {
    return false;
  }
  pixels.resize(static_cast<size_t>(width) * height * 4);
  return SUCCEEDED(converter->CopyPixels(nullptr, width * 4, static_cast<UINT>(pixels.size()), pixels.data()));
}

bool DrawPage(const Job& job, const std::vector<uint8_t>& png) {
  std::vector<uint8_t> pixels;
  UINT width = 0, height = 0;
  if (!Decode(png, pixels, width, height)) return false;
  if (StartPage(job.dc) <= 0) return false;

  BITMAPINFO info{};
  info.bmiHeader.biSize = sizeof(info.bmiHeader);
  info.bmiHeader.biWidth = static_cast<LONG>(width);
  info.bmiHeader.biHeight = -static_cast<LONG>(height);  // top-down
  info.bmiHeader.biPlanes = 1;
  info.bmiHeader.biBitCount = 32;
  info.bmiHeader.biCompression = BI_RGB;

  // The DC's origin is the corner of the printable area; the page is centred in it.
  const int to_width = MulDiv(static_cast<int>(width), job.dpi_x, job.render_dpi_x);
  const int to_height = MulDiv(static_cast<int>(height), job.dpi_y, job.render_dpi_y);
  SetStretchBltMode(job.dc, HALFTONE);
  SetBrushOrgEx(job.dc, 0, 0, nullptr);
  const bool drawn =
      StretchDIBits(job.dc, (GetDeviceCaps(job.dc, HORZRES) - to_width) / 2,
                    (GetDeviceCaps(job.dc, VERTRES) - to_height) / 2, to_width, to_height, 0, 0,
                    static_cast<int>(width), static_cast<int>(height), pixels.data(), &info, DIB_RGB_COLORS,
                    SRCCOPY) != static_cast<int>(GDI_ERROR);
  return EndPage(job.dc) > 0 && drawn;
}

void NextPage(const JobPtr& job) {
  if (job->next >= job->pages.size()) {
    const bool ok = EndDoc(job->dc) > 0;
    job->document_started = false;
    Finish(job, ok ? PrintOutcome::kPrinted : PrintOutcome::kFailed);
    return;
  }
  const int width = MulDiv(GetDeviceCaps(job->dc, HORZRES), job->render_dpi_x, job->dpi_x);
  const int height = MulDiv(GetDeviceCaps(job->dc, VERTRES), job->render_dpi_y, job->dpi_y);
  job->request(job->pages[job->next], width, height, [job](const std::vector<uint8_t>* png) {
    if (job->dc == nullptr) return;
    if (png == nullptr) {
      Finish(job, PrintOutcome::kCancelled);
    } else if (!DrawPage(*job, *png)) {
      Finish(job, PrintOutcome::kFailed);
    } else {
      job->next++;
      NextPage(job);
    }
  });
}

}  // namespace

void RunPrintJobWin(HWND owner,
                    const PrintJobRequest& request,
                    PrintPageRequest page_request,
                    std::function<void(PrintOutcome)> done) {
  if (g_print_active || owner == nullptr || request.page_count <= 0) {
    done(PrintOutcome::kFailed);
    return;
  }
  g_print_active = true;
  const JobPtr job = std::make_shared<Job>();
  job->request = std::move(page_request);
  job->done = std::move(done);

  PRINTPAGERANGE ranges[kMaxRanges] = {};
  PRINTDLGEXW dialog{};
  dialog.lStructSize = sizeof(dialog);
  dialog.hwndOwner = owner;
  // The driver makes the copies (USEDEVMODECOPIES), so each page is asked for once.
  dialog.Flags = PD_RETURNDC | PD_NOSELECTION | PD_USEDEVMODECOPIESANDCOLLATE | PD_ALLPAGES;
  dialog.nMaxPageRanges = kMaxRanges;
  dialog.lpPageRanges = ranges;
  dialog.nMinPage = 1;
  dialog.nMaxPage = static_cast<DWORD>(request.page_count);
  dialog.nStartPage = START_PAGE_GENERAL;
  const HRESULT shown = PrintDlgExW(&dialog);
  if (dialog.hDevMode != nullptr) GlobalFree(dialog.hDevMode);
  if (dialog.hDevNames != nullptr) GlobalFree(dialog.hDevNames);
  job->dc = dialog.hDC;

  if (FAILED(shown)) {
    Finish(job, PrintOutcome::kFailed);
    return;
  }
  if (dialog.dwResultAction != PD_RESULT_PRINT) {
    Finish(job, PrintOutcome::kCancelled);
    return;
  }

  const int last = request.page_count - 1;
  if (dialog.Flags & PD_CURRENTPAGE) {
    job->pages.push_back(std::max(0, std::min(request.current_page, last)));
  } else if (dialog.Flags & PD_PAGENUMS) {
    for (DWORD i = 0; i < dialog.nPageRanges && i < kMaxRanges; i++) {
      const int from = std::max(1, static_cast<int>(ranges[i].nFromPage));
      const int to = std::min(request.page_count, static_cast<int>(ranges[i].nToPage));
      for (int page = from; page <= to; page++) job->pages.push_back(page - 1);
    }
  } else {
    for (int page = 0; page <= last; page++) job->pages.push_back(page);
  }
  if (job->dc == nullptr || job->pages.empty()) {
    Finish(job, PrintOutcome::kFailed);
    return;
  }

  job->dpi_x = std::max(1, GetDeviceCaps(job->dc, LOGPIXELSX));
  job->dpi_y = std::max(1, GetDeviceCaps(job->dc, LOGPIXELSY));
  job->render_dpi_x = std::min(job->dpi_x, kMaxRenderDpi);
  job->render_dpi_y = std::min(job->dpi_y, kMaxRenderDpi);

  DOCINFOW document{};
  document.cbSize = sizeof(document);
  document.lpszDocName = request.job_name.c_str();
  if (StartDocW(job->dc, &document) <= 0) {
    // "Print to PDF" asks for a file name here; closing that is a cancel.
    Finish(job, GetLastError() == ERROR_CANCELLED ? PrintOutcome::kCancelled : PrintOutcome::kFailed);
    return;
  }
  job->document_started = true;
  NextPage(job);
}

}  // namespace ve_transfer
