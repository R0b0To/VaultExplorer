import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/app/semantics_switch.dart';

void main() {
  test('without VE_NO_SEMANTICS the child is returned untouched', () {
    const child = SizedBox();
    expect(identical(semanticsSwitch(child), child), isTrue);
  });
}
