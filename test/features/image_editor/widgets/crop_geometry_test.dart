import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/features/image_editor/widgets/crop_geometry.dart';

void main() {
  const image = Size(600, 400);

  Rect drag(Rect start, CropGrab grab, Offset by, {double? ratio}) =>
      dragCropRect(
        start: start,
        grab: grab,
        drag: by,
        imageSize: image,
        angleRad: 0,
        aspectRatio: ratio,
      );

  test('the whole side of the box is grabbable, inside and out', () {
    const rect = Rect.fromLTRB(100, 100, 500, 300);
    expect(cropGrabAt(rect, const Offset(75, 150)), CropGrab.left);
    expect(cropGrabAt(rect, const Offset(450, 320)), CropGrab.bottom);
    expect(cropGrabAt(rect, const Offset(510, 90)), CropGrab.topRight);
    expect(cropGrabAt(rect, rect.center), CropGrab.move);
    expect(cropGrabAt(rect, const Offset(40, 150)), isNull);
  });

  test('overshooting the photo does not push the opposite edge', () {
    const start = Rect.fromLTRB(100, 50, 500, 350);
    expect(
      drag(start, CropGrab.right, const Offset(900, 0)),
      rectMoreOrLessEquals(
        const Rect.fromLTRB(100, 50, 600, 350),
        epsilon: 1e-6,
      ),
    );
  });

  test('a corner stopped on one axis keeps moving on the other', () {
    const start = Rect.fromLTRB(100, 50, 600, 350);
    expect(
      drag(start, CropGrab.bottomRight, const Offset(50, -100)),
      rectMoreOrLessEquals(
        const Rect.fromLTRB(100, 50, 600, 250),
        epsilon: 1e-6,
      ),
    );
  });

  test('a locked corner resizes from vertical movement too', () {
    const start = Rect.fromLTWH(100, 100, 200, 200);
    final result = drag(
      start,
      CropGrab.bottomRight,
      const Offset(0, 60),
      ratio: 1,
    );
    expect(result, const Rect.fromLTWH(100, 100, 230, 230));
  });

  test('a locked edge slides off the photo side instead of sticking', () {
    const start = Rect.fromLTWH(0, 0, 200, 200);
    expect(
      drag(start, CropGrab.bottom, const Offset(0, 100), ratio: 1),
      rectMoreOrLessEquals(const Rect.fromLTWH(0, 0, 300, 300)),
    );
  });
}
