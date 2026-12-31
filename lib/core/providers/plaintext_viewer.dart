import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a screen showing decrypted content held in memory. The screen owns
/// [bytes] and clears them when it closes.
typedef PlaintextViewer = Widget Function(Uint8List bytes, String fileName);

/// The file browser's viewer, supplied by `appProviderOverrides()` so that other
/// features can show decrypted content without importing the browser. Null only
/// where nothing supplies it.
final plaintextViewerProvider = Provider<PlaintextViewer?>((ref) => null);
