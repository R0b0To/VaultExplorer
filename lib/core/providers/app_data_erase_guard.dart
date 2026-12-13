import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Prepares the app to erase its data and reports whether erasure can proceed.
///
/// The application root provides the dashboard-backed implementation so the
/// settings feature does not need to depend on the dashboard feature.
typedef PrepareForAppDataErase =
    Future<bool> Function(BuildContext context, WidgetRef ref);

final appDataErasePreparationProvider = Provider<PrepareForAppDataErase?>(
  (ref) => null,
);
