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
  'qrResultAuthenticatorCode': 'Authenticator code',
  '@qrResultAuthenticatorCode': {
    'description': 'QR banner title: a single authenticator (OTP) code',
  },
  'qrResultAuthenticatorExport': 'Authenticator export',
  '@qrResultAuthenticatorExport': {
    'description': 'QR banner title: a Google Authenticator export',
  },
  'qrResultAgeFile': 'Age file',
  '@qrResultAgeFile': {
    'description': 'QR banner title: an age-encrypted file',
  },
  'qrResultLink': 'Link',
  '@qrResultLink': {
    'description': 'QR banner title: a web link',
  },
  'qrResultSms': 'Text message',
  '@qrResultSms': {
    'description': 'QR banner title: an SMS',
  },
  'qrResultWifi': 'Wi-Fi network',
  '@qrResultWifi': {
    'description': 'QR banner title: Wi-Fi details',
  },
  'qrResultContact': 'Contact card',
  '@qrResultContact': {
    'description': 'QR banner title: a contact card',
  },
  'qrResultText': 'Text',
  '@qrResultText': {
    'description': 'QR banner title: plain text',
  },
  'qrActionCopyPassword': 'Copy password',
  '@qrActionCopyPassword': {
    'description': 'QR button: copy the Wi-Fi password',
  },
  'qrActionSaveFile': 'Save file',
  '@qrActionSaveFile': {
    'description': 'QR button: save the contents as a file in the current folder',
  },
  'qrNeedsVault': 'Unlock a vault first',
  '@qrNeedsVault': {
    'description': 'QR message: no unlocked vault to put a secret in',
  },
  'qrOpenFailed': 'Nothing can open this',
  '@qrOpenFailed': {
    'description': 'QR message: no app can open the link',
  },
  'qrSaveFailed': 'Couldn’t save',
  '@qrSaveFailed': {
    'description': 'QR message: writing the file failed',
  },
  'qrImportAccountsTitle': 'Accounts found: {count}',
  '@qrImportAccountsTitle': {
    'description': 'QR dialog title before importing authenticator accounts',
    'placeholders': {
      'count': {'type': 'int'},
    },
  },
  'qrImportAccountsMessage': 'Import into “{vault}”?',
  '@qrImportAccountsMessage': {
    'description': 'QR dialog body naming the destination vault',
    'placeholders': {
      'vault': {'type': 'String'},
    },
  },
  'qrFileSaved': 'Saved {name}',
  '@qrFileSaved': {
    'description': 'QR message: file written',
    'placeholders': {
      'name': {'type': 'String'},
    },
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'qrResultAuthenticatorCode': 'رمز المصادقة',
    'qrResultAuthenticatorExport': 'تصدير المصادقة',
    'qrResultAgeFile': 'ملف age',
    'qrResultLink': 'رابط',
    'qrResultSms': 'رسالة نصية',
    'qrResultWifi': 'شبكة Wi-Fi',
    'qrResultContact': 'بطاقة جهة اتصال',
    'qrResultText': 'نص',
    'qrActionCopyPassword': 'نسخ كلمة المرور',
    'qrActionSaveFile': 'حفظ كملف',
    'qrNeedsVault': 'افتح قفل خزنة أولًا',
    'qrOpenFailed': 'لا يمكن لأي تطبيق فتحه',
    'qrSaveFailed': 'تعذّر الحفظ',
    'qrImportAccountsTitle': 'الحسابات: {count}',
    'qrImportAccountsMessage': 'الاستيراد إلى «{vault}»؟',
    'qrFileSaved': 'تم حفظ {name}',
  },
  'de': {
    'qrResultAuthenticatorCode': 'Authenticator-Code',
    'qrResultAuthenticatorExport': 'Authenticator-Export',
    'qrResultAgeFile': 'Age-Datei',
    'qrResultLink': 'Link',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'WLAN',
    'qrResultContact': 'Kontaktkarte',
    'qrResultText': 'Text',
    'qrActionCopyPassword': 'Passwort kopieren',
    'qrActionSaveFile': 'Als Datei speichern',
    'qrNeedsVault': 'Zuerst einen Tresor entsperren',
    'qrOpenFailed': 'Keine App kann das öffnen',
    'qrSaveFailed': 'Speichern fehlgeschlagen',
    'qrImportAccountsTitle': 'Gefundene Konten: {count}',
    'qrImportAccountsMessage': 'In „{vault}“ importieren?',
    'qrFileSaved': '{name} gespeichert',
  },
  'es': {
    'qrResultAuthenticatorCode': 'Código de autenticador',
    'qrResultAuthenticatorExport': 'Exportación de autenticador',
    'qrResultAgeFile': 'Archivo age',
    'qrResultLink': 'Enlace',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Red Wi-Fi',
    'qrResultContact': 'Contacto',
    'qrResultText': 'Texto',
    'qrActionCopyPassword': 'Copiar contraseña',
    'qrActionSaveFile': 'Guardar archivo',
    'qrNeedsVault': 'Desbloquea primero una bóveda',
    'qrOpenFailed': 'Ninguna app puede abrirlo',
    'qrSaveFailed': 'No se pudo guardar',
    'qrImportAccountsTitle': 'Cuentas encontradas: {count}',
    'qrImportAccountsMessage': '¿Importar en «{vault}»?',
    'qrFileSaved': '{name} guardado',
  },
  'fr': {
    'qrResultAuthenticatorCode': 'Code d’authentification',
    'qrResultAuthenticatorExport': 'Export d’authentificateur',
    'qrResultAgeFile': 'Fichier age',
    'qrResultLink': 'Lien',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Réseau Wi-Fi',
    'qrResultContact': 'Fiche contact',
    'qrResultText': 'Texte',
    'qrActionCopyPassword': 'Copier le mot de passe',
    'qrActionSaveFile': 'Enregistrer le fichier',
    'qrNeedsVault': 'Déverrouillez d’abord un coffre',
    'qrOpenFailed': 'Aucune appli ne peut l’ouvrir',
    'qrSaveFailed': 'Échec de l’enregistrement',
    'qrImportAccountsTitle': 'Comptes trouvés : {count}',
    'qrImportAccountsMessage': 'Importer dans « {vault} » ?',
    'qrFileSaved': '{name} enregistré',
  },
  'it': {
    'qrResultAuthenticatorCode': 'Codice authenticator',
    'qrResultAuthenticatorExport': 'Esportazione authenticator',
    'qrResultAgeFile': 'File age',
    'qrResultLink': 'Link',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Rete Wi-Fi',
    'qrResultContact': 'Contatto',
    'qrResultText': 'Testo',
    'qrActionCopyPassword': 'Copia password',
    'qrActionSaveFile': 'Salva file',
    'qrNeedsVault': 'Sblocca prima un vault',
    'qrOpenFailed': 'Nessuna app può aprirlo',
    'qrSaveFailed': 'Impossibile salvare',
    'qrImportAccountsTitle': 'Account trovati: {count}',
    'qrImportAccountsMessage': 'Importare in «{vault}»?',
    'qrFileSaved': '{name} salvato',
  },
  'ja': {
    'qrResultAuthenticatorCode': '認証コード',
    'qrResultAuthenticatorExport': '認証アプリのエクスポート',
    'qrResultAgeFile': 'age ファイル',
    'qrResultLink': 'リンク',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Wi-Fi ネットワーク',
    'qrResultContact': '連絡先',
    'qrResultText': 'テキスト',
    'qrActionCopyPassword': 'パスワードをコピー',
    'qrActionSaveFile': 'ファイルに保存',
    'qrNeedsVault': '先にボルトのロックを解除してください',
    'qrOpenFailed': '開けるアプリがありません',
    'qrSaveFailed': '保存できませんでした',
    'qrImportAccountsTitle': 'アカウント数：{count}',
    'qrImportAccountsMessage': '「{vault}」にインポートしますか？',
    'qrFileSaved': '{name} を保存しました',
  },
  'ko': {
    'qrResultAuthenticatorCode': '인증 코드',
    'qrResultAuthenticatorExport': '인증 앱 내보내기',
    'qrResultAgeFile': 'age 파일',
    'qrResultLink': '링크',
    'qrResultSms': '문자 메시지',
    'qrResultWifi': 'Wi-Fi 네트워크',
    'qrResultContact': '연락처',
    'qrResultText': '텍스트',
    'qrActionCopyPassword': '비밀번호 복사',
    'qrActionSaveFile': '파일로 저장',
    'qrNeedsVault': '먼저 볼트를 잠금 해제하세요',
    'qrOpenFailed': '열 수 있는 앱이 없습니다',
    'qrSaveFailed': '저장할 수 없습니다',
    'qrImportAccountsTitle': '찾은 계정: {count}',
    'qrImportAccountsMessage': '“{vault}”(으)로 가져올까요?',
    'qrFileSaved': '{name} 저장됨',
  },
  'pt': {
    'qrResultAuthenticatorCode': 'Código de autenticação',
    'qrResultAuthenticatorExport': 'Exportação do autenticador',
    'qrResultAgeFile': 'Arquivo age',
    'qrResultLink': 'Link',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Rede Wi-Fi',
    'qrResultContact': 'Contato',
    'qrResultText': 'Texto',
    'qrActionCopyPassword': 'Copiar senha',
    'qrActionSaveFile': 'Salvar arquivo',
    'qrNeedsVault': 'Desbloqueie um cofre primeiro',
    'qrOpenFailed': 'Nenhum app consegue abrir',
    'qrSaveFailed': 'Não foi possível salvar',
    'qrImportAccountsTitle': 'Contas encontradas: {count}',
    'qrImportAccountsMessage': 'Importar para «{vault}»?',
    'qrFileSaved': '{name} salvo',
  },
  'tr': {
    'qrResultAuthenticatorCode': 'Doğrulama kodu',
    'qrResultAuthenticatorExport': 'Doğrulayıcı dışa aktarımı',
    'qrResultAgeFile': 'Age dosyası',
    'qrResultLink': 'Bağlantı',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Wi-Fi ağı',
    'qrResultContact': 'Kişi kartı',
    'qrResultText': 'Metin',
    'qrActionCopyPassword': 'Parolayı kopyala',
    'qrActionSaveFile': 'Dosyayı kaydet',
    'qrNeedsVault': 'Önce bir kasanın kilidini açın',
    'qrOpenFailed': 'Bunu açabilecek uygulama yok',
    'qrSaveFailed': 'Kaydedilemedi',
    'qrImportAccountsTitle': 'Bulunan hesap: {count}',
    'qrImportAccountsMessage': '“{vault}” içine aktarılsın mı?',
    'qrFileSaved': '{name} kaydedildi',
  },
  'uk': {
    'qrResultAuthenticatorCode': 'Код автентифікації',
    'qrResultAuthenticatorExport': 'Експорт автентифікатора',
    'qrResultAgeFile': 'Файл age',
    'qrResultLink': 'Посилання',
    'qrResultSms': 'SMS',
    'qrResultWifi': 'Мережа Wi-Fi',
    'qrResultContact': 'Картка контакту',
    'qrResultText': 'Текст',
    'qrActionCopyPassword': 'Копіювати пароль',
    'qrActionSaveFile': 'Зберегти файл',
    'qrNeedsVault': 'Спочатку розблокуйте сховище',
    'qrOpenFailed': 'Жоден застосунок не може це відкрити',
    'qrSaveFailed': 'Не вдалося зберегти',
    'qrImportAccountsTitle': 'Знайдено облікових записів: {count}',
    'qrImportAccountsMessage': 'Імпортувати в «{vault}»?',
    'qrFileSaved': '{name} збережено',
  },
  'zh': {
    'qrResultAuthenticatorCode': '验证码',
    'qrResultAuthenticatorExport': '身份验证器导出',
    'qrResultAgeFile': 'age 文件',
    'qrResultLink': '链接',
    'qrResultSms': '短信',
    'qrResultWifi': 'Wi-Fi 网络',
    'qrResultContact': '联系人名片',
    'qrResultText': '文本',
    'qrActionCopyPassword': '复制密码',
    'qrActionSaveFile': '保存为文件',
    'qrNeedsVault': '请先解锁保险库',
    'qrOpenFailed': '没有应用可以打开',
    'qrSaveFailed': '无法保存',
    'qrImportAccountsTitle': '找到 {count} 个账户',
    'qrImportAccountsMessage': '导入到“{vault}”？',
    'qrFileSaved': '已保存 {name}',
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