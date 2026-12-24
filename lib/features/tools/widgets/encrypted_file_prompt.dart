import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show KeyfileRef;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';
import 'package:vaultexplorer/features/browser/archive_file_viewer.dart';
import 'package:vaultexplorer/features/tools/services/encrypted_file_opener.dart';

enum EncryptedFileOutcome {
  /// Closed, or only viewed: nothing on storage changed.
  dismissed,

  /// A decrypted file was written; the listing needs reloading.
  changed,

  /// The user wants the ordinary "open with" choices instead.
  openWith,
}

/// What tapping a `.vxenc` / `.aes` / `.age` file does: ask for the password,
/// then either show the content from memory or decrypt it beside the original.
Future<EncryptedFileOutcome> openEncryptedFile(
  BuildContext context, {
  required MountedContainer container,
  required String path,
  required String name,
}) async {
  final choice = await showDialog<_Choice>(
    context: context,
    builder: (_) =>
        _DecryptDialog(container: container, path: path, name: name),
  );
  switch (choice) {
    case null:
      return EncryptedFileOutcome.dismissed;
    case _OpenWith():
      return EncryptedFileOutcome.openWith;
    case _Decrypted(originalKept: final kept):
      if (context.mounted) {
        final l10n = context.l10n;
        showAppSnackBar(
          context,
          message: kept
              ? '${l10n.decryptPromptDone}\n${l10n.couldNotDeleteOriginals}'
              : l10n.decryptPromptDone,
          tone: kept ? AppBannerTone.warning : AppBannerTone.success,
        );
      }
      return EncryptedFileOutcome.changed;
    case _View(bytes: final bytes):
      if (context.mounted) {
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => _InMemoryViewer(
              bytes: bytes,
              fileName: decryptedFileName(name),
            ),
          ),
        );
      }
      return EncryptedFileOutcome.dismissed;
  }
}

/// Image formats the in-memory viewer can decode.
const _viewableImages = {
  'jpg', 'jpeg', 'jpe', 'jfif', 'png', 'gif', 'webp', 'bmp', //
};

/// Largest content shown from memory. Text is far smaller than images because
/// the viewer lays it out in one piece.
const _maxImageBytes = 64 * 1024 * 1024;
const _maxTextBytes = 2 * 1024 * 1024;

bool _isViewableImage(String name) =>
    name.contains('.') &&
    _viewableImages.contains(name.split('.').last.toLowerCase());

bool _canView(String innerName) {
  if (_isViewableImage(innerName)) return true;
  final lower = innerName.toLowerCase();
  if (lower.endsWith('.csv') || lower.endsWith('.tsv')) return true;
  return switch (fileKindOf(innerName)) {
    FileKind.text ||
    FileKind.code ||
    FileKind.web ||
    FileKind.keyFile ||
    FileKind.generic => true,
    _ => false,
  };
}

sealed class _Choice {
  const _Choice();
}

class _View extends _Choice {
  const _View(this.bytes);
  final Uint8List bytes;
}

class _Decrypted extends _Choice {
  const _Decrypted({required this.originalKept});
  final bool originalKept;
}

class _OpenWith extends _Choice {
  const _OpenWith();
}

/// Holds the plaintext only while the viewer is on screen. Clearing it in
/// `dispose` (not when the route is popped) keeps it intact during the exit
/// transition, and also covers a lock that removes the route.
class _InMemoryViewer extends StatefulWidget {
  const _InMemoryViewer({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;

  @override
  State<_InMemoryViewer> createState() => _InMemoryViewerState();
}

class _InMemoryViewerState extends State<_InMemoryViewer> {
  @override
  void dispose() {
    unawaited(MemoryImage(widget.bytes).evict());
    try {
      widget.bytes.fillRange(0, widget.bytes.length, 0);
    } on UnsupportedError catch (e) {
      VeLog.w('EncryptedFilePrompt', 'Plaintext buffer is read-only', e);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ArchiveFileViewer(
    bytes: widget.bytes,
    fileName: widget.fileName,
    sniffText: true,
  );
}

class _DecryptDialog extends ConsumerStatefulWidget {
  const _DecryptDialog({
    required this.container,
    required this.path,
    required this.name,
  });

  final MountedContainer container;
  final String path;
  final String name;

  @override
  ConsumerState<_DecryptDialog> createState() => _DecryptDialogState();
}

class _DecryptDialogState extends ConsumerState<_DecryptDialog> {
  final _password = TextEditingController();
  List<KeyfileRef> _keyfiles = const [];
  bool _obscure = true;
  bool _picking = false;
  bool _busy = false;
  bool _deleteEncrypted = false;
  double? _progress;
  String? _error;

  // age is protected by a passphrase only.
  bool get _isAge => widget.name.toLowerCase().endsWith('.age');
  String get _innerName => decryptedFileName(widget.name);
  bool get _viewable => _canView(_innerName);
  bool get _writable => !widget.container.readOnly;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickKeyfiles() async {
    setState(() => _picking = true);
    try {
      final picked = await ref
          .read(sessionLockControllerProvider)
          .withLockSuppression(
            () => ref.read(vaultLifecycleApiProvider).pickKeyfiles(),
          );
      if (!mounted) return;
      final known = _keyfiles.map((k) => k.uri).toSet();
      setState(
        () => _keyfiles = [
          ..._keyfiles,
          for (final k in picked)
            if (known.add(k.uri)) k,
        ],
      );
    } catch (e) {
      VeLog.w('EncryptedFilePrompt', 'Could not pick keyfiles', e);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _run({required bool view}) async {
    if (_busy) return;
    final l10n = context.l10n;
    final keyfiles = _isAge
        ? const <String>[]
        : [for (final k in _keyfiles) k.uri];
    if (_password.text.isEmpty && keyfiles.isEmpty) {
      setState(
        () => _error = _isAge
            ? l10n.agePassphraseOnly
            : l10n.passwordOrKeyfilesRequired,
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _progress = null;
    });
    final opener = ref.read(encryptedFileOpenerProvider);
    try {
      final _Choice choice;
      if (view) {
        choice = _View(
          await opener.decryptToMemory(
            container: widget.container,
            path: widget.path,
            name: widget.name,
            passphrase: _password.text,
            keyfilePaths: keyfiles,
            maxBytes: _isViewableImage(_innerName)
                ? _maxImageBytes
                : _maxTextBytes,
          ),
        );
      } else {
        final deleted = await opener.decryptHere(
          container: widget.container,
          path: widget.path,
          name: widget.name,
          passphrase: _password.text,
          keyfilePaths: keyfiles,
          deleteEncrypted: _deleteEncrypted,
          onProgress: (done, total) {
            if (mounted && total > 0) {
              setState(() => _progress = done / total);
            }
          },
        );
        choice = _Decrypted(originalKept: !deleted);
      }
      if (mounted) {
        Navigator.of(context).pop(choice);
      } else if (choice is _View) {
        choice.bytes.fillRange(0, choice.bytes.length, 0);
      }
    } on DecryptException catch (e) {
      _fail(switch (e.reason) {
        DecryptFailure.wrongPassword => l10n.incorrectPassword,
        DecryptFailure.notPassphrase => l10n.ageNotPassphraseError,
        DecryptFailure.workFactor => l10n.ageWorkFactorError,
        DecryptFailure.tooLarge => l10n.decryptPromptTooLarge,
        DecryptFailure.failed => l10n.decryptPromptFailed,
      });
    } catch (e) {
      VeLog.w('EncryptedFilePrompt', 'Decrypt failed', e);
      _fail(l10n.decryptPromptFailed);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final textTheme = context.typography;
    final l10n = context.l10n;
    final hint = textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        icon: const Icon(Icons.lock_outline_rounded),
        title: Text(l10n.decryptPromptTitle),
        scrollable: true,
        content: SizedBox(
          width: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: TextField(
                  controller: _password,
                  autofocus: true,
                  obscureText: _obscure,
                  obscuringCharacter: '*',
                  enabled: !_busy,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (_viewable) {
                      unawaited(_run(view: true));
                    } else if (_writable) {
                      unawaited(_run(view: false));
                    }
                  },
                  decoration: InputDecoration(
                    labelText: l10n.passwordFieldLabel,
                    prefixIcon: const Icon(Icons.key_rounded, size: 20),
                    suffixIcon: PasswordVisibilityToggle(
                      obscured: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
              ),
              if (!_isAge)
                KeyfilesPicker(
                  keyfiles: _keyfiles,
                  picking: _picking,
                  onPick: _pickKeyfiles,
                  onRemove: (k) => setState(
                    () => _keyfiles = [..._keyfiles]..remove(k),
                  ),
                  enabled: !_busy,
                ),
              if (_writable)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _deleteEncrypted,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _deleteEncrypted = v ?? false),
                  title: Text(l10n.decryptPromptDeleteEncrypted),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                InlineErrorBanner(_error!),
              ],
              if (_busy) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: _progress),
              ],
              const SizedBox(height: 12),
              if (_viewable) ...[
                FilledButton.icon(
                  onPressed: _busy ? null : () => _run(view: true),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(l10n.decryptPromptViewOnly),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.decryptPromptViewOnlyHint,
                  style: hint,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              if (_writable)
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(view: false),
                  icon: const Icon(Icons.lock_open_rounded, size: 18),
                  label: Text(l10n.decryptPromptDecryptHere),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy
                ? null
                : () => Navigator.of(context).pop(const _OpenWith()),
            child: Text(l10n.openWithAppAction),
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
