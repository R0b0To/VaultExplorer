import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';

/// Asks for a password to search app storage with, then hands it over and
/// closes. That is all it does.
///
/// Level 2 of the panic wipe forgets every vault but leaves the files of the
/// ones kept in app storage on disk, where no file picker can reach them. This
/// is the way back in, and it is deliberately silent: it never shows progress,
/// a result, a count or an error. Whether app storage holds a vault, a hundred
/// or none, pressing the button looks identical, so a person without the
/// password learns nothing. The search itself runs in the background (see
/// [recoverAppStorageVaults]); a vault simply appears if one opened.
class AppStorageRecoverSheet extends StatefulWidget {
  /// Called once with the typed password just before the sheet closes.
  final void Function(String password) onSubmit;

  const AppStorageRecoverSheet({super.key, required this.onSubmit});

  @override
  State<AppStorageRecoverSheet> createState() => _AppStorageRecoverSheetState();
}

class _AppStorageRecoverSheetState extends State<AppStorageRecoverSheet> {
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordCtrl.text;
    if (password.isEmpty) return;
    widget.onSubmit(password);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = context.colors;
    final textTheme = context.typography;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.appStorageRecoverTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.appStorageRecoverBody,
              style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                labelText: l10n.passwordFieldLabel,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20, color: cs.primary),
                suffixIcon: PasswordVisibilityToggle(
                  obscured: _obscure,
                  onToggle: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _passwordCtrl.text.isEmpty ? null : _submit,
              icon: const Icon(Icons.lock_open_rounded),
              label: Text(l10n.appStorageRecoverAction),
            ),
          ],
        ),
      ),
    );
  }
}
