import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/pim_limits.dart';

/// VeraCrypt's PBKDF2 iteration count for a non-system volume with a PIM
/// (Common/Pkcs5.c, get_pkcs5_iteration_count).
int iterationsFor(int pim) => 15000 + pim * 1000;

void main() {
  group('clampPim', () {
    test('zero (no PIM) passes through', () {
      expect(clampPim(0), 0);
    });

    test('negative values become 0', () {
      expect(clampPim(-1), 0);
      expect(clampPim(-1000000), 0);
    });

    test('ordinary values pass through', () {
      expect(clampPim(1), 1);
      expect(clampPim(485), 485);
      expect(clampPim(1000), 1000);
      expect(clampPim(2000), 2000);
    });

    test('a PIM above 2000 reaches the engine unchanged', () {
      // The reported bug: PIM 5000 on a volume made with VeraCrypt was being
      // turned into 2000, so the derived key never matched.
      expect(clampPim(2001), 2001);
      expect(clampPim(5000), 5000);
      expect(clampPim(100000), 100000);
      expect(iterationsFor(clampPim(5000)), 5015000);
    });

    test("the limit is VeraCrypt's own", () {
      expect(maxPim, 2147468);
      expect(clampPim(maxPim - 1), maxPim - 1);
      expect(clampPim(maxPim), maxPim);
      expect(clampPim(maxPim + 1), maxPim);
      expect(clampPim(2000000000), maxPim);
    });

    test('maxPim is the largest PIM whose iteration count fits an int32', () {
      const int32Max = 2147483647;
      expect(iterationsFor(maxPim) <= int32Max, isTrue);
      expect(iterationsFor(maxPim + 1) > int32Max, isTrue);
    });
  });
}
