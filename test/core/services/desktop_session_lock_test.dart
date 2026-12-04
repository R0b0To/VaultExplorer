import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/services/desktop_session_lock.dart';

void main() {
  test('the channel is the one the runner plugins send on', () {
    expect(DesktopSessionLockSource.channelName, 'vaultexplorer/session_lock');
  });

  test('every sessionLocked call is one lock, whatever the reason says', () async {
    var locks = 0;
    final source = DesktopSessionLockSource(onLock: () => locks++);

    await source.handleCall(const MethodCall('sessionLocked', 'session-lock'));
    await source.handleCall(const MethodCall('sessionLocked', 'suspend'));
    await source.handleCall(const MethodCall('sessionLocked'));

    expect(locks, 3);
  });

  test('a call it does not know is refused and locks nothing', () async {
    var locks = 0;
    final source = DesktopSessionLockSource(onLock: () => locks++);

    await expectLater(source.handleCall(const MethodCall('somethingElse')), throwsA(isA<MissingPluginException>()));
    expect(locks, 0);
  });
}
