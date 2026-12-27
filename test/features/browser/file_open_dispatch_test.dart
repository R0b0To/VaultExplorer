import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/browser/file_open_dispatch.dart';

void main() {
  group('decideFileOpenAction — needsSystemAppForLocal short-circuits everything', () {
    test('wins even over a saved preference that would otherwise apply', () {
      final action = decideFileOpenAction(
        ext: 'mp3',
        extensionPreference: 'editor',
        needsSystemAppForLocal: true,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenWithSystemApp>());
      expect((action as OpenWithSystemApp).packageName, isNull);
    });
  });

  group('decideFileOpenAction — saved preference, in priority order', () {
    test("'editor' opens the text editor", () {
      final action = decideFileOpenAction(
        ext: 'txt',
        extensionPreference: 'editor',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInEditor>());
    });

    test("'media' opens the media viewer", () {
      final action = decideFileOpenAction(
        ext: 'jpg',
        extensionPreference: 'media',
        needsSystemAppForLocal: false,
        isSupportedMedia: true,
      );
      expect(action, isA<OpenInMediaViewer>());
    });

    test("'pdf' opens the PDF viewer", () {
      final action = decideFileOpenAction(
        ext: 'pdf',
        extensionPreference: 'pdf',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInPdfViewer>());
    });

    test("'html' opens the HTML viewer", () {
      final action = decideFileOpenAction(
        ext: 'html',
        extensionPreference: 'html',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInHtmlViewer>());
    });

   test("'markdown' opens the editor", () {
      final action = decideFileOpenAction(
        ext: 'md',
        extensionPreference: 'markdown',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInEditor>());
    });

    test("'package:<name>' opens with that remembered app", () {
      final action = decideFileOpenAction(
        ext: 'epub',
        extensionPreference: 'package:com.example.reader',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenWithSystemApp>());
      expect((action as OpenWithSystemApp).packageName, 'com.example.reader');
    });

    test("'external' opens the system app picker", () {
      final action = decideFileOpenAction(
        ext: 'docx',
        extensionPreference: 'external',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenWithSystemApp>());
      expect((action as OpenWithSystemApp).packageName, isNull);
    });

    test('an unrecognized preference value falls through to the extension fallback, not the dialog directly', () {
      final action = decideFileOpenAction(
        ext: 'pdf',
        extensionPreference: 'some_stale_value',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInPdfViewer>());
    });
  });

  group('decideFileOpenAction — no preference, extension-based fallback', () {
    test('supported media opens the media viewer regardless of extension', () {
      final action = decideFileOpenAction(
        ext: 'weirdext',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: true,
      );
      expect(action, isA<OpenInMediaViewer>());
    });

    test("'pdf' extension opens the PDF viewer", () {
      final action = decideFileOpenAction(
        ext: 'pdf',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInPdfViewer>());
    });

    test("'html' and 'htm' both open the HTML viewer", () {
      for (final ext in ['html', 'htm']) {
        final action = decideFileOpenAction(
          ext: ext,
          extensionPreference: null,
          needsSystemAppForLocal: false,
          isSupportedMedia: false,
        );
        expect(action, isA<OpenInHtmlViewer>(), reason: 'ext=$ext');
      }
    });

    test("'txt' opens the text editor by default", () {
      final action = decideFileOpenAction(
        ext: 'txt',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInEditor>());
    });

     test("'md' and 'markdown' both open the editor", () {
      for (final ext in ['md', 'markdown']) {
        final action = decideFileOpenAction(
          ext: ext,
          extensionPreference: null,
          needsSystemAppForLocal: false,
          isSupportedMedia: false,
        );
        expect(action, isA<OpenInEditor>(), reason: 'ext=$ext');
      }
    });

    test('.apk with no preference asks installer vs. ZIP', () {
      final action = decideFileOpenAction(
        ext: 'apk',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<ShowApkOpenChooser>());
    });

    test("a remembered 'installer' choice installs the .apk", () {
      final action = decideFileOpenAction(
        ext: 'apk',
        extensionPreference: 'installer',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<InstallApk>());
    });

    test("a remembered 'archive' choice opens the .apk as a ZIP", () {
      final action = decideFileOpenAction(
        ext: 'apk',
        extensionPreference: 'archive',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenAsArchive>());
    });

    test("'installer' / 'archive' are ignored for any other extension", () {
      // Only the APK chooser ever saves these; a stray value (hand-edited
      // settings) must not install or archive-scan an unrelated file.
      for (final pref in ['installer', 'archive']) {
        final action = decideFileOpenAction(
          ext: 'xyz',
          extensionPreference: pref,
          needsSystemAppForLocal: false,
          isSupportedMedia: false,
        );
        expect(action, isA<ShowOpenWithDialog>(), reason: 'pref=$pref');
      }
    });

    test('a saved preference still beats the installer for .apk', () {
      // An APK is a ZIP, so pointing it at an archive tool or an APK
      // analyser is a legitimate thing to have chosen.
      final action = decideFileOpenAction(
        ext: 'apk',
        extensionPreference: 'package:com.example.apkinspector',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenWithSystemApp>());
      expect(
        (action as OpenWithSystemApp).packageName,
        'com.example.apkinspector',
      );
    });

    test('anything else shows the open-with dialog', () {
      final action = decideFileOpenAction(
        ext: 'xyz',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<ShowOpenWithDialog>());
    });

    test('empty extension (no dot in filename) shows the open-with dialog', () {
      final action = decideFileOpenAction(
        ext: '',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<ShowOpenWithDialog>());
    });
  });

 
  group('decideFileOpenAction — RTF editor', () {
    test('.rtf opens in the text editor with preview', () {
      final action = decideFileOpenAction(
        ext: 'rtf',
        extensionPreference: null,
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInEditor>());
    });

    test("a saved 'editor' preference shows the RTF source instead", () {
      final action = decideFileOpenAction(
        ext: 'rtf',
        extensionPreference: 'editor',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenInEditor>());
    });

    test('a remembered external app still wins', () {
      final action = decideFileOpenAction(
        ext: 'rtf',
        extensionPreference: 'package:com.example.office',
        needsSystemAppForLocal: false,
        isSupportedMedia: false,
      );
      expect(action, isA<OpenWithSystemApp>());
      expect((action as OpenWithSystemApp).packageName, 'com.example.office');
    });

    test('other document types still use the open-with dialog', () {
      for (final ext in ['doc', 'docx', 'odt']) {
        final action = decideFileOpenAction(
          ext: ext,
          extensionPreference: null,
          needsSystemAppForLocal: false,
          isSupportedMedia: false,
        );
        expect(action, isA<ShowOpenWithDialog>(), reason: ext);
      }
    });
  });

  group('decideFileOpenAction — comic and e-book readers', () {
    FileOpenAction decide(String ext, {String? pref, bool local = false}) =>
        decideFileOpenAction(
          ext: ext,
          extensionPreference: pref,
          needsSystemAppForLocal: local,
          isSupportedMedia: false,
        );

    test('.epub opens in the e-book reader', () {
      expect(decide('epub'), isA<OpenInEpubReader>());
    });

    test('.cbz and its siblings open in the comic reader', () {
      for (final ext in ['cbz', 'cbr', 'cb7', 'cbt']) {
        expect(decide(ext), isA<OpenInComicReader>(), reason: ext);
      }
    });

    test('saved preferences select the readers for any extension', () {
      expect(decide('zip', pref: 'comic'), isA<OpenInComicReader>());
      expect(decide('txt', pref: 'epub'), isA<OpenInEpubReader>());
    });

    test('a saved external-app choice still beats the built-in reader', () {
      expect(decide('epub', pref: 'external'), isA<OpenWithSystemApp>());
      expect(
        decide('cbz', pref: 'package:org.example.reader'),
        isA<OpenWithSystemApp>(),
      );
    });

    test('needsSystemAppForLocal still short-circuits (the caller only sets it for html)', () {
      expect(decide('epub', local: true), isA<OpenWithSystemApp>());
    });
  });

  group('decideFileOpenAction — a platform without the HTML viewer or the EPUB reader', () {
    FileOpenAction decide(
      String ext, {
      String? pref,
      bool html = false,
      bool epub = false,
      bool local = false,
    }) => decideFileOpenAction(
      ext: ext,
      extensionPreference: pref,
      needsSystemAppForLocal: local,
      isSupportedMedia: false,
      htmlViewerAvailable: html,
      epubReaderAvailable: epub,
    );

    test('with both available (the Android default) nothing changes', () {
      expect(decide('html', html: true, epub: true), isA<OpenInHtmlViewer>());
      expect(decide('htm', html: true, epub: true), isA<OpenInHtmlViewer>());
      expect(decide('epub', html: true, epub: true), isA<OpenInEpubReader>());
      expect(decide('x', pref: 'html', html: true, epub: true), isA<OpenInHtmlViewer>());
      expect(decide('x', pref: 'epub', html: true, epub: true), isA<OpenInEpubReader>());
      expect(
        decideFileOpenAction(
          ext: 'html',
          extensionPreference: null,
          needsSystemAppForLocal: false,
          isSupportedMedia: false,
        ),
        isA<OpenInHtmlViewer>(),
        reason: 'the flags default to true, so existing callers are unchanged',
      );
    });

    test('HTML opens in the text editor', () {
      expect(decide('html'), isA<OpenInEditor>());
      expect(decide('htm'), isA<OpenInEditor>());
    });

    test('an EPUB asks how to open it', () {
      expect(decide('epub'), isA<ShowOpenWithDialog>());
    });

    test('a saved preference for the missing viewer is ignored, not followed into a crash', () {
      expect(decide('html', pref: 'html'), isA<OpenInEditor>());
      expect(decide('epub', pref: 'epub'), isA<ShowOpenWithDialog>());
      expect(decide('xhtml', pref: 'html'), isA<ShowOpenWithDialog>());
    });

    test('preferences and types that do not need the missing viewers are untouched', () {
      expect(decide('html', pref: 'editor'), isA<OpenInEditor>());
      expect(decide('epub', pref: 'external'), isA<OpenWithSystemApp>());
      expect(decide('cbz'), isA<OpenInComicReader>());
      expect(decide('pdf'), isA<OpenInPdfViewer>());
      expect(decide('html', local: true), isA<OpenWithSystemApp>());
    });
  });

  group('decideFileOpenAction — app-encrypted files', () {
    FileOpenAction decide(String ext, {String? pref}) => decideFileOpenAction(
      ext: ext,
      extensionPreference: pref,
      needsSystemAppForLocal: false,
      isSupportedMedia: false,
    );

    test('.vxenc, .aes and .age prompt to decrypt', () {
      for (final ext in ['vxenc', 'aes', 'age']) {
        expect(decide(ext), isA<PromptDecrypt>(), reason: ext);
      }
    });

    test('formats the app cannot decrypt still ask what to open with', () {
      expect(decide('gpg'), isA<ShowOpenWithDialog>());
    });

    test('a saved preference wins over the prompt', () {
      expect(decide('age', pref: 'editor'), isA<OpenInEditor>());
      expect(decide('age', pref: 'external'), isA<OpenWithSystemApp>());
    });
  });
}
