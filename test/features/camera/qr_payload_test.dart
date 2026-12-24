import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/features/camera/qr/qr_payload.dart';

void main() {
  group('authenticator and age', () {
    test('an OTP code previews its label, never its secret', () {
      final p = parseQrPayload('otpauth://totp/ACME:bob%40x.io?secret=JBSWY3DPEHPK3PXP&issuer=ACME');
      expect(p.kind, QrKind.otp);
      expect(p.preview, 'ACME:bob@x.io');
      expect(p.isSecret, isTrue);
    });

    test('a Google Authenticator export', () {
      final p = parseQrPayload('otpauth-migration://offline?data=CjEK');
      expect(p.kind, QrKind.otpExport);
      expect(p.preview, isEmpty);
    });

    test('an armored age file', () {
      expect(parseQrPayload('-----BEGIN AGE ENCRYPTED FILE-----\nYWdl\n').kind, QrKind.ageFile);
    });
  });

  group('links', () {
    test('https, upper-case scheme and bare www', () {
      expect(parseQrPayload('https://example.com/a').preview, 'example.com/a');
      expect(parseQrPayload('HTTPS://EXAMPLE.COM').uri.toString(), 'https://example.com');
      expect(parseQrPayload('www.example.com').uri.toString(), 'https://www.example.com');
    });

    test('the host shown is the host opened', () {
      final p = parseQrPayload('https://bank.com@evil.example/login');
      expect(p.preview, 'evil.example/login');
      expect(p.uri!.host, 'evil.example');
    });

    test('a backslash cannot move the host after parsing', () {
      final p = parseQrPayload(r'https://evil.example\@bank.com/');
      if (p.uri != null) {
        final opened = Uri.parse(p.uri.toString());
        expect(p.preview, startsWith(opened.host));
        expect(p.uri.toString(), isNot(contains(r'\')));
      }
    });

    test('schemes off the allow list stay text', () {
      for (final raw in [
        'javascript:alert(1)',
        'file:///sdcard/x',
        'content://a/b',
        'intent://scan/#Intent;end',
        'market://details?id=x',
        'https://',
        'https://a.com and more',
        'https://a.com/\u202Egpj.exe',
      ]) {
        final p = parseQrPayload(raw);
        expect(p.kind, QrKind.text, reason: raw);
        expect(p.uri, isNull, reason: raw);
      }
    });

    test('mail, phone, SMS and location', () {
      expect(parseQrPayload('mailto:a@b.co').preview, 'a@b.co');
      expect(parseQrPayload('tel:+39021234').kind, QrKind.phone);
      expect(parseQrPayload('SMSTO:+39333:hi there').uri.toString(), 'sms:+39333?body=hi%20there');
      expect(parseQrPayload('geo:45.46,9.19').kind, QrKind.location);
    });
  });

  group('Wi-Fi', () {
    test('escaped characters in name and password', () {
      final p = parseQrPayload(r'WIFI:T:WPA;S:my\;net;P:pa\:ss\\;;');
      expect(p.kind, QrKind.wifi);
      expect(p.preview, 'my;net');
      expect(p.password, r'pa:ss\');
    });

    test('open network', () {
      expect(parseQrPayload('WIFI:T:nopass;S:cafe;;').password, isNull);
    });
  });

  test('contact card name', () {
    final p = parseQrPayload('BEGIN:VCARD\nVERSION:3.0\nFN:Ada Lovelace\nEND:VCARD');
    expect(p.kind, QrKind.contact);
    expect(p.preview, 'Ada Lovelace');
  });

  test('anything else is text, shown without disguising characters', () {
    final p = parseQrPayload('hello\nworld');
    expect(p.kind, QrKind.text);
    expect(p.preview, 'hello world');
    expect(displayableQrText('a\u202Eb\nc'), 'a\uFFFDb\nc');
  });
}
