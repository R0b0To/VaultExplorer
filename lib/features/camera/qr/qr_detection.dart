import 'dart:async';

import 'package:flutter/foundation.dart';

import 'qr_payload.dart';

/// The code currently offered to the person, fed by the camera's sightings.
///
/// A code stays offered for [holdFor] after it was last seen, so there is time
/// to tap it after moving the phone. A dismissed code is not offered again
/// until a different one has been seen.
class QrDetection extends ValueNotifier<QrPayload?> {
  QrDetection({this.holdFor = const Duration(seconds: 5)}) : super(null);

  final Duration holdFor;

  Timer? _expiry;
  String? _dismissed;
  bool _busy = false;
  bool _disposed = false;

  bool get busy => _busy;

  /// Records a sighting. True when it put a new code on screen.
  bool see(String text) {
    final key = text.trim();
    if (_busy || key.isEmpty || key == _dismissed) return false;
    _expiry?.cancel();
    _expiry = Timer(holdFor, () => value = null);
    if (value?.raw.trim() == key) return false;
    _dismissed = null;
    value = parseQrPayload(text);
    return true;
  }

  /// Takes the current code off screen for good (closed, or dealt with).
  void dismiss() {
    final raw = value?.raw.trim();
    if (raw != null) _dismissed = raw;
    clear();
  }

  void clear() {
    if (_disposed) return;
    _expiry?.cancel();
    value = null;
  }

  /// Runs [action] on the current code. Meanwhile the code stays put and new
  /// sightings are ignored.
  Future<T> whileBusy<T>(Future<T> Function() action) async {
    _expiry?.cancel();
    _busy = true;
    try {
      return await action();
    } finally {
      _busy = false;
      if (!_disposed && value != null) _expiry = Timer(holdFor, () => value = null);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    super.dispose();
  }
}
