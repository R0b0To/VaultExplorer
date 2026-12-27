import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/archive_file_viewer.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_body_view.dart';
import 'package:vaultexplorer/features/browser/viewer/rtf/rtf_document.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

Uint8List rtf(String source) => Uint8List.fromList(latin1.encode(source));

Widget app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: child),
    );

/// All the text the page shows, in order, including text inside spans.
String shownText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((w) => w.text.toPlainText())
    .join('\n');

void main() {
  testWidgets('preview updates when edited source bytes change', (tester) async {
    await tester.pumpWidget(
      app(RtfBytesView(fileName: 'note.rtf', bytes: rtf(r'{\rtf1 Before}'))),
    );
    expect(shownText(tester), contains('Before'));
    await tester.pumpWidget(
      app(RtfBytesView(fileName: 'note.rtf', bytes: rtf(r'{\rtf1 After}'))),
    );
    expect(shownText(tester), contains('After'));
    expect(shownText(tester), isNot(contains('Before')));
  });

  testWidgets('shows text, list markers and table cells', (tester) async {
    await tester.pumpWidget(
      app(
        RtfBytesView(
          fileName: 'note.rtf',
          bytes: rtf(
            '{\\rtf1 Title\\par{\\listtext 1.\\tab}First item\\par'
            '\\trowd\\cellx1000\\cellx2000\\intbl Left\\cell Right\\cell\\row'
            '\\pard End\\par}',
          ),
        ),
      ),
    );
    final text = shownText(tester);
    for (final expected in ['Title', '1.', 'First item', 'Left', 'Right', 'End']) {
      expect(text, contains(expected));
    }
    expect(find.byType(Table), findsOneWidget);
  });

  testWidgets('bytes that are not RTF show an error, not a crash', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(RtfBytesView(fileName: 'broken.rtf', bytes: rtf('not rtf at all'))),
    );
    expect(find.textContaining('broken.rtf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a link reports its target when tapped', (tester) async {
    String? tapped;
    await tester.pumpWidget(
      app(
        RtfBytesView(
          fileName: 'a.rtf',
          onLinkTap: (url) => tapped = url,
          bytes: rtf(
            '{\\rtf1 {\\field{\\*\\fldinst HYPERLINK "https://example.org"}'
            '{\\fldrslt click here}}}',
          ),
        ),
      ),
    );
    final richText = tester
        .widgetList<RichText>(find.byType(RichText))
        .firstWhere((w) => w.text.toPlainText().contains('click here'));
    TapGestureRecognizer? recognizer;
    richText.text.visitChildren((span) {
      if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
        recognizer = span.recognizer! as TapGestureRecognizer;
        return false;
      }
      return true;
    });
    expect(recognizer, isNotNull);
    recognizer!.onTap!();
    expect(tapped, 'https://example.org');
  });

  testWidgets('pictures the viewer cannot draw become a placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RtfBytesView(
          fileName: 'a.rtf',
          bytes: rtf('{\\rtf1 a{\\pict\\wmetafile8 010009}b}'),
        ),
      ),
    );
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a very long document builds lazily', (tester) async {
    final source = StringBuffer('{\\rtf1 ');
    for (var i = 0; i < 5000; i++) {
      source.write('Paragraph $i\\par ');
    }
    source.write('}');
    await tester.pumpWidget(
      app(RtfBytesView(fileName: 'long.rtf', bytes: rtf(source.toString()))),
    );
    expect(shownText(tester), contains('Paragraph 0'));
    expect(shownText(tester), isNot(contains('Paragraph 4999')));
  });

  group('rtfTextStyle', () {
    const dark = Color(0xFF121212);
    const light = Color(0xFFFFFFFF);
    const onDark = Color(0xFFEEEEEE);
    const onLight = Color(0xFF111111);
    const link = Color(0xFF3366FF);

    test('black text on a dark theme falls back to the theme colour', () {
      final style = rtfTextStyle(
        const RtfCharStyle(color: 0x000000),
        surface: dark,
        onSurface: onDark,
        linkColor: link,
      );
      expect(style.color, onDark);
    });

    test('a colour that stands out is kept', () {
      final style = rtfTextStyle(
        const RtfCharStyle(color: 0xFF0000),
        surface: dark,
        onSurface: onDark,
        linkColor: link,
      );
      expect(style.color, const Color(0xFFFF0000));
      final onWhite = rtfTextStyle(
        const RtfCharStyle(color: 0x000000),
        surface: light,
        onSurface: onLight,
        linkColor: link,
      );
      expect(onWhite.color, const Color(0xFF000000));
    });

    test('highlighted text stays readable on its highlight', () {
      final style = rtfTextStyle(
        const RtfCharStyle(background: 0xFFFF00),
        surface: dark,
        onSurface: onDark,
        linkColor: link,
      );
      expect(style.backgroundColor, const Color(0xFFFFFF00));
      expect(style.color, Colors.black);
    });

    test('size, weight, decorations and links', () {
      final style = rtfTextStyle(
        const RtfCharStyle(
          bold: true,
          italic: true,
          strikethrough: true,
          fontSizeHalfPoints: 48,
          link: 'https://example.org',
        ),
        surface: light,
        onSurface: onLight,
        linkColor: link,
      );
      expect(style.fontSize, 32);
      expect(style.fontWeight, FontWeight.bold);
      expect(style.fontStyle, FontStyle.italic);
      expect(style.color, link);
      expect(style.decoration!.contains(TextDecoration.underline), isTrue);
      expect(style.decoration!.contains(TextDecoration.lineThrough), isTrue);
    });
  });

  testWidgets('an .rtf entry in an archive is rendered, not refused', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ArchiveFileViewer(
          fileName: 'Letter.RTF',
          bytes: rtf('{\\rtf1 Dear {\\b reader}\\par}'),
        ),
      ),
    );
    expect(shownText(tester), contains('Dear reader'));
  });
}
