import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/tags/byte_source.dart';
import 'package:vaultexplorer/features/browser/widgets/pe_icon_reader.dart';

/// A minimal PE32+ image with one `.rsrc` section holding one icon group.
/// Image ids are 1..n, in the order given.
Uint8List _program(List<({int width, Uint8List data})> images) {
  const rsrcAt = 0x200, rsrcAddress = 0x1000;
  final rsrc = Uint8List(4096);
  final r = ByteData.sublistView(rsrc);
  var free = 0;
  int take(int n) {
    final at = free;
    free += n;
    return at;
  }

  // A directory of [ids]; returns the offset of each entry's target field.
  List<int> directory(List<int> ids) {
    final at = take(16 + ids.length * 8);
    r.setUint16(at + 14, ids.length, Endian.little);
    return [
      for (var i = 0; i < ids.length; i++)
        () {
          r.setUint32(at + 16 + i * 8, ids[i], Endian.little);
          return at + 16 + i * 8 + 4;
        }(),
    ];
  }

  void link(int field, int target, {required bool isDirectory}) => r.setUint32(
    field,
    isDirectory ? target + 0x80000000 : target,
    Endian.little,
  );

  // name -> language -> data entry -> data
  void leaf(int field, Uint8List data) {
    link(field, free, isDirectory: true);
    final language = directory([1033]).single;
    final entry = take(16);
    link(language, entry, isDirectory: false);
    final at = take(data.length);
    r.setUint32(entry, rsrcAddress + at, Endian.little);
    r.setUint32(entry + 4, data.length, Endian.little);
    rsrc.setRange(at, at + data.length, data);
  }

  final group = Uint8List(6 + images.length * 14);
  final g = ByteData.sublistView(group);
  g.setUint16(2, 1, Endian.little);
  g.setUint16(4, images.length, Endian.little);
  for (var i = 0; i < images.length; i++) {
    final o = 6 + i * 14;
    group[o] = group[o + 1] = images[i].width % 256;
    g.setUint16(o + 6, 32, Endian.little);
    g.setUint32(o + 8, images[i].data.length, Endian.little);
    g.setUint16(o + 12, i + 1, Endian.little);
  }

  final types = directory([3, 14]);
  link(types[0], free, isDirectory: true);
  final icons = directory([for (var i = 0; i < images.length; i++) i + 1]);
  link(types[1], free, isDirectory: true);
  final groups = directory([101]);
  for (var i = 0; i < images.length; i++) {
    leaf(icons[i], images[i].data);
  }
  leaf(groups.single, group);

  final file = Uint8List(rsrcAt + rsrc.length);
  final f = ByteData.sublistView(file);
  file.setRange(0, 2, 'MZ'.codeUnits);
  f.setUint32(0x3C, 0x40, Endian.little);
  file.setRange(0x40, 0x42, 'PE'.codeUnits);
  f.setUint16(0x46, 1, Endian.little); // one section
  f.setUint16(0x54, 240, Endian.little); // optional header size
  const optional = 0x58;
  f.setUint16(optional, 0x20B, Endian.little);
  f.setUint32(optional + 108, 16, Endian.little); // data directories
  f.setUint32(optional + 128, rsrcAddress, Endian.little);
  const section = optional + 240;
  f.setUint32(section + 12, rsrcAddress, Endian.little);
  f.setUint32(section + 16, rsrc.length, Endian.little);
  f.setUint32(section + 20, rsrcAt, Endian.little);
  file.setRange(rsrcAt, file.length, rsrc);
  return file;
}

Uint8List _png(int tag) =>
    Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 13, 10, 26, 10, tag]);

final _bitmap = Uint8List.fromList([40, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8]);

Future<Uint8List?> _read(Uint8List file, {int size = 192}) =>
    PeIconReader.read(MemoryByteSource(file), preferredSize: size);

void main() {
  final program = _program([
    (width: 16, data: _bitmap),
    (width: 48, data: _png(48)),
    (width: 256, data: _png(1)),
  ]);

  test('takes the smallest image that is big enough', () async {
    expect(await _read(program, size: 40), _png(48));
    expect(await _read(program), _png(1));
  });

  test('takes the largest when none is big enough', () async {
    final small = _program([
      (width: 16, data: _png(16)),
      (width: 32, data: _png(32)),
    ]);
    expect(await _read(small), _png(32));
  });

  test('wraps a bitmap image in a one-image ico', () async {
    final ico = (await _read(program, size: 16))!;
    expect(ico.sublist(0, 6), [0, 0, 1, 0, 1, 0]);
    expect(ico[6], 16);
    final view = ByteData.sublistView(ico);
    expect(view.getUint32(14, Endian.little), _bitmap.length);
    expect(view.getUint32(18, Endian.little), 22);
    expect(ico.sublist(22), _bitmap);
  });

  test('anything that is not a program with an icon is null', () async {
    expect(await _read(Uint8List(0)), isNull);
    expect(await _read(Uint8List(4096)), isNull);
    expect(await _read(Uint8List.fromList('MZ'.codeUnits)), isNull);
    for (final length in [70, 200, 0x210, 0x260]) {
      expect(await _read(Uint8List.sublistView(program, 0, length)), isNull);
    }
  });
}
