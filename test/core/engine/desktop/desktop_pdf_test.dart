import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/engine/desktop/book_zip.dart';
import 'package:vaultexplorer/core/engine/desktop/desktop_pdf.dart';

/// Stands in for the `ve_pdf_renderer` process: [onFrame] answers each frame the app writes.
class _FakeRenderer implements Process {
  _FakeRenderer(this.onFrame, {bool ready = true}) {
    _input.stream.listen(_receive);
    if (ready) send(0x80, const []);
  }

  final void Function(_FakeRenderer renderer, int type, Uint8List payload) onFrame;
  final _input = StreamController<List<int>>();
  final _output = StreamController<List<int>>();
  final _pending = <int>[];
  final _exit = Completer<int>();
  bool killed = false;

  @override
  late final IOSink stdin = IOSink(_input.sink);
  @override
  Stream<List<int>> get stdout => _output.stream;
  @override
  Stream<List<int>> get stderr => const Stream.empty();
  @override
  Future<int> get exitCode => _exit.future;
  @override
  int get pid => 1;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    if (killed) return false;
    killed = true;
    unawaited(_output.close());
    _exit.complete(-9);
    return true;
  }

  void send(int type, List<int> payload) {
    if (killed) return;
    _output.add([
      type,
      ..._u32s([payload.length]),
      ...payload,
    ]);
  }

  void _receive(List<int> bytes) {
    _pending.addAll(bytes);
    while (_pending.length >= 5) {
      final length = ByteData.sublistView(Uint8List.fromList(_pending.sublist(1, 5))).getUint32(0, Endian.little);
      if (_pending.length < 5 + length) return;
      final type = _pending[0];
      final payload = Uint8List.fromList(_pending.sublist(5, 5 + length));
      _pending.removeRange(0, 5 + length);
      onFrame(this, type, payload);
    }
  }
}

Uint8List _u32s(List<int> values) {
  final out = ByteData(values.length * 4);
  for (var i = 0; i < values.length; i++) {
    out.setUint32(i * 4, values[i], Endian.little);
  }
  return out.buffer.asUint8List();
}

int _u32(Uint8List bytes, int offset) => ByteData.sublistView(bytes).getUint32(offset, Endian.little);

/// Only the header the app checks.
Uint8List _pngHeader(int width, int height) {
  final out = Uint8List(33)..setAll(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  ByteData.sublistView(out)
    ..setUint32(16, width)
    ..setUint32(20, height);
  return out;
}

class _Source {
  _Source([List<int> bytes = const [10, 20, 30, 40, 50, 60]]) : data = Uint8List.fromList(bytes);

  final Uint8List data;
  bool closed = false;

  late final BookByteSource source = FunctionByteSource(
    size: data.length,
    read: (offset, length) async => Uint8List.sublistView(data, offset, offset + length),
    onClose: () async => closed = true,
  );
}

/// Opens with [pages] pages and renders any size correctly.
void _wellBehaved(_FakeRenderer r, int type, Uint8List payload, {int pages = 2}) {
  switch (type) {
    case 0x01:
      r.send(0x82, _u32s([pages]));
    case 0x02:
      r.send(0x83, _u32s([595, 842]));
    case 0x03:
      r.send(0x84, _pngHeader(_u32(payload, 4), _u32(payload, 8)));
  }
}

DesktopPdf _pdfWith(_FakeRenderer Function() renderer, {Duration? replyTimeout}) => DesktopPdf(
  locate: () => 'renderer',
  start: (_) async => renderer(),
  replyTimeout: replyTimeout ?? const Duration(seconds: 5),
);

Matcher _fails(String code) => throwsA(isA<DesktopPdfError>().having((e) => e.code, 'code', code));

void main() {
  test('serves the ranges the renderer asks for and reports the page count', () async {
    final source = _Source();
    Uint8List? read;
    final renderer = _FakeRenderer((r, type, payload) {
      if (type == 0x01) {
        expect(_u32(payload, 0), source.data.length);
        r.send(0x81, _u32s([1, 0, 3]));
      } else if (type == 0x04) {
        read = payload;
        r.send(0x82, _u32s([7]));
      }
    });
    final pdf = _pdfWith(() => renderer);

    final opened = await pdf.open(source.source);

    expect(opened['pageCount'], 7);
    expect(read, [20, 30, 40]);
    await pdf.close(opened['handle']! as int);
    expect(renderer.killed, isTrue);
    expect(source.closed, isTrue);
  });

  test('a range outside the document ends the renderer', () async {
    final source = _Source();
    final renderer = _FakeRenderer((r, type, _) {
      if (type == 0x01) r.send(0x81, _u32s([4, 0, 3]));
    });
    final pdf = _pdfWith(() => renderer);

    await expectLater(pdf.open(source.source), _fails(kDesktopPdfCrashed));
    expect(renderer.killed, isTrue);
    expect(source.closed, isTrue);
    expect(pdf.openSessions, 0);
  });

  test('a document the renderer rejects is a failed open', () async {
    final source = _Source();
    final renderer = _FakeRenderer((r, type, _) => r.send(0x85, [1]));
    final pdf = _pdfWith(() => renderer);

    await expectLater(pdf.open(source.source), _fails(kDesktopPdfOpenFailed));
    expect(renderer.killed, isTrue);
    expect(source.closed, isTrue);
  });

  test('a renderer that goes silent is killed', () async {
    final renderer = _FakeRenderer((_, _, _) {});
    final pdf = _pdfWith(() => renderer, replyTimeout: const Duration(milliseconds: 100));

    await expectLater(pdf.open(_Source().source), _fails(kDesktopPdfCrashed));
    expect(renderer.killed, isTrue);
  });

  test('a picture of the wrong size is refused, and the document stays dead', () async {
    final renderer = _FakeRenderer((r, type, payload) {
      if (type == 0x03) {
        r.send(0x84, _pngHeader(1, 1));
      } else {
        _wellBehaved(r, type, payload);
      }
    });
    final pdf = _pdfWith(() => renderer);
    final handle = (await pdf.open(_Source().source))['handle']! as int;

    await expectLater(pdf.render(handle, 0, 100, 200), _fails(kDesktopPdfCrashed));
    await expectLater(pdf.pageSize(handle, 0), _fails(kDesktopPdfCrashed));
  });

  test('an oversized render is scaled down to the limits, keeping its shape', () async {
    var asked = <int>[];
    final renderer = _FakeRenderer((r, type, payload) {
      if (type == 0x03) asked = [_u32(payload, 4), _u32(payload, 8)];
      _wellBehaved(r, type, payload);
    });
    final pdf = _pdfWith(() => renderer);
    final handle = (await pdf.open(_Source().source))['handle']! as int;

    await pdf.render(handle, 0, 20000, 40000);

    expect(asked[0] * asked[1], lessThanOrEqualTo(24000000));
    expect(asked[1], lessThanOrEqualTo(16384));
    expect(asked[1] / asked[0], closeTo(2, 0.01));
    await pdf.closeAll();
  });

  test('locking a vault ends its documents and no others', () async {
    final pdf = _pdfWith(() => _FakeRenderer(_wellBehaved));
    final inVault = _Source();
    final other = _Source();
    final a = (await pdf.open(inVault.source, volId: 3))['handle']! as int;
    final b = (await pdf.open(other.source, volId: 4))['handle']! as int;

    await pdf.closeVolume(3);

    expect(inVault.closed, isTrue);
    expect(other.closed, isFalse);
    await expectLater(pdf.pageSize(a, 0), _fails(kDesktopPdfPageSizeFailed));
    expect((await pdf.pageSize(b, 0))['width'], 595);
    await pdf.closeAll();
    expect(other.closed, isTrue);
  });

  test('a vault locked while the renderer starts is not opened', () async {
    final started = Completer<Process>();
    final pdf = DesktopPdf(locate: () => 'renderer', start: (_) => started.future);
    final source = _Source();
    final opening = expectLater(pdf.open(source.source, volId: 3), _fails(kDesktopPdfOpenFailed));
    await pdf.closeVolume(3);
    final renderer = _FakeRenderer(_wellBehaved);
    started.complete(renderer);

    await opening;
    expect(renderer.killed, isTrue);
    expect(source.closed, isTrue);
  });

  test('without the renderer the open fails and the source is closed', () async {
    final source = _Source();
    final pdf = DesktopPdf(locate: () => null);

    await expectLater(pdf.open(source.source), _fails(kDesktopPdfOpenFailed));
    expect(source.closed, isTrue);
  });

  test('an encrypted document asks for its password, which follows the size', () async {
    Uint8List? sent;
    DesktopPdf pdf() => _pdfWith(
      () => _FakeRenderer((r, type, payload) {
        sent = payload;
        if (payload.length == 8) {
          r.send(0x85, [2]);
        } else {
          _wellBehaved(r, type, payload);
        }
      }),
    );

    await expectLater(pdf().open(_Source().source), _fails(kDesktopPdfPasswordRequired));
    final withPassword = pdf();
    await withPassword.open(_Source().source, password: 'pw');

    expect(sent!.sublist(8), 'pw'.codeUnits);
    await withPassword.closeAll();
  });

  test('page text and links are read from the reply', () async {
    final pdf = _pdfWith(
      () => _FakeRenderer((r, type, payload) {
        if (type == 0x05) {
          r.send(0x86, [
            ..._u32s([2, 0x48, 0x69]),
            ..._f32s([0, 0, 0.5, 1, 0.5, 0, 1, 1]),
          ]);
        } else if (type == 0x06) {
          // One link to page 4, one to an address.
          r.send(0x87, [
            ..._u32s([2]),
            ..._f32s([0, 0, 1, 1]),
            ..._u32s([3, 0]),
            ..._f32s([0, 0, 1, 1]),
            ..._u32s([0xFFFFFFFF, 3]),
            ...'a:b'.codeUnits,
          ]);
        } else {
          _wellBehaved(r, type, payload);
        }
      }),
    );
    final handle = (await pdf.open(_Source().source))['handle']! as int;

    final text = await pdf.text(handle, 0, boxes: true);
    final links = await pdf.links(handle, 0);

    expect(text['chars'], [0x48, 0x69]);
    expect(text['boxes'], [0, 0, 0.5, 1, 0.5, 0, 1, 1]);
    expect(links.map((l) => l['page']), [3, null]);
    expect(links.map((l) => l['uri']), [null, 'a:b']);
    await pdf.closeAll();
  });

  test('a text reply shorter than it claims ends the renderer', () async {
    final pdf = _pdfWith(
      () => _FakeRenderer((r, type, payload) {
        if (type == 0x05) {
          r.send(0x86, _u32s([1000]));
        } else {
          _wellBehaved(r, type, payload);
        }
      }),
    );
    final handle = (await pdf.open(_Source().source))['handle']! as int;

    await expectLater(pdf.text(handle, 0, boxes: false), _fails(kDesktopPdfCrashed));
    await expectLater(pdf.pageSize(handle, 0), _fails(kDesktopPdfCrashed));
  });

  // Runs only where the engine has been built (scripts/build_desktop_engine.sh).
  final real = File('build/desktop-engine/ve_pdf_renderer').absolute.path;
  test('the built renderer opens, measures and draws a document', () async {
    final pdf = DesktopPdf(locate: () => real);
    final source = _Source(_twoPagePdf());

    final opened = await pdf.open(source.source);
    final handle = opened['handle']! as int;

    expect(opened['pageCount'], 2);
    expect(await pdf.pageSize(handle, 1), {'width': 300, 'height': 200});
    final png = await pdf.render(handle, 0, 200, 300);
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    expect((await pdf.text(handle, 0, boxes: true))['chars'], isEmpty);
    expect(await pdf.links(handle, 0), isEmpty);
    await expectLater(pdf.render(handle, 9, 10, 10), _fails(kDesktopPdfRenderFailed));
    await pdf.closeAll();
  }, skip: File(real).existsSync() ? false : 've_pdf_renderer is not built');
}

List<int> _f32s(List<double> values) {
  final out = ByteData(values.length * 4);
  for (var i = 0; i < values.length; i++) {
    out.setFloat32(i * 4, values[i], Endian.little);
  }
  return out.buffer.asUint8List();
}

/// Two empty pages, 200x300 and 300x200 points.
List<int> _twoPagePdf() {
  const objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] >>',
  ];
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final offset in offsets) {
    out.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return latin1.encode(out.toString());
}
