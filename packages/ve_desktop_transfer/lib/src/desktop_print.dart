import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum DesktopPrintOutcome { printed, cancelled, failed }

/// The picture (PNG) of page [page] (from 0), fitted into a printable area of [areaWidth] x [areaHeight] pixels, or
/// null to stop the job.
typedef DesktopPrintRenderer =
    Future<Uint8List?> Function(int page, int areaWidth, int areaHeight);

/// The system print dialog on Linux (GTK) and Windows. The native side asks for each page as it prints it, so the
/// document never has to be written out as a file for another program.
class VeDesktopPrint {
  VeDesktopPrint._();

  static final VeDesktopPrint instance = VeDesktopPrint._();

  static const MethodChannel _channel = MethodChannel(
    'vaultexplorer/desktop_print',
  );

  DesktopPrintRenderer? _render;
  bool _renderFailed = false;

  /// Completes when the job has been handed to the print system, given up or failed. One job at a time.
  Future<DesktopPrintOutcome> printPages({
    required int viewId,
    required String jobName,
    required int pageCount,
    required int currentPage,
    required DesktopPrintRenderer render,
  }) async {
    if (_render != null) return DesktopPrintOutcome.failed;
    _render = render;
    _renderFailed = false;
    _channel.setMethodCallHandler(_handle);
    try {
      final outcome = await _channel
          .invokeMethod<String>('print', <String, Object?>{
            'viewId': viewId,
            'jobName': jobName,
            'pageCount': pageCount,
            'currentPage': currentPage,
          });
      if (_renderFailed) return DesktopPrintOutcome.failed;
      return switch (outcome) {
        'printed' => DesktopPrintOutcome.printed,
        'cancelled' => DesktopPrintOutcome.cancelled,
        _ => DesktopPrintOutcome.failed,
      };
    } on PlatformException catch (error) {
      debugPrint('VeDesktopPrint failed: ${error.code}');
      return DesktopPrintOutcome.failed;
    } on MissingPluginException {
      return DesktopPrintOutcome.failed;
    } finally {
      _render = null;
    }
  }

  Future<Object?> _handle(MethodCall call) async {
    final render = _render;
    final args = call.arguments;
    if (call.method != 'renderPage' || render == null || args is! Map) {
      return null;
    }
    try {
      return await render(
        args['page'] as int,
        args['width'] as int,
        args['height'] as int,
      );
    } catch (e) {
      // Only the type: the text of an error can carry paths.
      debugPrint(
        'VeDesktopPrint: a page could not be drawn (${e.runtimeType})',
      );
      _renderFailed = true;
      return null;
    }
  }
}
