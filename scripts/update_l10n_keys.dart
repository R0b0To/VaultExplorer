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
  'pdfViewerSecureSandboxFailed': 'Failed to load PDF in secure sandbox. Document cannot be displayed.',
  '@pdfViewerSecureSandboxFailed': {
    'description': 'Error shown in the PDF viewer when the sandboxed PDF viewer fails on a document (the app never retries with a weaker renderer)',
  },
  'pdfViewerRendererCrashed': 'The PDF renderer stopped unexpectedly while processing this document. The document was closed to protect your vault.',
  '@pdfViewerRendererCrashed': {
    'description': 'Error shown in the legacy PDF viewer when its isolated renderer process crashes or hangs while processing a document',
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'pdfViewerSecureSandboxFailed': 'تعذّر تحميل ملف PDF في بيئة العزل الآمنة. لا يمكن عرض المستند.',
    'pdfViewerRendererCrashed': 'توقّف عارض PDF بشكل غير متوقع أثناء معالجة هذا المستند. تم إغلاق المستند لحماية خزنتك.',
  },
  'de': {
    'pdfViewerSecureSandboxFailed': 'Das PDF konnte in der sicheren Sandbox nicht geladen werden. Das Dokument kann nicht angezeigt werden.',
    'pdfViewerRendererCrashed': 'Der PDF-Renderer wurde beim Verarbeiten dieses Dokuments unerwartet beendet. Das Dokument wurde geschlossen, um Ihren Tresor zu schützen.',
  },
  'es': {
    'pdfViewerSecureSandboxFailed': 'No se pudo cargar el PDF en el entorno aislado seguro. No se puede mostrar el documento.',
    'pdfViewerRendererCrashed': 'El renderizador de PDF se detuvo inesperadamente al procesar este documento. Se cerró el documento para proteger su bóveda.',
  },
  'fr': {
    'pdfViewerSecureSandboxFailed': 'Échec du chargement du PDF dans le bac à sable sécurisé. Le document ne peut pas être affiché.',
    'pdfViewerRendererCrashed': 'Le moteur de rendu PDF s\'est arrêté de façon inattendue pendant le traitement de ce document. Le document a été fermé pour protéger votre coffre.',
  },
  'it': {
    'pdfViewerSecureSandboxFailed': 'Impossibile caricare il PDF nella sandbox sicura. Il documento non può essere visualizzato.',
    'pdfViewerRendererCrashed': 'Il renderer PDF si è arrestato in modo imprevisto durante l\'elaborazione di questo documento. Il documento è stato chiuso per proteggere il tuo vault.',
  },
  'ja': {
    'pdfViewerSecureSandboxFailed': 'セキュアなサンドボックスでPDFを読み込めませんでした。ドキュメントを表示できません。',
    'pdfViewerRendererCrashed': 'このドキュメントの処理中にPDFレンダラーが予期せず停止しました。ボールトを保護するため、ドキュメントを閉じました。',
  },
  'ko': {
    'pdfViewerSecureSandboxFailed': '보안 샌드박스에서 PDF를 불러오지 못했습니다. 문서를 표시할 수 없습니다.',
    'pdfViewerRendererCrashed': '이 문서를 처리하는 중 PDF 렌더러가 예기치 않게 중지되었습니다. 볼트를 보호하기 위해 문서를 닫았습니다.',
  },
  'pt': {
    'pdfViewerSecureSandboxFailed': 'Falha ao carregar o PDF na sandbox segura. Não é possível exibir o documento.',
    'pdfViewerRendererCrashed': 'O renderizador de PDF parou inesperadamente ao processar este documento. O documento foi fechado para proteger o seu cofre.',
  },
  'tr': {
    'pdfViewerSecureSandboxFailed': 'PDF güvenli korumalı alanda yüklenemedi. Belge görüntülenemiyor.',
    'pdfViewerRendererCrashed': 'PDF oluşturucu bu belgeyi işlerken beklenmedik şekilde durdu. Kasanızı korumak için belge kapatıldı.',
  },
  'uk': {
    'pdfViewerSecureSandboxFailed': 'Не вдалося завантажити PDF у безпечному пісочному середовищі. Документ неможливо відобразити.',
    'pdfViewerRendererCrashed': 'Засіб відображення PDF несподівано зупинився під час обробки цього документа. Документ закрито, щоб захистити ваше сховище.',
  },
  'zh': {
    'pdfViewerSecureSandboxFailed': '无法在安全沙盒中加载 PDF。无法显示该文档。',
    'pdfViewerRendererCrashed': '处理此文档时 PDF 渲染器意外停止。为保护您的保险库，已关闭该文档。',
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