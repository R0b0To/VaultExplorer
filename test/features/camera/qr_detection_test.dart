import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/camera/qr/qr_detection.dart';

void main() {
  test('a code stays while seen and leaves some time after', () {
    fakeAsync((async) {
      final qr = QrDetection(holdFor: const Duration(seconds: 5));
      expect(qr.see('https://a.com'), isTrue);
      async.elapse(const Duration(seconds: 4));
      expect(qr.see('https://a.com'), isFalse);
      async.elapse(const Duration(seconds: 4));
      expect(qr.value, isNotNull);
      async.elapse(const Duration(seconds: 2));
      expect(qr.value, isNull);
      qr.dispose();
    });
  });

  test('a dismissed code returns only after another one', () {
    final qr = QrDetection();
    qr.see('one');
    qr.dismiss();
    expect(qr.see('one'), isFalse);
    expect(qr.see('two'), isTrue);
    expect(qr.see('one'), isTrue);
    qr.dispose();
  });

  test('while busy the code neither expires nor changes', () {
    fakeAsync((async) {
      final qr = QrDetection(holdFor: const Duration(seconds: 1))..see('one');
      var done = false;
      qr.whileBusy(() => Future<void>.delayed(const Duration(seconds: 10))).then((_) => done = true);
      async.elapse(const Duration(seconds: 5));
      expect(qr.see('two'), isFalse);
      expect(qr.value!.raw, 'one');
      async.elapse(const Duration(seconds: 7));
      expect(done, isTrue);
      expect(qr.value, isNull);
      qr.dispose();
    });
  });

  test('closing the screen during an action is harmless', () async {
    final qr = QrDetection()..see('one');
    final action = qr.whileBusy(() async => qr.dispose());
    await action;
    qr.clear();
  });
}
