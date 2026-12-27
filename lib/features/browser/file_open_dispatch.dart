import 'package:vaultexplorer/core/utils/file_type_utils.dart';

/// What tapping a file in the browser should do next, decided from the
/// file's extension, any saved per-extension preference, and a couple of
/// booleans -- with no I/O, no BuildContext, and no widget state.
///
/// Extracted from `_FileBrowserScreenState._handleFileTap`'s dispatch
/// chain (the "content-open dispatch" cluster flagged but not executed in
/// the original file-browser-screen decomposition; tech-debt audit,
/// Sept 2026 / this pass). This is exactly the kind of logic that's easy
/// to get subtly wrong -- extension normalization already produced one
/// real bug in the neighboring preference-saving code -- and had zero
/// test coverage in its widget-trapped form. As a sealed class, the
/// widget's `switch` over the result is exhaustiveness-checked by the
/// compiler: adding a new [FileOpenAction] variant without updating every
/// call site is a compile error, not a silently-ignored case.
sealed class FileOpenAction {
  const FileOpenAction();
}

class OpenInEditor extends FileOpenAction {
  const OpenInEditor();
}

class OpenInMediaViewer extends FileOpenAction {
  const OpenInMediaViewer();
}

class OpenInPdfViewer extends FileOpenAction {
  const OpenInPdfViewer();
}

class OpenInHtmlViewer extends FileOpenAction {
  const OpenInHtmlViewer();
}

/// Read a comic archive in the in-app comic reader (pages streamed out of the
/// ZIP in memory, zoomable like the image viewer).
///
/// Reached for `.cbz` and, because many of them are really ZIPs, `.cbr`/`.cb7`/
/// `.cbt` too; the caller falls back to the archive browser when the file
/// turns out not to be a plain ZIP (a real RAR, a password-protected archive).
class OpenInComicReader extends FileOpenAction {
  const OpenInComicReader();
}

/// Read an `.epub` in the in-app e-book reader (the local-only WebView in
/// "book mode", chapters served from the book in memory).
class OpenInEpubReader extends FileOpenAction {
  const OpenInEpubReader();
}

/// Read an `.rtf` in the in-app rich-text viewer (parsed and drawn in Dart,
/// read-only). Works for vault files and for device storage alike, since it
/// only needs the file's bytes. A saved `'editor'` preference still wins and
/// shows the raw RTF source in the text editor instead.
class OpenInRtfViewer extends FileOpenAction {
  const OpenInRtfViewer();
}

/// Extensions the comic reader is offered for. Only `.cbz` is certain to be a
/// ZIP; the rest are tried and handed to the archive browser if they are not.
const Set<String> kComicExtensions = {'cbz', 'cbr', 'cb7', 'cbt'};

/// Hand off to a system app -- either the one already remembered for this
/// extension ([packageName] set), or the platform's own app picker
/// ([packageName] null, covering both the "needs a system app for a local
/// file" case and an explicit `'external'` preference).
class OpenWithSystemApp extends FileOpenAction {
  final String? packageName;
  const OpenWithSystemApp({this.packageName});
}

/// Hand the file to the system package installer.
///
/// Reached for an `.apk` only through an explicit choice: the saved
/// `'installer'` preference, or picking "Package installer" in
/// [ShowApkOpenChooser]. Like every other action it sits below the saved
/// preferences, so a user who has explicitly pointed `.apk` at some other
/// app (an APK analyser, a third-party archive viewer) still gets that app.
class InstallApk extends FileOpenAction {
  const InstallApk();
}

/// Browse the file in the app's own archive browser (the same one `.zip`
/// opens in), from where its contents can be viewed and extracted.
///
/// Used for `.apk` -- a ZIP under a different name -- via the saved
/// `'archive'` preference or the [ShowApkOpenChooser] choice. Real archive
/// extensions never come through here: `_handleFileTap` routes those
/// straight to the archive browser before this dispatch runs.
class OpenAsArchive extends FileOpenAction {
  const OpenAsArchive();
}

/// An `.apk` with no saved preference: ask whether to hand it to the system
/// package installer or open it as a ZIP, with a "remember" option. It is
/// both an installable app and a ZIP archive, so neither default is right
/// for everyone.
class ShowApkOpenChooser extends FileOpenAction {
  const ShowApkOpenChooser();
}

/// A file the app's encrypt tool can decrypt (`.vxenc`, `.aes`, `.age`):
/// ask for the password, then view it or decrypt it next to the original.
class PromptDecrypt extends FileOpenAction {
  const PromptDecrypt();
}

/// No preference, and the extension doesn't match anything built in --
/// ask the user via `OpenWithDialog`.
class ShowOpenWithDialog extends FileOpenAction {
  const ShowOpenWithDialog();
}

/// [ext] is the already-lowercased, dot-and-whitespace-stripped extension
/// (see `_handleFileTap`'s own normalization). [extensionPreference] is
/// the saved choice for that extension, if any (`'editor'`, `'media'`,
/// `'pdf'`, `'html'`, `'comic'`, `'epub'`, `'document'`, `'markdown'`,
/// `'installer'`, `'archive'`,
/// `'external'`, or `'package:<name>'`).
/// [htmlViewerAvailable] and [epubReaderAvailable] say whether this platform has those two viewers (they are
/// Android platform views; callers pass `PlatformFeatures.htmlViewer` / `.epubReader`). Without one, HTML opens in
/// the editor and an EPUB asks "open with"; a saved preference for the missing viewer is ignored the same way.
/// [needsSystemAppForLocal] and [isSupportedMedia] are pre-computed by the
/// caller (the former depends on `widget.container.isLocalStorage`, the
/// latter on `MediaViewerConstants`) since neither belongs in a function
/// with no container/media-type knowledge of its own.
///
/// Branch order matters and matches `_handleFileTap`'s original
/// if/else-if chain exactly: [needsSystemAppForLocal] short-circuits
/// everything else first, then a saved preference (checked in the same
/// order the old chain checked it), then -- only with no preference, or
/// one that matched nothing above -- the extension-based fallback.
FileOpenAction decideFileOpenAction({
  required String ext,
  required String? extensionPreference,
  required bool needsSystemAppForLocal,
  required bool isSupportedMedia,
  bool htmlViewerAvailable = true,
  bool epubReaderAvailable = true,
}) {
  if (needsSystemAppForLocal) return const OpenWithSystemApp();
  final pref = extensionPreference;
  if (pref == 'editor' || pref == 'markdown') return const OpenInEditor();
  if (pref == 'media') return const OpenInMediaViewer();
  if (pref == 'pdf') return const OpenInPdfViewer();
  if (pref == 'html' && htmlViewerAvailable) return const OpenInHtmlViewer();
  if (pref == 'comic') return const OpenInComicReader();
  if (pref == 'epub' && epubReaderAvailable) return const OpenInEpubReader();
  // Only meaningful for .apk (the chooser is the only thing that saves them);
  // anything else with one of these values -- a hand-edited settings file --
  // falls through to the normal extension fallback instead of being
  // installed or scanned as an archive.
  if (ext == 'apk' && pref == 'installer') return const InstallApk();
  if (ext == 'apk' && pref == 'archive') return const OpenAsArchive();
  if (pref != null && pref.startsWith('package:')) {
    return OpenWithSystemApp(packageName: pref.substring(8));
  }
  if (pref == 'external') return const OpenWithSystemApp();
  if (appEncryptedExtensions.contains(ext)) return const PromptDecrypt();
  if (isSupportedMedia) return const OpenInMediaViewer();
  if (ext == 'pdf') return const OpenInPdfViewer();
  if (ext == 'epub') {
    return epubReaderAvailable ? const OpenInEpubReader() : const ShowOpenWithDialog();
  }
  if (kComicExtensions.contains(ext)) return const OpenInComicReader();
  if (ext == 'html' || ext == 'htm') {
    // No in-app HTML viewer on this platform: show the markup in the text editor (nothing is rendered or run).
    return htmlViewerAvailable ? const OpenInHtmlViewer() : const OpenInEditor();
  }
  if (ext == 'txt' || ext == 'md' || ext == 'markdown') {
    return const OpenInEditor();
  }
  if (ext == 'rtf') return const OpenInRtfViewer();
  if (ext == 'apk') return const ShowApkOpenChooser();
  return const ShowOpenWithDialog();
}

/// Whether a saved per-extension [preference] hands that extension to a
/// system app: either the platform's own picker (`'external'`) or one app
/// already remembered (`'package:<name>'`).
///
/// Opens that follow such a preference ask to learn the app picked in the
/// chooser they fall back to, so a preference that never got its app (the
/// system chooser didn't report one) or whose app can no longer open the file
/// (uninstalled, or living in another profile) repairs itself.
bool isExternalAppPreference(String? preference) =>
    preference == 'external' || (preference?.startsWith('package:') ?? false);
