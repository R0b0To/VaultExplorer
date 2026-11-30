import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/api/quick_capture_api.dart';

void main() {
  const token = '0123456789abcdef0123456789abcdef';

  group('ScratchpadHandle', () {
    test('builds and parses a handle', () {
      final handle = ScratchpadHandle.build(token, 1);
      expect(handle, 'scratchpad://$token/1');
      expect(ScratchpadHandle.isHandle(handle), isTrue);
      expect(ScratchpadHandle.tokenOf(handle), token);
    });

    test('a plain file path is not a handle', () {
      const path = '/data/user/0/app/cache/vx_vid_123.mp4';
      expect(ScratchpadHandle.isHandle(path), isFalse);
      expect(ScratchpadHandle.tokenOf(path), isNull);
    });

    test('nextVersion keeps the token and bumps the version', () {
      final v1 = ScratchpadHandle.build(token, 1);
      final v2 = ScratchpadHandle.nextVersion(v1);
      expect(v2, 'scratchpad://$token/2');
      expect(ScratchpadHandle.tokenOf(v2), token);
      expect(ScratchpadHandle.nextVersion(v2), 'scratchpad://$token/3');
    });

    test('a handle without a version starts counting at 1', () {
      expect(
        ScratchpadHandle.nextVersion('scratchpad://$token'),
        'scratchpad://$token/1',
      );
    });

    test('nextVersion leaves a non-handle alone', () {
      expect(ScratchpadHandle.nextVersion('/tmp/a.mp4'), '/tmp/a.mp4');
    });
  });
}
