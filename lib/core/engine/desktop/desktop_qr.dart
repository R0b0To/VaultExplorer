// Reading a QR code out of a picture (ABI 21: ve_qr_decode_file / ve_qr_decode_mem).
//
// Android scans through the live camera; the desktop has no camera path, so a TOTP QR code arrives as a screenshot,
// a saved picture or an image on the clipboard. The engine decodes it with the same scaled decoders as its
// thumbnails (a 4K screenshot costs about as much as a small picture), then ZXing, in one blocking call on a worker
// isolate: nothing is decoded on the UI isolate and nothing is written to disk.
//
// Wire shape (channel method `decodeQrImage`): args {'path': String} or {'bytes': Uint8List} -> {'status': 'ok' |
// 'noCode' | 'unsupported' | 'tooLarge' | 'failed', 'text': String (only with 'ok')}.
import 'package:flutter/services.dart';

import 'engine_worker_pool.dart';
import 've_native.dart';

class DesktopQr {
  DesktopQr(this.pool);

  final EngineWorkerPool pool;
  bool? _available;

  /// Whether this engine was built with QR support (`-DVE_WITH_QR=OFF` leaves it out). Asked once.
  Future<bool> isAvailable() async {
    final known = _available;
    if (known != null) return known;
    try {
      return _available = (await pool.call('qrAvailable')) == true;
    } on Object {
      return false; // not remembered: the engine may simply not be up yet
    }
  }

  Future<Map<String, Object?>> decode(Map<Object?, Object?> args) async {
    final path = args['path'];
    final bytes = args['bytes'];
    final Object? raw;
    if (path is String && path.isNotEmpty) {
      raw = await pool.call('qrDecodeFile', [path]);
    } else if (bytes is Uint8List && bytes.isNotEmpty) {
      raw = await pool.call('qrDecodeMem', [bytes]);
    } else {
      throw PlatformException(code: 'INVALID_ARGUMENT', message: 'decodeQrImage needs a path or bytes');
    }
    final list = raw! as List<Object?>;
    final rc = list[0] as int;
    return {
      'status': statusName(rc),
      if (rc == veOk) 'text': list[1] as String?,
    };
  }

  static String statusName(int rc) => switch (rc) {
        veOk => 'ok',
        veErrNoCode => 'noCode',
        veErrUnsupported => 'unsupported',
        veErrTooLarge => 'tooLarge',
        _ => 'failed',
      };
}
