import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/widgets/thumbnail/thumbnail_concurrency.dart';

void main() {
  Future<List<Object>> escapedErrors(void Function() body) async {
    final errors = <Object>[];
    await runZonedGuarded(() async {
      body();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }, (e, _) => errors.add(e));
    return errors;
  }

  test('handles a failed Future<void>', () async {
    final errors = await escapedErrors(
      () => unawaited(Future<void>.error(StateError('boom'))),
    );
    expect(errors, isEmpty);
  });

  test('handles a failed future that carries a value', () async {
    final errors = await escapedErrors(
      () => unawaited(Future<bool>.error(StateError('boom'))),
    );
    expect(errors, isEmpty);
  });

  test('accepts null', () {
    unawaited(null);
  });
}
