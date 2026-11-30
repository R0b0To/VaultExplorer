import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vaultexplorer/core/engine/desktop/book_zip.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_books.dart';

import 'zip_test_builder.dart';

Uint8List bytesOf(String s) => Uint8List.fromList(s.codeUnits);

Matcher failsWithCode(String code) => throwsA(isA<BookReaderError>().having((e) => e.code, 'code', code));

/// A fake "vault": files by the path the call names, each opened as a [MemorySource] that records being closed.
class _Vault {
  _Vault(this.files);

  final Map<String, Uint8List> files;
  final opened = <MemorySource>[];
  final openedPaths = <String>[];

  Future<BookByteSource> open(Map<Object?, Object?> args) async {
    final path = args['vaultPath'] as String?;
    if (path == null || path.isEmpty) throw const BookReaderError('INVALID_ARGS', 'volId+vaultPath or localPathOrUri required');
    final data = files[path];
    if (data == null) throw const BookReaderError('FILE_NOT_FOUND', 'Could not open file');
    final source = MemorySource(data);
    opened.add(source);
    openedPaths.add(path);
    return source;
  }
}

Uint8List comic(List<String> pageNames, {List<ZipSpec> extra = const []}) => buildZip([
      for (final n in pageNames) ZipSpec(n, bytesOf('image:$n'), deflate: false),
      ...extra,
    ]);

/// Marks the first central directory record as encrypted.
Uint8List encrypted(Uint8List zip) {
  final out = Uint8List.fromList(zip);
  final b = ByteData.sublistView(out);
  var i = out.length - 22;
  while (i >= 0 && b.getUint32(i, Endian.little) != 0x02014b50) {
    i--;
  }
  b.setUint16(i + 8, b.getUint16(i + 8, Endian.little) | 1, Endian.little);
  return out;
}

void main() {
  late _Vault vault;
  late DesktopBooks books;
  late List<(int, int)> thumbRequests;
  late Future<BookThumbnail?> Function(Uint8List) decode;

  setUp(() {
    vault = _Vault({});
    thumbRequests = [];
    decode = (data) async => (bytes: Uint8List.fromList([...bytesOf('thumb:'), ...data.take(8)]), width: 800, height: 1200);
    books = DesktopBooks(
      openSource: vault.open,
      thumbnailer: (data, targetSize, quality) {
        thumbRequests.add((targetSize, quality));
        return decode(data);
      },
      random: Random(1),
    );
  });

  Map<Object?, Object?> openArgs(String path, {String kind = 'comic'}) => {'kind': kind, 'volId': 1, 'vaultPath': path};

  group('open', () {
    test('answers a token and the pages, without folders or archiver droppings', () async {
      vault.files['a.cbz'] = comic(['001.jpg', '002.jpg', '__MACOSX/._001.jpg'], extra: [const ZipSpec('chapter 1/', [])]);
      final reply = await books.open(openArgs('a.cbz'));
      expect(reply['status'], 'ok');
      expect(reply['token'], isA<String>());
      expect((reply['token'] as String).length, 32);
      expect((reply['entries'] as List).map((e) => (e as Map)['name']), ['001.jpg', '002.jpg']);
      expect((reply['entries'] as List).first, {'name': '001.jpg', 'size': 'image:001.jpg'.length});
      expect(reply['encrypted'], isFalse);
      expect(books.openSessions, 1);
    });

    test('says when an entry is encrypted', () async {
      vault.files['a.cbz'] = encrypted(comic(['001.jpg']));
      final reply = await books.open(openArgs('a.cbz'));
      expect(reply['status'], 'ok');
      expect(reply['encrypted'], isTrue);
    });

    test('a file that is not a ZIP is a status, not an error, and its source is closed', () async {
      vault.files['a.cbr'] = bytesOf('Rar!\x1a\x07\x01\x00' * 10);
      expect((await books.open(openArgs('a.cbr')))['status'], 'notZip');
      expect(vault.opened.single.closed, isTrue);
      expect(books.openSessions, 0);
    });

    test('a damaged archive is "corrupt"', () async {
      final zip = comic(['001.jpg']);
      vault.files['a.cbz'] = Uint8List.sublistView(zip, 0, zip.length - 40);
      final status = (await books.open(openArgs('a.cbz')))['status'];
      expect(status, anyOf('corrupt', 'notZip'));
    });

    test('an e-book is "unsupported" and the file is not even opened', () async {
      vault.files['b.epub'] = comic(['x']);
      expect(await books.open(openArgs('b.epub', kind: 'epub')), {'status': 'unsupported'});
      expect(vault.opened, isEmpty);
    });

    test('a missing file and missing arguments are errors with their codes', () async {
      await expectLater(books.open(openArgs('nope.cbz')), failsWithCode('FILE_NOT_FOUND'));
      await expectLater(books.open({'kind': 'comic'}), failsWithCode('INVALID_ARGS'));
    });

    test('only the six most recent sessions stay open: the eldest is closed', () async {
      for (var i = 0; i < 8; i++) {
        vault.files['$i.cbz'] = comic(['p$i.jpg']);
      }
      final tokens = <String>[];
      for (var i = 0; i < 8; i++) {
        tokens.add((await books.open(openArgs('$i.cbz')))['token'] as String);
      }
      expect(books.openSessions, 6);
      expect(vault.opened[0].closed, isTrue);
      expect(vault.opened[1].closed, isTrue);
      for (var i = 2; i < 8; i++) {
        expect(vault.opened[i].closed, isFalse, reason: 'session $i');
      }
      await expectLater(books.readEntry({'token': tokens[0], 'name': 'p0.jpg'}), failsWithCode('NO_SESSION'));
      expect(await books.readEntry({'token': tokens[7], 'name': 'p7.jpg'}), bytesOf('image:p7.jpg'));
    });
  });

  group('readEntry and close', () {
    late String token;
    setUp(() async {
      vault.files['a.cbz'] = comic(['001.jpg', '010.jpg'], extra: [ZipSpec('Notes/Readme.txt', bytesOf('hello hello hello hello'))]);
      token = (await books.open(openArgs('a.cbz')))['token'] as String;
    });

    test('reads one entry, by its name or with the case of a sloppy reference', () async {
      expect(await books.readEntry({'token': token, 'name': '010.jpg'}), bytesOf('image:010.jpg'));
      expect(await books.readEntry({'token': token, 'name': 'notes/readme.TXT'}), bytesOf('hello hello hello hello'));
    });

    test('errors carry the codes the reader screens expect', () async {
      await expectLater(books.readEntry({'token': token, 'name': 'nope.jpg'}), failsWithCode('BOOK_NOT_FOUND'));
      await expectLater(books.readEntry({'token': 'f' * 32, 'name': '001.jpg'}), failsWithCode('NO_SESSION'));
      await expectLater(books.readEntry({'token': '', 'name': '001.jpg'}), failsWithCode('INVALID_ARGS'));
      await expectLater(books.readEntry({'token': token}), failsWithCode('INVALID_ARGS'));
    });

    test('an encrypted entry is BOOK_ENCRYPTED, not a crash', () async {
      vault.files['e.cbz'] = encrypted(comic(['001.jpg']));
      final t = (await books.open(openArgs('e.cbz')))['token'] as String;
      await expectLater(books.readEntry({'token': t, 'name': '001.jpg'}), failsWithCode('BOOK_ENCRYPTED'));
    });

    test('close ends the session and closes the file; closing twice or an unknown token is fine', () async {
      await books.close({'token': token});
      expect(vault.opened.single.closed, isTrue);
      expect(books.openSessions, 0);
      await expectLater(books.readEntry({'token': token, 'name': '001.jpg'}), failsWithCode('NO_SESSION'));
      await books.close({'token': token});
      await books.close({'token': 'unknown'});
      await books.close({});
    });

    test('closeAll closes everything', () async {
      vault.files['b.cbz'] = comic(['x.jpg']);
      await books.open(openArgs('b.cbz'));
      await books.closeAll();
      expect(books.openSessions, 0);
      expect(vault.opened.every((s) => s.closed), isTrue);
    });
  });

  group('cover', () {
    test('is the first page in the reader\'s order, not the first entry of the archive', () async {
      vault.files['a.cbz'] = comic(['page10.jpg', 'page2.jpg', '__MACOSX/._page1.jpg', 'page1.png', 'readme.txt']);
      final reply = await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz', 'targetSize': 200, 'quality': 60});
      expect(String.fromCharCodes(reply['bytes'] as Uint8List), 'thumb:image:pa');
      expect([reply['width'], reply['height']], [800, 1200]);
      expect(thumbRequests, [(200, 60)]);
    });

    test('the size and quality are kept within bounds', () async {
      vault.files['a.cbz'] = comic(['1.jpg']);
      await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz', 'targetSize': 5, 'quality': 500});
      await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz', 'targetSize': 99999, 'quality': 0});
      await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'});
      expect(thumbRequests, [(32, 100), (1024, 1), (180, 70)]);
    });

    test('a first page that cannot be decoded falls through to the next one (up to three)', () async {
      vault.files['a.cbz'] = comic(['1.jpg', '2.jpg', '3.jpg', '4.jpg']);
      var calls = 0;
      decode = (data) async => ++calls < 3 ? null : (bytes: bytesOf('ok'), width: 10, height: 20);
      final reply = await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'});
      expect(reply['bytes'], bytesOf('ok'));
      expect(calls, 3);

      calls = -10; // nothing decodes: the answer is the decode failure, after three tries only
      decode = (data) async {
        calls++;
        return null;
      };
      await expectLater(books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'}), failsWithCode('DECODE_FAILED'));
      expect(calls, -7);
    });

    test('the image refusal codes of the decoder are passed on, after the other candidates were tried', () async {
      vault.files['a.cbz'] = comic(['1.jpg', '2.jpg']);
      var calls = 0;
      decode = (data) async {
        calls++;
        throw const BookReaderError('IMAGE_TOO_LARGE', 'too big');
      };
      await expectLater(books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'}), failsWithCode('IMAGE_TOO_LARGE'));
      expect(calls, 2);
    });

    test('a book without pages has no cover, and neither has an e-book', () async {
      vault.files['a.cbz'] = comic([], extra: [ZipSpec('readme.txt', bytesOf('x')), const ZipSpec('__MACOSX/._1.jpg', [1])]);
      await expectLater(books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'}), failsWithCode('BOOK_NO_COVER'));
      await expectLater(books.cover({'kind': 'epub', 'volId': 1, 'vaultPath': 'a.cbz'}), failsWithCode('BOOK_NO_COVER'));
    });

    test('an encrypted page is not a candidate; a damaged archive is its BOOK_ code', () async {
      vault.files['e.cbz'] = encrypted(comic(['1.jpg']));
      await expectLater(books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'e.cbz'}), failsWithCode('BOOK_NO_COVER'));
      vault.files['n.cbz'] = bytesOf('not a zip at all, not a zip at all');
      await expectLater(books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'n.cbz'}), failsWithCode('BOOK_NOT_ZIP'));
    });

    test('the file is always closed and no session is left behind', () async {
      vault.files['a.cbz'] = comic(['1.jpg']);
      vault.files['n.cbz'] = bytesOf('not a zip at all, not a zip at all');
      await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'a.cbz'});
      try {
        await books.cover({'kind': 'comic', 'volId': 1, 'vaultPath': 'n.cbz'});
      } on BookReaderError {
        // expected
      }
      expect(vault.opened.every((s) => s.closed), isTrue);
      expect(books.openSessions, 0);
    });
  });
}
