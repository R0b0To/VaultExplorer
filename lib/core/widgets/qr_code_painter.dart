import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/utils/qr_code.dart';

/// The light margin a scanner needs around a code, in modules.
const int kQrQuietZone = 4;

/// Black on white whatever the theme: that is what scanners read best.
class QrCodePainter extends CustomPainter {
  const QrCodePainter(this.code);

  final QrCode code;

  @override
  void paint(Canvas canvas, Size size) {
    final module = size.shortestSide / (code.size + kQrQuietZone * 2);
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF));
    final ink = Paint()
      ..color = const Color(0xFF000000)
      ..isAntiAlias = false;
    for (var y = 0; y < code.size; y++) {
      for (var x = 0; x < code.size; x++) {
        if (!code.isDark(x, y)) continue;
        var end = x + 1;
        while (end < code.size && code.isDark(end, y)) {
          end++;
        }
        canvas.drawRect(
          Rect.fromLTRB(
            (x + kQrQuietZone) * module,
            (y + kQrQuietZone) * module,
            (end + kQrQuietZone) * module,
            (y + kQrQuietZone + 1) * module,
          ),
          ink,
        );
        x = end - 1;
      }
    }
  }

  @override
  bool shouldRepaint(covariant QrCodePainter oldDelegate) => oldDelegate.code != code;
}
