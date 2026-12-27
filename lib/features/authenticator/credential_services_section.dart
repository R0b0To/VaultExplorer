import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_credential_api.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/services/session_lock_controller.dart';

/// Autofill, passkey and private keyboard switches. Android only.
class CredentialServicesSection extends ConsumerStatefulWidget {
  const CredentialServicesSection({super.key, required this.locksOnLeave});

  /// Whether app-wide auto-lock is "Immediately": such vaults are closed by the
  /// time another app asks for something.
  final bool locksOnLeave;

  @override
  ConsumerState<CredentialServicesSection> createState() =>
      _CredentialServicesSectionState();
}

class _CredentialServicesSectionState
    extends ConsumerState<CredentialServicesSection>
    with WidgetsBindingObserver {
  CredentialServicesStatus? _status;

  VaultCredentialApi get _api =>
      VaultCredentialApi(ref.read(vaultEngineChannelProvider));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from Android settings.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (!Platform.isAndroid) return;
    try {
      final status = await _api.status();
      if (mounted) setState(() => _status = status);
    } on PlatformException catch (e) {
      // The section stays hidden.
      logSwallowed('CredentialServicesSection.status', e);
    } on MissingPluginException catch (e) {
      logSwallowed('CredentialServicesSection.status', e);
    }
  }

  Future<void> _open(CredentialService service) async {
    final lock = ref.read(sessionLockControllerProvider);
    // A deliberate trip to Android settings must not lock on the way out.
    lock.markExternalHandoff();
    final opened = await _api.openSettings(service);
    if (opened) return;
    lock.clearExternalHandoff();
    if (!mounted) return;
    showAppSnackBar(
      context,
      message: context.l10n.credentialsOpenFailed,
      tone: AppBannerTone.error,
    );
  }

  Future<void> _setVerification(bool required) async {
    // Turning the check off has to pass the check.
    if (!required) {
      try {
        final ok = await LocalAuthentication().authenticate(
          localizedReason: context.l10n.credentialsVerifyTitle,
          biometricOnly: false,
          persistAcrossBackgrounding: true,
        );
        if (!ok || !mounted) return;
      } on Exception catch (e) {
        // Cancelled or unavailable: the check stays on.
        logSwallowed('CredentialServicesSection.verify', e, expected: true);
        return;
      }
    }
    if (!mounted) return;
    await _api.setRequireVerification(required);
    if (mounted) await _refresh();
  }

  Future<void> _setKeyboardLetters(bool enabled) async {
    await _api.setKeyboardLetters(enabled);
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    if (status == null || status.blocked) return const SizedBox.shrink();
    final l10n = context.l10n;
    final cs = context.colors;
    final textTheme = context.typography;

    Widget tile(
      IconData icon,
      String title,
      String subtitle,
      CredentialService service,
    ) => ListTile(
      leading: Icon(icon, color: cs.primary),
      title: Text(
        title,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _open(service),
    );

    String onOff(bool on) =>
        on ? l10n.credentialsStatusOn : l10n.credentialsStatusOff;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.credentialsSectionHeader),
        if (widget.locksOnLeave) ...[
          InlineBanner(
            l10n.credentialsAutoLockHint,
            tone: AppBannerTone.warning,
          ),
          const SizedBox(height: 8),
        ],
        SectionCard(
          children: [
            if (status.autofillSupported)
              tile(
                Icons.password_rounded,
                l10n.credentialsAutofillTitle,
                onOff(status.autofillEnabled),
                CredentialService.autofill,
              ),
            if (status.passkeysSupported)
              tile(
                Icons.key_rounded,
                l10n.credentialsPasskeysTitle,
                l10n.credentialsPasskeysSubtitle,
                CredentialService.passkeys,
              ),
            tile(
              Icons.keyboard_rounded,
              l10n.credentialsKeyboardTitle,
              onOff(status.keyboardEnabled),
              CredentialService.keyboard,
            ),
            if (status.keyboardEnabled)
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text(
                  l10n.credentialsKeyboardLettersTitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.credentialsKeyboardLettersSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                value: status.keyboardLetters,
                onChanged: _setKeyboardLetters,
              ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text(
                l10n.credentialsVerifyTitle,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: status.requireVerification,
              onChanged: _setVerification,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
