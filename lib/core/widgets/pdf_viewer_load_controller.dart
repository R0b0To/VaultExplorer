import 'package:flutter/services.dart' show PlatformException;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_pdf_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'pdf_viewer_load_controller.g.dart';

/// Channel error code the native side uses when the isolated renderer process crashed, hung or was killed.
/// Keep in sync with CODE_RENDERER_CRASHED in PdfViewerHandlers.kt.
const String kPdfRendererCrashedCode = 'PDF_RENDERER_CRASHED';

/// Channel error code for an encrypted document opened without its password (desktop).
const String kPdfPasswordRequiredCode = 'PDF_PASSWORD_REQUIRED';

/// True for a failure that means the isolated renderer process itself went away (as opposed to "this page or
/// file is bad").
bool isPdfRendererCrash(Object error) =>
    error is PlatformException && error.code == kPdfRendererCrashedCode;

/// The text for a failed open. Always a fixed string: error text from the renderer, and anything that could
/// carry a path or file name, is never shown.
String _failureMessage(Object error, AppLocalizations l10n) =>
    isPdfRendererCrash(error)
        ? l10n.pdfViewerRendererCrashed
        : l10n.pdfViewerSecureSandboxFailed;

class PdfViewerLoadState {
  final bool isLoading;
  final bool hasError;
  final String errorMessage;
  final int? handle;
  final int pageCount;

  /// The document is encrypted: ask for its password and open again.
  final bool needsPassword;

  /// The password just given was not the right one.
  final bool passwordRejected;

  const PdfViewerLoadState({
    this.isLoading = true,
    this.hasError = false,
    this.errorMessage = '',
    this.handle,
    this.pageCount = 0,
    this.needsPassword = false,
    this.passwordRejected = false,
  });

  bool get isReady =>
      !isLoading && !hasError && handle != null && pageCount > 0;
}

@riverpod
class PdfViewerLoad extends _$PdfViewerLoad {
  // Captured once in build() -- Riverpod disallows calling ref.read() from
  // inside a ref.onDispose() callback body ("Cannot use Ref or modify other
  // providers inside life-cycles/selectors"), so the API instance has to be
  // grabbed during build()'s own synchronous execution and stashed on the
  // notifier instance for the dispose closure (and every other method) to
  // reuse. Safe because vaultPdfApiProvider is a keepAlive singleton-style
  // wrapper -- the same instance for the life of the app either way.
  late final VaultPdfApi _api;
  int? _handle;

  @override
  PdfViewerLoadState build(String identityKey) {
    _api = ref.read(vaultPdfApiProvider);
    _handle = null;
    ref.onDispose(() {
      final handle = _handle;
      if (handle != null) {
        _api.closePdf(handle);
      }
    });
    return const PdfViewerLoadState();
  }

  Future<void> openVaultPdf(
    MountedContainer container,
    String pdfPath,
    AppLocalizations l10n, {
    String? password,
  }) async {
    if (password != null) state = const PdfViewerLoadState();
    try {
      final result = await _api.openPdf(
        container,
        pdfPath,
        password: password,
      );
      if (!ref.mounted) return;
      if (result.pageCount <= 0) {
        _handle = null;
        state = PdfViewerLoadState(
          isLoading: false,
          hasError: true,
          errorMessage: l10n.pdfViewerFileEmpty,
        );
        return;
      }
      _handle = result.handle;
      state = PdfViewerLoadState(
        handle: result.handle,
        pageCount: result.pageCount,
        isLoading: false,
      );
    } catch (e) {
      if (!ref.mounted) return;
      _handle = null;
      state = _failedState(e, l10n, password);
    }
  }

  PdfViewerLoadState _failedState(Object error, AppLocalizations l10n, String? password) {
    if (error is PlatformException && error.code == kPdfPasswordRequiredCode) {
      return PdfViewerLoadState(
        isLoading: false,
        needsPassword: true,
        passwordRejected: password != null,
      );
    }
    return PdfViewerLoadState(
      isLoading: false,
      hasError: true,
      errorMessage: _failureMessage(error, l10n),
    );
  }

  Future<void> openLocalPdf(String localUri, AppLocalizations l10n, {String? password}) async {
    if (password != null) state = const PdfViewerLoadState();
    try {
      final result = await _api.openLocalPdf(localUri, password: password);
      if (!ref.mounted) return;
      if (result.pageCount <= 0) {
        _handle = null;
        state = PdfViewerLoadState(
          isLoading: false,
          hasError: true,
          errorMessage: l10n.pdfViewerFileEmpty,
        );
        return;
      }
      _handle = result.handle;
      state = PdfViewerLoadState(
        handle: result.handle,
        pageCount: result.pageCount,
        isLoading: false,
      );
    } catch (e) {
      if (!ref.mounted) return;
      _handle = null;
      state = _failedState(e, l10n, password);
    }
  }

  /// The isolated renderer died while the document was open (a crafted PDF can do that to PDFium). The native
  /// side has already torn the process and handle down; this only turns the viewer into an error screen so the
  /// app keeps running and the user is told what happened.
  void markRendererCrashed(AppLocalizations l10n) {
    if (!ref.mounted) return;
    state = PdfViewerLoadState(
      isLoading: false,
      hasError: true,
      errorMessage: l10n.pdfViewerRendererCrashed,
    );
  }

  void setNoSourceError(String message) {
    state = PdfViewerLoadState(
      isLoading: false,
      hasError: true,
      errorMessage: message,
    );
  }
}