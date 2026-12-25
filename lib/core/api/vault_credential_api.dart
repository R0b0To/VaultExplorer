import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';

typedef CredentialServicesStatus = ({
  bool autofillSupported,
  bool autofillEnabled,
  bool keyboardEnabled,
  bool passkeysSupported,
  bool requireVerification,
  bool keyboardLetters,
  bool blocked,
});

/// Names match the `service` argument read by CredentialSettingsHandlers.kt.
enum CredentialService { autofill, keyboard, passkeys }

/// Settings for autofill, the private keyboard and passkeys (Android only).
class VaultCredentialApi {
  const VaultCredentialApi(this._channel);

  final MethodChannel _channel;

  Future<CredentialServicesStatus?> status() async {
    final map = await _channel.invokeMapMethod<String, bool>(
      ChannelMethods.getCredentialServicesStatus,
    );
    if (map == null) return null;
    return (
      autofillSupported: map['autofillSupported'] ?? false,
      autofillEnabled: map['autofillEnabled'] ?? false,
      keyboardEnabled: map['keyboardEnabled'] ?? false,
      passkeysSupported: map['passkeysSupported'] ?? false,
      requireVerification: map['requireVerification'] ?? true,
      keyboardLetters: map['keyboardLetters'] ?? false,
      blocked: map['blocked'] ?? false,
    );
  }

  Future<bool> openSettings(CredentialService service) async =>
      await _channel.invokeMethod<bool>(
        ChannelMethods.openCredentialServiceSettings,
        {'service': service.name},
      ) ??
      false;

  Future<void> setRequireVerification(bool required) => _channel.invokeMethod(
    ChannelMethods.setCredentialVerification,
    {'required': required},
  );

  Future<void> setKeyboardLetters(bool enabled) => _channel.invokeMethod(
    ChannelMethods.setKeyboardLetters,
    {'enabled': enabled},
  );
}
