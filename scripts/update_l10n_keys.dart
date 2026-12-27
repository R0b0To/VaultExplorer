// Command-line tool: stdout is its output.
// ignore_for_file: avoid_print

// tool/update_l10n_keys.dart
import 'dart:convert';
import 'dart:io';

/// Add your English keys and ARB metadata here.
/// Keys starting with '@' are metadata descriptions and are only added to app_en.arb.
///
/// Example:
///   'myKey': 'My English Value',
///   '@myKey': {
///     'description': 'Description for translators',
///   },
const Map<String, dynamic> enMetadataAndValues = {
  'otpQrWarning': 'Anyone who scans it can generate your codes.',
  '@otpQrWarning': {
    'description': 'Confirmation before showing an OTP secret as a QR code',
  },
  'otpQrShow': 'Show',
  '@otpQrShow': {
    'description': 'Button confirming that the QR code should be shown',
  },
  'otpQrFailed': 'Couldn’t make a QR code',
  '@otpQrFailed': {
    'description': 'Message: the QR code could not be made',
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'otpQrWarning': 'أي شخص يمسحه يمكنه توليد رموزك.',
    'otpQrShow': 'إظهار',
    'otpQrFailed': 'تعذّر إنشاء رمز QR',
  },
  'de': {
    'otpQrWarning': 'Wer ihn scannt, kann deine Codes erzeugen.',
    'otpQrShow': 'Anzeigen',
    'otpQrFailed': 'QR-Code konnte nicht erstellt werden',
  },
  'es': {
    'otpQrWarning': 'Quien lo escanee podrá generar tus códigos.',
    'otpQrShow': 'Mostrar',
    'otpQrFailed': 'No se pudo crear el código QR',
  },
  'fr': {
    'otpQrWarning': 'Quiconque le scanne peut générer vos codes.',
    'otpQrShow': 'Afficher',
    'otpQrFailed': 'Impossible de créer le code QR',
  },
  'it': {
    'otpQrWarning': 'Chi lo scansiona può generare i tuoi codici.',
    'otpQrShow': 'Mostra',
    'otpQrFailed': 'Impossibile creare il codice QR',
  },
  'ja': {
    'otpQrWarning': 'スキャンした人はあなたのコードを生成できます。',
    'otpQrShow': '表示',
    'otpQrFailed': 'QR コードを作成できませんでした',
  },
  'ko': {
    'otpQrWarning': '스캔하는 사람은 누구나 코드를 생성할 수 있습니다.',
    'otpQrShow': '표시',
    'otpQrFailed': 'QR 코드를 만들 수 없습니다',
  },
  'pt': {
    'otpQrWarning': 'Quem o escanear poderá gerar seus códigos.',
    'otpQrShow': 'Mostrar',
    'otpQrFailed': 'Não foi possível criar o código QR',
  },
  'tr': {
    'otpQrWarning': 'Tarayan herkes kodlarınızı üretebilir.',
    'otpQrShow': 'Göster',
    'otpQrFailed': 'QR kodu oluşturulamadı',
  },
  'uk': {
    'otpQrWarning': 'Кожен, хто його відсканує, зможе генерувати ваші коди.',
    'otpQrShow': 'Показати',
    'otpQrFailed': 'Не вдалося створити QR-код',
  },
  'zh': {
    'otpQrWarning': '任何扫描它的人都能生成你的验证码。',
    'otpQrShow': '显示',
    'otpQrFailed': '无法生成二维码',
  },
};

void main() async {
  if (enMetadataAndValues.isEmpty) {
    print('No keys defined in "enMetadataAndValues". Nothing to update.');
    return;
  }

  final l10nDir = _findL10nDirectory();
  if (l10nDir == null) {
    stderr.writeln('Error: Could not find directory containing app_en.arb.');
    exit(1);
  }

  print('Targeting l10n directory: ${l10nDir.path}');

  // 1. Update primary language: app_en.arb
  final enFile = File('${l10nDir.path}/app_en.arb');
  if (enFile.existsSync()) {
    _updateArb(enFile, enMetadataAndValues);
    print('Updated: app_en.arb');
  } else {
    stderr.writeln('Error: Main language file app_en.arb not found in ${l10nDir.path}');
    exit(1);
  }

  // 2. Update secondary languages configured in localizedValues
  for (final lang in localizedValues.keys) {
    final file = File('${l10nDir.path}/app_$lang.arb');
    if (!file.existsSync()) {
      print('Notice: app_$lang.arb not found at ${file.path}, skipping.');
      continue;
    }

    final translations = localizedValues[lang] ?? {};
    final Map<String, dynamic> toInsert = {};

    for (final entry in enMetadataAndValues.entries) {
      if (entry.key.startsWith('@')) continue; // Metadata belongs only in app_en.arb
      toInsert[entry.key] = translations[entry.key] ?? entry.value;
    }
    for (final extra in translations.entries) {
      toInsert.putIfAbsent(extra.key, () => extra.value);
    }

    _updateArb(file, toInsert);
    print('Updated: app_$lang.arb');
  }

  print('\nARB files updated successfully.');
  print('Run "flutter gen-l10n" to regenerate localization Dart bindings.');
}

Directory? _findL10nDirectory() {
  final candidates = [
    Directory('lib/l10n'),
    Directory('l10n'),
    Directory('../lib/l10n'),
  ];
  for (final dir in candidates) {
    if (dir.existsSync() && File('${dir.path}/app_en.arb').existsSync()) {
      return dir;
    }
  }
  return null;
}

void _updateArb(File file, Map<String, dynamic> newEntries) {
  final content = file.readAsStringSync();
  final Map<String, dynamic> jsonMap = json.decode(content);

  bool modified = false;
  for (final entry in newEntries.entries) {
    if (jsonMap[entry.key] != entry.value) {
      jsonMap[entry.key] = entry.value;
      modified = true;
    }
  }

  if (modified) {
    const encoder = JsonEncoder.withIndent('  ');
    file.writeAsStringSync('${encoder.convert(jsonMap)}\n');
  }
}