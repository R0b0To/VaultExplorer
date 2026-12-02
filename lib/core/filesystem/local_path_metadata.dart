import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

final class _Timespec extends Struct {
  @Int64()
  external int tvSec;

  @Int64()
  external int tvNsec;
}

typedef _UtimensatNative =
    Int32 Function(
      Int32 dirFd,
      Pointer<Utf8> path,
      Pointer<_Timespec> times,
      Int32 flags,
    );
typedef _UtimensatDart =
    int Function(
      int dirFd,
      Pointer<Utf8> path,
      Pointer<_Timespec> times,
      int flags,
    );

/// Sets a host path's modification time, including directory paths.
///
/// dart:io's File.setLastModified rejects directories on POSIX. Use
/// utimensat there so local folder copies can preserve their timestamps.
Future<void> setLocalPathLastModified(String path, DateTime modified) async {
  if (!Platform.isLinux && !Platform.isAndroid && !Platform.isMacOS) {
    await File(path).setLastModified(modified);
    return;
  }

  final libc = Platform.isAndroid
      ? DynamicLibrary.open('libc.so')
      : Platform.isLinux
      ? DynamicLibrary.open('libc.so.6')
      : DynamicLibrary.process();
  final utimensat = libc.lookupFunction<_UtimensatNative, _UtimensatDart>(
    'utimensat',
  );
  final nativePath = path.toNativeUtf8(allocator: calloc);
  final times = calloc<_Timespec>(2);
  try {
    final micros = modified.toUtc().microsecondsSinceEpoch;
    var seconds = micros ~/ Duration.microsecondsPerSecond;
    var subsecondMicros = micros - seconds * Duration.microsecondsPerSecond;
    if (subsecondMicros < 0) {
      seconds--;
      subsecondMicros += Duration.microsecondsPerSecond;
    }

    // UTIME_OMIT keeps the access time unchanged.
    final accessTime = times.elementAt(0).ref;
    accessTime.tvSec = 0;
    accessTime.tvNsec = 0x3ffffffe;
    final modificationTime = times.elementAt(1).ref;
    modificationTime.tvSec = seconds;
    modificationTime.tvNsec = subsecondMicros * 1000;

    final atFdcwd = Platform.isMacOS ? -2 : -100;
    if (utimensat(atFdcwd, nativePath, times, 0) != 0) {
      throw FileSystemException('Cannot set modification time', path);
    }
  } finally {
    calloc.free(nativePath);
    calloc.free(times);
  }
}
