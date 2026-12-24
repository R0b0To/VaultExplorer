import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';

void main() {
  const secret = 'JBSWY3DPEHPK3PXP';

  TotpConfig stored(String raw) =>
      TotpConfig.fromFields({'totp_secret': loginTotpValue(raw)});

  test('a bare secret is kept', () {
    expect(loginTotpValue('  $secret '), secret);
  });

  test('a URI with default settings is reduced to the secret', () {
    expect(loginTotpValue('otpauth://totp/A:b?secret=$secret&issuer=A'), secret);
    expect(
      loginTotpValue(
        'otpauth://totp/A?secret=$secret&algorithm=sha1&digits=6&period=30',
      ),
      secret,
    );
  });

  test('non-default settings survive', () {
    final config = stored(
      'otpauth://totp/A?secret=$secret&algorithm=SHA256&digits=8&period=60',
    );
    expect(config.secret, secret);
    expect(config.algorithm, TotpAlgorithm.sha256);
    expect(config.digits, 8);
    expect(config.period, 60);
  });

  test('HOTP keeps its type and counter', () {
    final config = stored('otpauth://hotp/A?secret=$secret&counter=7');
    expect(config.kind, OtpKind.hotp);
    expect(config.counter, 7);
  });

  test("Bitwarden's steam:// form becomes a Steam entry", () {
    final config = stored('steam://$secret');
    expect(config.kind, OtpKind.steam);
    expect(config.secret, secret);
  });

  test("an un-escaped '#' in the label does not lose the secret", () {
    final config = stored('otpauth://totp/Co #1?secret=$secret&digits=8');
    expect(config.secret, secret);
    expect(config.digits, 8);
  });
}
