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
  'sectionMessages': "Messages",
  '@sectionMessages': {
    'description': "Settings section header on the Appearance & Interface page for the pop-up messages (toasts) option",
  },
  'toastModeLabel': "Pop-up messages",
  '@toastModeLabel': {
    'description': "Setting title and dialog title: which short pop-up messages (toasts) the app shows",
  },
  'toastModeAll': "All",
  '@toastModeAll': {
    'description': "Pop-up messages option: show every message",
  },
  'toastModeAllDesc': "Confirmations, warnings and errors",
  '@toastModeAllDesc': {
    'description': "Description of the option that shows every pop-up message",
  },
  'toastModeProblems': "Problems only",
  '@toastModeProblems': {
    'description': "Pop-up messages option: show only warnings and errors",
  },
  'toastModeProblemsDesc': "Warnings and errors",
  '@toastModeProblemsDesc': {
    'description': "Description of the option that shows only warnings and errors as pop-up messages",
  },
  'toastModeOffDesc': "Nothing, not even errors",
  '@toastModeOffDesc': {
    'description': "Description of the option that hides every pop-up message, errors included",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'sectionMessages': "الرسائل",
    'toastModeLabel': "الرسائل المنبثقة",
    'toastModeAll': "الكل",
    'toastModeAllDesc': "التأكيدات والتحذيرات والأخطاء",
    'toastModeProblems': "المشكلات فقط",
    'toastModeProblemsDesc': "التحذيرات والأخطاء",
    'toastModeOffDesc': "لا شيء، حتى الأخطاء",
  },
  'de': {
    'sectionMessages': "Meldungen",
    'toastModeLabel': "Pop-up-Meldungen",
    'toastModeAll': "Alle",
    'toastModeAllDesc': "Bestätigungen, Warnungen und Fehler",
    'toastModeProblems': "Nur Probleme",
    'toastModeProblemsDesc': "Warnungen und Fehler",
    'toastModeOffDesc': "Nichts, auch keine Fehler",
  },
  'es': {
    'sectionMessages': "Mensajes",
    'toastModeLabel': "Mensajes emergentes",
    'toastModeAll': "Todos",
    'toastModeAllDesc': "Confirmaciones, avisos y errores",
    'toastModeProblems': "Solo problemas",
    'toastModeProblemsDesc': "Avisos y errores",
    'toastModeOffDesc': "Nada, ni siquiera errores",
  },
  'fr': {
    'sectionMessages': "Messages",
    'toastModeLabel': "Messages contextuels",
    'toastModeAll': "Tous",
    'toastModeAllDesc': "Confirmations, avertissements et erreurs",
    'toastModeProblems': "Problèmes uniquement",
    'toastModeProblemsDesc': "Avertissements et erreurs",
    'toastModeOffDesc': "Rien, même pas les erreurs",
  },
  'it': {
    'sectionMessages': "Messaggi",
    'toastModeLabel': "Messaggi a comparsa",
    'toastModeAll': "Tutti",
    'toastModeAllDesc': "Conferme, avvisi ed errori",
    'toastModeProblems': "Solo problemi",
    'toastModeProblemsDesc': "Avvisi ed errori",
    'toastModeOffDesc': "Nessuno, nemmeno gli errori",
  },
  'ja': {
    'sectionMessages': "メッセージ",
    'toastModeLabel': "ポップアップメッセージ",
    'toastModeAll': "すべて",
    'toastModeAllDesc': "確認、警告、エラー",
    'toastModeProblems': "問題のみ",
    'toastModeProblemsDesc': "警告とエラー",
    'toastModeOffDesc': "何も表示しない(エラーも含む)",
  },
  'ko': {
    'sectionMessages': "메시지",
    'toastModeLabel': "팝업 메시지",
    'toastModeAll': "모두",
    'toastModeAllDesc': "확인, 경고, 오류",
    'toastModeProblems': "문제만",
    'toastModeProblemsDesc': "경고와 오류",
    'toastModeOffDesc': "표시 안 함(오류 포함)",
  },
  'pt': {
    'sectionMessages': "Mensagens",
    'toastModeLabel': "Mensagens pop-up",
    'toastModeAll': "Todas",
    'toastModeAllDesc': "Confirmações, avisos e erros",
    'toastModeProblems': "Só problemas",
    'toastModeProblemsDesc': "Avisos e erros",
    'toastModeOffDesc': "Nenhuma, nem erros",
  },
  'tr': {
    'sectionMessages': "Mesajlar",
    'toastModeLabel': "Açılır mesajlar",
    'toastModeAll': "Tümü",
    'toastModeAllDesc': "Onaylar, uyarılar ve hatalar",
    'toastModeProblems': "Yalnızca sorunlar",
    'toastModeProblemsDesc': "Uyarılar ve hatalar",
    'toastModeOffDesc': "Hiçbiri, hatalar bile",
  },
  'uk': {
    'sectionMessages': "Повідомлення",
    'toastModeLabel': "Спливні повідомлення",
    'toastModeAll': "Усі",
    'toastModeAllDesc': "Підтвердження, попередження й помилки",
    'toastModeProblems': "Лише проблеми",
    'toastModeProblemsDesc': "Попередження й помилки",
    'toastModeOffDesc': "Жодних, навіть помилок",
  },
  'zh': {
    'sectionMessages': "消息",
    'toastModeLabel': "弹出消息",
    'toastModeAll': "全部",
    'toastModeAllDesc': "确认、警告和错误",
    'toastModeProblems': "仅问题",
    'toastModeProblemsDesc': "警告和错误",
    'toastModeOffDesc': "全部不显示(包括错误)",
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