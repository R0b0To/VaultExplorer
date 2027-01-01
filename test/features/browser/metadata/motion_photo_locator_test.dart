import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/features/browser/metadata/metadata_source.dart';
import 'package:vaultexplorer/features/browser/metadata/motion_photo_locator.dart';

Uint8List _mp4({String brand = 'mp42', int bodyLength = 24}) {
  final out = Uint8List(16 + bodyLength);
  out.setRange(0, 4, [0, 0, 0, 16]);
  out.setRange(4, 8, ascii.encode('ftyp'));
  out.setRange(8, 12, ascii.encode(brand.padRight(4).substring(0, 4)));
  out.setRange(12, 16, [0, 0, 0, 0]);
  for (var i = 0; i < bodyLength; i++) {
    out[16 + i] = i & 0xFF;
  }
  return out;
}

Uint8List _jpegWithXmp(String xmp, Uint8List trailer) {
  final header = ascii.encode('http://ns.adobe.com/xap/1.0/\u0000');
  final payload = Uint8List.fromList([...header, ...utf8.encode(xmp)]);
  final segLen = payload.length + 2;
  return Uint8List.fromList([
    0xFF, 0xD8,
    0xFF, 0xE1, (segLen >> 8) & 0xFF, segLen & 0xFF,
    ...payload,
    0xFF, 0xD9,
    ...trailer,
  ]);
}

Uint8List _box(String type, Uint8List payload) {
  final len = 8 + payload.length;
  final b = BytesBuilder(copy: false);
  b.add([(len >> 24) & 0xFF, (len >> 16) & 0xFF, (len >> 8) & 0xFF, len & 0xFF]);
  b.add(ascii.encode(type));
  b.add(payload);
  return b.takeBytes();
}

Uint8List _le16(int v) => Uint8List.fromList([v & 0xFF, (v >> 8) & 0xFF]);
Uint8List _le32(int v) => Uint8List.fromList([
  v & 0xFF,
  (v >> 8) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 24) & 0xFF,
]);
Uint8List _be32(int v) => Uint8List.fromList([
  (v >> 24) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
]);

Uint8List _sefEntry(int type, String key, Uint8List value) {
  final keyBytes = ascii.encode(key);
  return Uint8List.fromList([
    ..._le16(0),
    ..._le16(type),
    ..._le32(keyBytes.length),
    ...keyBytes,
    ...value,
  ]);
}

Uint8List _appendSef(
  Uint8List prefix,
  List<({int type, String key, Uint8List value})> entries,
) {
  final b = BytesBuilder(copy: false)..add(prefix);
  final starts = <int>[];
  final lengths = <int>[];
  for (final e in entries) {
    final encoded = _sefEntry(e.type, e.key, e.value);
    starts.add(b.length);
    lengths.add(encoded.length);
    b.add(encoded);
  }
  final sefhStart = b.length;
  final sefh = BytesBuilder(copy: false)
    ..add(ascii.encode('SEFH'))
    ..add(_le32(107))
    ..add(_le32(entries.length));
  for (var i = 0; i < entries.length; i++) {
    sefh
      ..add(_le16(0))
      ..add(_le16(entries[i].type))
      ..add(_le32(sefhStart - starts[i]))
      ..add(_le32(lengths[i]));
  }
  final sefhBytes = sefh.takeBytes();
  b
    ..add(sefhBytes)
    ..add(_le32(sefhBytes.length))
    ..add(ascii.encode('SEFT'));
  return b.takeBytes();
}

void main() {
  group('MotionPhotoLocator', () {
    test('locates Google Motion Photo v1 Container:Directory MP4', () async {
      final video = _mp4(brand: 'mp42', bodyLength: 40);
      final xmp = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description rdf:about=""
      xmlns:GCamera="http://ns.google.com/photos/1.0/camera/"
      xmlns:Container="http://ns.google.com/photos/1.0/container/"
      xmlns:Item="http://ns.google.com/photos/1.0/container/item/"
      GCamera:MotionPhoto="1"
      GCamera:MotionPhotoVersion="1">
      <Container:Directory>
        <rdf:Seq>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="Primary" Item:Mime="image/jpeg"/>
          </rdf:li>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="GainMap" Item:Mime="image/jpeg" Item:Length="123"/>
          </rdf:li>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="MotionPhoto" Item:Mime="video/mp4" Item:Length="${video.length}"/>
          </rdf:li>
        </rdf:Seq>
      </Container:Directory>
    </rdf:Description>
  </rdf:RDF>
</x:xmpmeta>''';
      final file = _jpegWithXmp(xmp, video);
      final range = await MotionPhotoLocator.locate(MemoryMetadataSource(file));
      expect(range, MotionPhotoRange(file.length - video.length, file.length));
    });

    test('sums trailing item lengths after MotionPhoto in Container:Directory', () async {
      final video = _mp4(brand: 'isom', bodyLength: 32);
      final extra = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7]);
      final xmp = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description rdf:about="">
      <Container:Directory>
        <rdf:Seq>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="Primary" Item:Mime="image/jpeg"/>
          </rdf:li>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="MotionPhoto" Item:Mime="video/mp4" Item:Length="${video.length}"/>
          </rdf:li>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="GainMap" Item:Mime="image/jpeg" Item:Length="${extra.length}"/>
          </rdf:li>
        </rdf:Seq>
      </Container:Directory>
    </rdf:Description>
  </rdf:RDF>
</x:xmpmeta>''';
      final file = _jpegWithXmp(
        xmp,
        Uint8List.fromList([...video, ...extra]),
      );
      final range = await MotionPhotoLocator.locate(MemoryMetadataSource(file));
      final expectedStart = file.length - extra.length - video.length;
      expect(
        range,
        MotionPhotoRange(expectedStart, expectedStart + video.length),
      );
    });

    test('locates legacy GCamera:MicroVideoOffset MP4', () async {
      final video = _mp4(brand: 'mp42', bodyLength: 20);
      final xmp = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description rdf:about=""
      xmlns:GCamera="http://ns.google.com/photos/1.0/camera/"
      GCamera:MicroVideo="1"
      GCamera:MicroVideoOffset="${video.length}"/>
  </rdf:RDF>
</x:xmpmeta>''';
      final file = _jpegWithXmp(xmp, video);
      final range = await MotionPhotoLocator.locate(MemoryMetadataSource(file));
      expect(range, MotionPhotoRange(file.length - video.length, file.length));
    });

    test('locates Samsung versionless inline MotionPhoto_Data without XMP', () async {
      final still = _box('ftyp', Uint8List.fromList(ascii.encode('heic\x00\x00\x00\x00')));
      final video = _mp4(brand: 'mp42', bodyLength: 48);
      final file = _appendSef(still, [
        (type: 0x0a01, key: 'Image_UTC_Data', value: ascii.encode('1603779351746')),
        (type: 0x0a30, key: 'MotionPhoto_Data', value: video),
      ]);
      // Entry starts after `still`, header is 8 bytes + 16-byte key.
      final expectedStart = still.length + _sefEntry(0x0a01, 'Image_UTC_Data', ascii.encode('1603779351746')).length + 8 + 16;
      final range = await MotionPhotoLocator.locate(MemoryMetadataSource(file));
      expect(
        range,
        MotionPhotoRange(expectedStart, expectedStart + video.length),
      );
    });

    test('locates Samsung mpv2 pointer even when XMP Item:Length is bogus', () async {
      final still = _box('ftyp', Uint8List.fromList(ascii.encode('heic\x00\x00\x00\x00')));
      final video = _mp4(brand: 'mp42', bodyLength: 64);
      final videoStart = still.length;
      final pointer = Uint8List.fromList([
        ...ascii.encode('mpv2'),
        ..._be32(videoStart),
        ..._be32(video.length),
      ]);
      final file = _appendSef(
        Uint8List.fromList([...still, ...video]),
        [
          (type: 0x0a30, key: 'MotionPhoto_Data', value: pointer),
          (type: 0x0a31, key: 'MotionPhoto_Version', value: ascii.encode('mpv3')),
        ],
      );
      const bogusXmp = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description GCamera:MotionPhoto="1">
      <Container:Directory>
        <rdf:Seq>
          <rdf:li rdf:parseType="Resource">
            <Container:Item Item:Semantic="MotionPhoto" Item:Mime="video/mp4" Item:Length="68"/>
          </rdf:li>
        </rdf:Seq>
      </Container:Directory>
    </rdf:Description>
  </rdf:RDF>
</x:xmpmeta>''';
      final range = await MotionPhotoLocator.locate(
        MemoryMetadataSource(file),
        xmpPackets: [bogusXmp],
      );
      expect(range, MotionPhotoRange(videoStart, videoStart + video.length));
    });

    test('rejects still-image ftyp brands and plain images', () async {
      final fakeVideo = _mp4(brand: 'heic', bodyLength: 32);
      final xmp = '''
<x:xmpmeta xmlns:x="adobe:ns:meta/">
  <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
    <rdf:Description GCamera:MotionPhoto="1" GCamera:MicroVideoOffset="${fakeVideo.length}"/>
  </rdf:RDF>
</x:xmpmeta>''';
      expect(
        await MotionPhotoLocator.locate(
          MemoryMetadataSource(_jpegWithXmp(xmp, fakeVideo)),
        ),
        isNull,
      );
      expect(
        await MotionPhotoLocator.locate(
          MemoryMetadataSource(_jpegWithXmp('<x:xmpmeta/>', Uint8List(0))),
        ),
        isNull,
      );
    });
  });
}
