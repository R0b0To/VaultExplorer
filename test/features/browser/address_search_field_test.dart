import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/browser/widgets/address_search_field.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

void main() {
  // The app theme fills and pads every text field (app_theme.dart). The search box is a 32px pill that
  // draws its own background, so that themed decoration must not reach it: it pushed the text below
  // the middle of the box. Run as a desktop platform, whose compact visual density is part of the
  // decoration's layout.
  testWidgets('the hint and the typed text sit in the vertical middle of the box', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            hintStyle: TextStyle(fontSize: 16),
          ),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 260,
              child: AddressSearchField(
                query: '',
                hintText: 'Search all subfolders…',
                onChanged: (_) {},
                onClear: () {},
                onDeepSearchToggle: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    final box = tester.getRect(find.byType(AddressSearchField));
    expect(box.height, 32);
    final hint = tester.getRect(find.text('Search all subfolders…'));
    expect(hint.center.dy, moreOrLessEquals(box.center.dy, epsilon: 1));

    await tester.enterText(find.byType(TextField), 'report');
    await tester.pump();
    final text = tester.getRect(find.byType(EditableText));
    expect(text.center.dy, moreOrLessEquals(box.center.dy, epsilon: 1));
    debugDefaultTargetPlatformOverride = null;
  });
}
