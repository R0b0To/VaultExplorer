import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kpasslib/kpasslib.dart';
import 'package:vaultexplorer/data/models/password_exchange/exchange_record.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/password_interchange/kdbx_codec.dart';

KdbxCredentials _credentials() =>
    KdbxCredentials(password: ProtectedData.fromString('pw'));

void _entry(
  KdbxDatabase db,
  KdbxGroup group,
  String title,
  Map<String, String> fields,
) {
  final entry = db.createEntry(parent: group);
  entry.fields['Title'] = KdbxTextField.fromText(text: title);
  for (final f in fields.entries) {
    entry.fields[f.key] = KdbxTextField.fromText(text: f.value);
  }
}

Future<List<ExchangeRecord>> _decode(KdbxDatabase db) async {
  final bytes = Uint8List.fromList(await db.save());
  return (await const KdbxCodec().decode(bytes, password: 'pw')).records;
}

void main() {
  test("another app's group names are folders, not item types", () async {
    final db = KdbxDatabase.create(credentials: _credentials(), name: 'Mine');
    for (final name in ['2FA', 'Cards', 'Notes']) {
      final group = db.createGroup(parent: db.root, name: name);
      _entry(db, db.createGroup(parent: group, name: 'Sub'), name, {
        'UserName': 'u',
        'Password': 'secret',
      });
    }
    final records = await _decode(db);
    expect(records.length, 3);
    for (final record in records) {
      expect(record.type, VaultItemType.password);
      expect(record.fields['password'], 'secret');
      expect(record.folderPath, [record.title, 'Sub']);
    }
  });

  test(
    'a code with no password or website is an authenticator entry',
    () async {
      final db = KdbxDatabase.create(credentials: _credentials(), name: 'Mine');
      _entry(db, db.root, 'code', {'UserName': 'me', 'otp': 'ABC'});
      final record = (await _decode(db)).single;
      expect(record.type, VaultItemType.authenticator);
      expect(record.fields['account'], 'me');
      expect(record.fields['totp_secret'], 'ABC');
    },
  );

  test('a password the item type has no field for is kept, hidden', () async {
    final bytes = await const KdbxCodec().encode([
      ExchangeRecord(
        type: VaultItemType.secureNote,
        title: 'n',
        fields: {'content': 'c'},
      ),
    ], password: 'pw');
    final db = await KdbxDatabase.fromBytes(
      data: bytes,
      credentials: _credentials(),
    );
    db.root.groups
        .firstWhere((g) => g.name == 'Secure Notes')
        .entries
        .single
        .fields['Password'] = KdbxTextField.fromText(
      text: 'secret',
      protected: true,
    );
    final record = (await _decode(db)).single;
    expect(record.type, VaultItemType.secureNote);
    expect(record.fields['content'], 'c');
    expect(record.fields['password'], 'secret');
    expect(record.hiddenFields, {'password'});
  });
}
