import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/file_type_utils.dart';
import 'package:vaultexplorer/features/browser/gallery/filter/gallery_meta_parser.dart';
import 'package:vaultexplorer/features/browser/metadata/heif_metadata_editor.dart';
import 'package:vaultexplorer/features/browser/metadata/image_metadata_editor.dart';
import 'package:vaultexplorer/features/browser/metadata/image_metadata_reader.dart';
import 'package:vaultexplorer/features/browser/viewer/media_viewer_constants.dart';

void main() {
  group('MediaViewerConstants.hasRealThumbnail', () {
    test('true for a plain image file', () {
      expect(MediaViewerConstants.hasRealThumbnail('vacation.jpg'), isTrue);
    });

    test('true for a plain video file', () {
      expect(MediaViewerConstants.hasRealThumbnail('clip.mp4'), isTrue);
    });

    test('true for a video inside an open archive', () {
      expect(
        MediaViewerConstants.hasRealThumbnail('clip.mp4', insideArchive: true),
        isTrue,
      );
    });

    test('an image inside an open archive is unaffected', () {
      expect(
        MediaViewerConstants.hasRealThumbnail(
          'vacation.jpg',
          insideArchive: true,
        ),
        isTrue,
      );
    });

    test('false for a placeholder image mid-import', () {
      // A placeholder renders as a generic icon with a progress spinner
      // until the transfer finishes, regardless of its eventual type --
      // hiding its name at that point would make it anonymous too.
      expect(
        MediaViewerConstants.hasRealThumbnail(
          'vacation.jpg',
          isPlaceholder: true,
        ),
        isFalse,
      );
    });

    test('false for non-visual document/archive types', () {
      for (final name in ['report.pdf', 'backup.zip', 'notes.docx',
          'song.mp3', 'readme.txt']) {
        expect(
          MediaViewerConstants.hasRealThumbnail(name),
          isFalse,
          reason: '$name should fall back to a generic icon',
        );
      }
    });

    test('false for an APK, which renders as a centred icon', () {
      // An APK does get a thumbnail -- its own launcher icon -- but it's
      // drawn at icon size inside the cell rather than filling it, so it
      // needs its name label for the same reason a PDF does.
      expect(MediaViewerConstants.hasRealThumbnail('signal.apk'), isFalse);
    });

    test('false for vault item pseudo-files regardless of extension name', () {
      // Vault items (passwords, cards, etc.) always render with a fixed
      // icon, even though "password" isn't a real file extension.
      expect(
        MediaViewerConstants.hasRealThumbnail('My Bank.password'),
        isFalse,
      );
    });

    test('false for other vault item extensions too', () {
      expect(
        MediaViewerConstants.hasRealThumbnail('Some Card.paymentCard'),
        isFalse,
      );
    });
  });

  group('image formats', () {
    // Everything here decodes today (BitmapFactory / ImageDecoder and Flutter's
    // codecs sniff the bytes); the extension list is only the gate in front.
    const decodable = [
      'jpg', 'jpeg', 'jpe', 'jfif', 'png', 'gif', 'webp', //
      'bmp', 'ico', 'avif', 'heic', 'heif', 'hif',
    ];

    test('every decodable format opens in the viewer and gets a thumbnail', () {
      for (final ext in decodable) {
        for (final name in ['photo.$ext', 'PHOTO.${ext.toUpperCase()}']) {
          expect(MediaViewerConstants.isImage(name), isTrue, reason: name);
          expect(MediaViewerConstants.isSupported(name), isTrue, reason: name);
          expect(MediaViewerConstants.hasRealThumbnail(name), isTrue, reason: name);
          expect(MediaViewerConstants.isVideo(name), isFalse, reason: name);
          expect(MediaViewerConstants.isAudio(name), isFalse, reason: name);
        }
      }
    });

    test('BMP specifically (it used to be skipped everywhere)', () {
      expect(MediaViewerConstants.imageExtensions, contains('bmp'));
      expect(MediaViewerConstants.isImage('scan.bmp'), isTrue);
      expect(MediaViewerConstants.isImage('Scan.BMP'), isTrue);
    });

    test('formats nothing in the app can decode are not offered as images', () {
      // FileKind.image still gives these an image icon, but listing them here
      // would send them to decoders that cannot read them (broken tiles and an
      // "invalid image" page). Revisit if a decoder is ever added.
      for (final ext in ['svg', 'tif', 'tiff', 'jxl', 'psd', 'dng', 'cr2', 'nef']) {
        expect(
          MediaViewerConstants.isImage('file.$ext'),
          isFalse,
          reason: '.$ext has no decoder',
        );
      }
    });

    test('every listed extension is an image FileKind (icon agrees with the viewer)', () {
      for (final ext in MediaViewerConstants.imageExtensions) {
        expect(fileKindOf('x.$ext'), FileKind.image, reason: '.$ext');
      }
    });

    test('the list has no duplicates and is all lower case', () {
      final list = MediaViewerConstants.imageExtensions;
      expect(list.toSet().length, list.length);
      for (final ext in list) {
        expect(ext, ext.toLowerCase());
        expect(ext.startsWith('.'), isFalse);
      }
    });

    test('every extension a metadata parser, reader or editor handles is openable', () {
      // The metadata code was written for these formats long before the viewer
      // gate listed them; this keeps the two from drifting apart again.
      final listed = MediaViewerConstants.imageExtensions.toSet();
      final handled = <String, Set<String>>{
        'GalleryMetaParser.parsedExtensions': GalleryMetaParser.parsedExtensions,
        'ImageMetadataReader.readableExtensions':
            ImageMetadataReader.readableExtensions,
        'ImageMetadataEditor.supportedExtensions':
            ImageMetadataEditor.supportedExtensions,
        'HeifMetadataEditor.extensions': HeifMetadataEditor.extensions,
      };
      handled.forEach((source, extensions) {
        expect(
          extensions.difference(listed),
          isEmpty,
          reason: '$source lists formats MediaViewerConstants.imageExtensions does not',
        );
      });
    });

    test('the Kotlin comic-cover list (BookCover.PAGE_EXTENSIONS) is the same set', () {
      // The reader builds comic pages from imageExtensions; the cover is picked
      // natively from BookCover's own copy. If they differ, a comic whose first
      // page is (say) a BMP gets a different page as its thumbnail.
      final source = File(
        'android/app/src/main/kotlin/com/aeidolon/vaultexplorer/reader/BookCover.kt',
      ).readAsStringSync();
      final match = RegExp(r'PAGE_EXTENSIONS\s*=\s*setOf\(([^)]*)\)').firstMatch(source);
      expect(match, isNotNull, reason: 'could not find PAGE_EXTENSIONS in BookCover.kt');
      final kotlin = RegExp(r'"([^"]+)"')
          .allMatches(match!.group(1)!)
          .map((m) => m.group(1)!)
          .toSet();
      final dart = MediaViewerConstants.imageExtensions.toSet();
      expect(kotlin.difference(dart), isEmpty, reason: 'only in BookCover.kt');
      expect(dart.difference(kotlin), isEmpty, reason: 'missing from BookCover.kt');
    });
  });

  group('extension lookups', () {
    test('are case-insensitive and use only the text after the last dot', () {
      expect(MediaViewerConstants.isImage('Holiday.JPG'), isTrue);
      expect(MediaViewerConstants.isVideo('clip.final.MkV'), isTrue);
      expect(MediaViewerConstants.isAudio('a.b.FLAC'), isTrue);
      expect(MediaViewerConstants.isImage('photo.jpg.txt'), isFalse);
      expect(MediaViewerConstants.isVideo('movie.mp4.'), isFalse);
      expect(MediaViewerConstants.isSupported('notes.pdf'), isFalse);
      expect(MediaViewerConstants.isSupported('song.mp3'), isTrue);
    });

    test('a folder with a dot in its name does not give a bare file an extension', () {
      expect(MediaViewerConstants.isImage('v1.jpg/readme'), isFalse);
    });

    test('hasRealThumbnail still compares vault-item extensions case-sensitively', () {
      expect(MediaViewerConstants.hasRealThumbnail('photo.jpg'), isTrue);
      expect(MediaViewerConstants.hasRealThumbnail('Photo.PNG'), isTrue);
      expect(MediaViewerConstants.hasRealThumbnail('a.password'), isFalse);
      expect(MediaViewerConstants.hasRealThumbnail('doc.pdf'), isFalse);
      expect(MediaViewerConstants.hasRealThumbnail('photo.jpg', isPlaceholder: true), isFalse);
    });
  });
  group('MediaViewerConstants.withKindOverride ("Open as...")', () {
    test('forces the kind for the exact path while the body runs', () async {
      await MediaViewerConstants.withKindOverride(
        'stuff/clip.dat',
        MediaKind.video,
        () async {
          expect(MediaViewerConstants.isVideo('stuff/clip.dat'), isTrue);
          expect(MediaViewerConstants.isImage('stuff/clip.dat'), isFalse);
          expect(MediaViewerConstants.isAudio('stuff/clip.dat'), isFalse);
          expect(MediaViewerConstants.isSupported('stuff/clip.dat'), isTrue);
        },
      );
    });

    test('a forced kind overrides what the extension says', () async {
      await MediaViewerConstants.withKindOverride(
        'song.mp4',
        MediaKind.audio,
        () async {
          expect(MediaViewerConstants.isAudio('song.mp4'), isTrue);
          expect(MediaViewerConstants.isVideo('song.mp4'), isFalse);
        },
      );
    });

    test('is removed afterwards, including when the body throws', () async {
      await expectLater(
        MediaViewerConstants.withKindOverride(
          'noext',
          MediaKind.image,
          () async => throw StateError('viewer failed'),
        ),
        throwsStateError,
      );
      expect(MediaViewerConstants.isImage('noext'), isFalse);
      expect(MediaViewerConstants.isSupported('noext'), isFalse);
    });

    test('does not leak to other paths or to the bare entry name', () async {
      await MediaViewerConstants.withKindOverride(
        'dir/clip.dat',
        MediaKind.video,
        () async {
          expect(MediaViewerConstants.isVideo('clip.dat'), isFalse);
          expect(MediaViewerConstants.isVideo('dir/other.dat'), isFalse);
        },
      );
    });

    test('restores an outer override for the same path when nested', () async {
      await MediaViewerConstants.withKindOverride(
        'x.dat',
        MediaKind.image,
        () async {
          await MediaViewerConstants.withKindOverride(
            'x.dat',
            MediaKind.video,
            () async => expect(MediaViewerConstants.isVideo('x.dat'), isTrue),
          );
          expect(MediaViewerConstants.isImage('x.dat'), isTrue);
        },
      );
    });
  });
}
