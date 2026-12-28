/// Decoders for the little-endian binary records returned by `ve_fv_check`/`ve_fv_repair`,
/// `ve_header_export`, `ve_archive_*`, and `ve_composite_profile` (layouts in `ve_engine.h`).
library;

import 'dart:convert';
import 'dart:typed_data';

class _Reader {
  _Reader(this.bytes) : data = ByteData.sublistView(bytes);

  final Uint8List bytes;
  final ByteData data;
  int pos = 0;

  int u32() {
    final v = data.getUint32(pos, Endian.little);
    pos += 4;
    return v;
  }

  int i32() {
    final v = data.getInt32(pos, Endian.little);
    pos += 4;
    return v;
  }

  int u64() {
    final v = data.getUint64(pos, Endian.little);
    pos += 8;
    return v;
  }

  int i64() {
    final v = data.getInt64(pos, Endian.little);
    pos += 8;
    return v;
  }

  String str() {
    final len = u32();
    final s = utf8.decode(Uint8List.sublistView(bytes, pos, pos + len), allowMalformed: true);
    pos += len;
    return s;
  }
}

Map<String, Object?>? parseFolderVaultReport(Uint8List bytes, {required bool repair}) {
  try {
    final r = _Reader(bytes);
    final outcome = r.u32();
    final message = r.str();
    if (outcome != 0) return {'outcome': outcome, 'message': message};
    List<Map<String, Object?>> readIssues() {
      final n = r.u32();
      return [
        for (var i = 0; i < n; i++) {'severity': r.u32(), 'path': r.str(), 'message': r.str()},
      ];
    }

    if (repair) {
      final fixed = r.u32();
      final recovered = r.u32();
      final removed = r.u32();
      final issues = readIssues();
      return {
        'outcome': 0,
        'message': message,
        'fixed': fixed,
        'recovered': recovered,
        'removed': removed,
        'issues': issues,
        'healthy': issues.every((i) => i['severity'] == 0),
      };
    }
    final scanned = r.u32();
    final deep = r.u32() != 0;
    final issues = readIssues();
    return {
      'outcome': 0,
      'message': message,
      'files_scanned': scanned,
      'deep_scan': deep,
      'issues': issues,
      'healthy': issues.every((i) => i['severity'] == 0),
    };
  } on RangeError {
    return null;
  }
}

Map<String, Object?>? parseHeaderBackupRecord(Uint8List bytes) {
  try {
    final r = _Reader(bytes);
    final result = r.u32();
    final format = r.u32();
    final len = r.u32();
    final payload = Uint8List.fromList(Uint8List.sublistView(bytes, r.pos, r.pos + len));
    return {'result': result, 'format': format, 'payload': payload};
  } on RangeError {
    return null;
  }
}

Map<String, Object?>? parseArchiveRecord(Uint8List bytes, {bool withEntries = false}) {
  try {
    final r = _Reader(bytes);
    final status = r.u32();
    final flags = r.u32();
    final count = r.u32();
    final message = r.str();
    final entries = <Map<String, Object?>>[];
    if (withEntries) {
      for (var i = 0; i < count; i++) {
        final path = r.str();
        final uncompressed = r.u64();
        final compressed = r.u64();
        final mtime = r.i64();
        final entryFlags = r.u32();
        final index = r.i32();
        entries.add({
          'path': path,
          'size': uncompressed,
          'compressed_size': compressed,
          'modified': mtime,
          'encrypted': entryFlags & 1 != 0,
          'type': entryFlags & 2 != 0 ? 'dir' : 'file',
          'index': index,
        });
      }
    }
    return {
      'status': status,
      'solid': flags & 1 != 0,
      'seven_zip': flags & 2 != 0,
      'cancelled': flags & 4 != 0,
      'count': count,
      'message': message,
      if (withEntries) 'entries': entries,
    };
  } on RangeError {
    return null;
  }
}

Map<String, Object?>? parseCompositeProfileRecord(Uint8List bytes) {
  try {
    final r = _Reader(bytes);
    final total = r.u64();
    final count = r.u32();
    final carriers = <Map<String, Object?>>[];
    for (var i = 0; i < count; i++) {
      final fileIndex = r.u32();
      final inputIndex = r.u32();
      final tier = r.u32();
      final fileSize = r.u64();
      final payloadOffset = r.u64();
      final allocatable = r.u64();
      final format = r.str();
      final path = r.str();
      carriers.add({
        'file_index': fileIndex,
        'input_index': inputIndex,
        'tier': tier,
        'file_size': fileSize,
        'payload_offset': payloadOffset,
        'allocatable_bytes': allocatable,
        'detected_format': format,
        'path': path,
      });
    }
    if (r.pos != bytes.length) return null;
    return {'total_allocatable_bytes': total, 'carriers': carriers};
  } on RangeError {
    return null;
  }
}
