import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/app/semantics_switch.dart';

void main() {
  test('when semantics are enabled, the child is returned untouched', () {
    const child = SizedBox();
    expect(
      identical(semanticsSwitch(child, disableSemantics: false), child),
      isTrue,
    );
  });

  test('when semantics are disabled, the child is excluded', () {
    const child = SizedBox();
    final result = semanticsSwitch(child, disableSemantics: true);
    expect(result, isA<ExcludeSemantics>());
    expect((result as ExcludeSemantics).child, same(child));
  });
}
