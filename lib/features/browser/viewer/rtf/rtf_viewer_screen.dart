import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/widgets/desktop_page_title_bar.dart';
import 'package:vaultexplorer/features/browser/viewer/close_on_container_lock.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_body_view.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_find_bar.dart';
import 'package:vaultexplorer/features/browser/viewer/text_editor_screen.dart';

/// Files larger than this are not loaded: the whole document is held in
/// memory, decrypted, while it is open.
const int kRtfViewerMaxFileBytes = 256 * 1024 * 1024;

/// Read-only viewer for an `.rtf` file in a container (a vault, or device
/// storage in Mask Mode).
///
/// The file is read straight into memory and drawn from there; nothing is
/// written out. Like the text editor it closes itself when its vault is
/// locked, since it is holding the decrypted document.
class RtfViewerScreen extends ConsumerStatefulWidget {
  const RtfViewerScreen({
    super.key,
    required this.container,
    required this.filePath,
  });

  final MountedContainer container;
  final String filePath;

  @override
  ConsumerState<RtfViewerScreen> createState() => _RtfViewerScreenState();
}

class _RtfViewerScreenState extends ConsumerState<RtfViewerScreen>
    with CloseOnContainerLock<RtfViewerScreen> {
  Uint8List? _bytes;
  bool _failed = false;
  final RtfFindController _find = RtfFindController();

  @override
  int get watchedVolId => widget.container.volId;

  String get _fileName => widget.filePath.split('/').last;

  @override
  void initState() {
    super.initState();
    startClosingOnContainerLock();
    unawaited(_load());
  }

  @override
  void dispose() {
    stopClosingOnContainerLock();
    _find.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    Uint8List? bytes;
    try {
      final api = ref.read(vaultFileIoApiProvider);
      final size = await api.getFileSize(widget.container, widget.filePath);
      if (size >= 0 && size <= kRtfViewerMaxFileBytes) {
        bytes = await api.readWholeFile(widget.container, widget.filePath);
      }
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _failed = bytes == null;
    });
  }

  /// The raw RTF source in the text editor, for a look at (or a fix of) the
  /// markup itself.
  Future<void> _openSource() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TextEditorScreen(
          container: widget.container,
          filePath: widget.filePath,
        ),
      ),
    );
    // The source may have been edited and saved.
    if (!mounted) return;
    setState(() {
      _bytes = null;
      _failed = false;
    });
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    final Widget body;
    if (_failed) {
      final cs = Theme.of(context).colorScheme;
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.couldNotOpenFile(_fileName),
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
      );
    } else if (bytes == null) {
      body = const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    } else {
      body = RtfBytesView(bytes: bytes, fileName: _fileName, findController: _find);
    }
    return CaptionScaffold(
      title: Text(_fileName, overflow: TextOverflow.ellipsis),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded),
          tooltip: context.l10n.textEditorFindTooltip,
          onPressed: bytes == null ? null : _find.open,
        ),
        IconButton(
          icon: const Icon(Icons.edit_note_rounded),
          tooltip: context.l10n.fileAssocInAppTextEditor,
          onPressed: _openSource,
        ),
      ],
      body: body,
    );
  }
}
