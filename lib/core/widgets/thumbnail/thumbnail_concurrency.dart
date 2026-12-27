import 'dart:async';
import 'package:flutter/services.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart';
import 'package:vaultexplorer/core/utils/lru_cache.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/priority_task_queue.dart';


export 'package:vaultexplorer/core/widgets/thumbnail/priority_task_queue.dart';

/// Has the signature of `dart:async`'s `unawaited`, which it shadows wherever
/// this library is imported, but handles a failure here and logs it.
///
/// Uses `then` rather than `catchError`: a `catchError` handler has to return
/// the future's own value type, so on a `Future<bool>` it replaced the real
/// error with an unhandled `ArgumentError`.
///
/// Only the error's type (or platform error code) is logged, because messages
/// can carry file names from inside a vault.
void unawaited(Future<void>? future) {
  future?.then<void>(
    (_) {},
    onError: (Object e) => logSwallowed(
      'unawaited',
      e is PlatformException ? 'PlatformException(${e.code})' : e.runtimeType,
    ),
  );
}

class ThumbnailConcurrency {
  ThumbnailConcurrency._();

  static final imageLimiter = PriorityTaskQueue(3);
  static final videoLimiter = PriorityTaskQueue(1);

  /// Audio cover art and PDF pages wait here rather than in [imageLimiter], so
  /// a folder full of them cannot hold up photo thumbnails. PDFs run one at a
  /// time: older Android has a single renderer process for all of them.
  static final audioCoverLimiter = PriorityTaskQueue(2);
  static final pdfLimiter = PriorityTaskQueue(1);

  static var inFlightThumbnails = LruCache<String, Future<Uint8List>>(160);

  static void resizeForDevice({
    required int imageConcurrency,
    required int videoConcurrency,
    required int inFlightCapacity,
  }) {
    imageLimiter.resize(imageConcurrency);
    videoLimiter.resize(videoConcurrency);
    inFlightThumbnails.resize(inFlightCapacity);
  }
}