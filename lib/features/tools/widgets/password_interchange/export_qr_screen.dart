import 'dart:math' show sqrt;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';

/// Shows [payloads] as QR codes, one at a time, for another app to scan. They
/// hold secrets, so whoever opens this closes it when the vault locks.
class ExportQrScreen extends ConsumerStatefulWidget {
  final String title;
  final List<String> payloads;
  const ExportQrScreen({super.key, required this.title, required this.payloads});

  @override
  ConsumerState<ExportQrScreen> createState() => _ExportQrScreenState();
}

class _ExportQrScreenState extends ConsumerState<ExportQrScreen> {
  var _index = 0;

  /// Each code is drawn by the engine once, when first shown.
  late final _codes = List<Future<Uint8List?>?>.filled(widget.payloads.length, null);

  Future<Uint8List?> _code(int i) =>
      _codes[i] ??= ref.read(vaultQrApiProvider).encode(widget.payloads[i]);

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final count = widget.payloads.length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                context.l10n.passwordInterchangeQrInstructions,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: FutureBuilder<Uint8List?>(
                    // A new builder per page, so the last code never lingers.
                    key: ValueKey(_index),
                    future: _code(_index),
                    builder: (context, snapshot) {
                      final modules = snapshot.data;
                      if (modules != null) {
                        return AspectRatio(
                          aspectRatio: 1,
                          child: RepaintBoundary(
                            child: CustomPaint(painter: _QrPainter(modules)),
                          ),
                        );
                      }
                      return snapshot.connectionState == ConnectionState.done
                          ? Text(
                              context.l10n.passwordInterchangeQrFailed,
                              textAlign: TextAlign.center,
                            )
                          : const CircularProgressIndicator();
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: material.previousPageTooltip,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: _index == 0 ? null : () => setState(() => _index--),
                  ),
                  Text('${_index + 1} / $count'),
                  IconButton(
                    tooltip: material.nextPageTooltip,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: _index == count - 1 ? null : () => setState(() => _index++),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Black on white with the four-module quiet zone, whatever the theme: scanners
/// need both.
class _QrPainter extends CustomPainter {
  static const _quietZone = 4;

  /// side × side bytes, 1 for a dark module.
  final Uint8List modules;
  const _QrPainter(this.modules);

  @override
  void paint(Canvas canvas, Size size) {
    final side = sqrt(modules.length).round();
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final module = size.shortestSide / (side + _quietZone * 2);
    final dark = Path();
    for (var i = 0; i < modules.length; i++) {
      if (modules[i] == 0) continue;
      dark.addRect(
        Rect.fromLTWH(
          (i % side + _quietZone) * module,
          (i ~/ side + _quietZone) * module,
          module,
          module,
        ),
      );
    }
    // One path, and no anti-aliasing seams between neighbouring modules.
    canvas.drawPath(
      dark,
      Paint()
        ..color = Colors.black
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.modules != modules;
}
