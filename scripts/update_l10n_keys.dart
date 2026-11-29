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
  'homeArrangeTitle': 'Customize Home',
  '@homeArrangeTitle': {
    'description': 'Title for the sheet and setting that controls which sections appear on the Home page and their order',
  },
  'homeArrangeHint': 'Choose which sections to show on the Home page and drag to reorder them.',
  '@homeArrangeHint': {
    'description': 'Helper text in the Home customization sheet',
  },
  'homeArrangeSettingsSubtitle': 'Show, hide, and reorder Home page sections',
  '@homeArrangeSettingsSubtitle': {
    'description': 'Subtitle for the Customize Home entry in Appearance settings',
  },
  'homeArrangeRestore': 'Restore defaults',
  '@homeArrangeRestore': {
    'description': 'Action in the Home customization sheet to restore default section visibility and order',
  },
  'homeAllSectionsHiddenTitle': 'Nothing shown on Home',
  '@homeAllSectionsHiddenTitle': {
    'description': 'Title shown on the Home page when all sections are hidden',
  },
  'homeAllSectionsHiddenMessage': 'All Home sections are hidden. Customize Home from here or by long-pressing Home in the side menu.',
  '@homeAllSectionsHiddenMessage': {
    'description': 'Message shown on the Home page when all sections are hidden',
  },
  'homeBookmarksEmptyMessage': 'No bookmarks yet',
  '@homeBookmarksEmptyMessage': {
    'description': 'Message shown when only the Bookmarks section is enabled on Home and there are no bookmarks',
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'homeArrangeTitle': 'تخصيص الصفحة الرئيسية',
    'homeArrangeHint': 'اختر الأقسام التي تظهر في الصفحة الرئيسية واسحبها لإعادة ترتيبها.',
    'homeArrangeSettingsSubtitle': 'إظهار وإخفاء وإعادة ترتيب أقسام الصفحة الرئيسية',
    'homeArrangeRestore': 'استعادة الإعدادات الافتراضية',
    'homeAllSectionsHiddenTitle': 'لا يوجد شيء معروض في الصفحة الرئيسية',
    'homeAllSectionsHiddenMessage': 'جميع أقسام الصفحة الرئيسية مخفية. يمكنك تخصيص الصفحة الرئيسية من هنا أو بالضغط مطولاً على الرئيسية في القائمة الجانبية.',
    'homeBookmarksEmptyMessage': 'لا توجد إشارات مرجعية بعد',
  },
  'de': {
    'homeArrangeTitle': 'Startseite anpassen',
    'homeArrangeHint': 'Wählen Sie, welche Bereiche auf der Startseite angezeigt werden, und ziehen Sie sie zum Neuanordnen.',
    'homeArrangeSettingsSubtitle': 'Bereiche der Startseite ein-, ausblenden und neu anordnen',
    'homeArrangeRestore': 'Standard wiederherstellen',
    'homeAllSectionsHiddenTitle': 'Auf der Startseite wird nichts angezeigt',
    'homeAllSectionsHiddenMessage': 'Alle Startseitenbereiche sind ausgeblendet. Passen Sie die Startseite hier an oder indem Sie im Seitenmenü lange auf Startseite drücken.',
    'homeBookmarksEmptyMessage': 'Noch keine Lesezeichen',
  },
  'es': {
    'homeArrangeTitle': 'Personalizar inicio',
    'homeArrangeHint': 'Elige qué secciones mostrar en la página de inicio y arrastra para reordenarlas.',
    'homeArrangeSettingsSubtitle': 'Mostrar, ocultar y reordenar las secciones de la página de inicio',
    'homeArrangeRestore': 'Restaurar valores predeterminados',
    'homeAllSectionsHiddenTitle': 'No hay nada que mostrar en inicio',
    'homeAllSectionsHiddenMessage': 'Todas las secciones de inicio están ocultas. Personaliza inicio desde aquí o manteniendo pulsado Inicio en el menú lateral.',
    'homeBookmarksEmptyMessage': 'Aún no hay marcadores',
  },
  'fr': {
    'homeArrangeTitle': 'Personnaliser l’accueil',
    'homeArrangeHint': 'Choisissez les sections à afficher sur la page d’accueil et faites-les glisser pour les réorganiser.',
    'homeArrangeSettingsSubtitle': 'Afficher, masquer et réorganiser les sections de la page d’accueil',
    'homeArrangeRestore': 'Rétablir les valeurs par défaut',
    'homeAllSectionsHiddenTitle': 'Rien n’est affiché sur l’accueil',
    'homeAllSectionsHiddenMessage': 'Toutes les sections de l’accueil sont masquées. Personnalisez l’accueil ici ou par un appui long sur Accueil dans le menu latéral.',
    'homeBookmarksEmptyMessage': 'Aucun signet pour l’instant',
  },
  'it': {
    'homeArrangeTitle': 'Personalizza Home',
    'homeArrangeHint': 'Scegli quali sezioni mostrare nella pagina Home e trascinale per riordinarle.',
    'homeArrangeSettingsSubtitle': 'Mostra, nascondi e riordina le sezioni della pagina Home',
    'homeArrangeRestore': 'Ripristina predefiniti',
    'homeAllSectionsHiddenTitle': 'Nulla da mostrare nella Home',
    'homeAllSectionsHiddenMessage': 'Tutte le sezioni della Home sono nascoste. Personalizza la Home da qui oppure tenendo premuto Home nel menu laterale.',
    'homeBookmarksEmptyMessage': 'Nessun segnalibro ancora',
  },
  'ja': {
    'homeArrangeTitle': 'ホームをカスタマイズ',
    'homeArrangeHint': 'ホーム画面に表示するセクションを選択し、ドラッグして並べ替えます。',
    'homeArrangeSettingsSubtitle': 'ホーム画面のセクションの表示・非表示と並べ替え',
    'homeArrangeRestore': 'デフォルトに戻す',
    'homeAllSectionsHiddenTitle': 'ホームに表示する項目がありません',
    'homeAllSectionsHiddenMessage': 'ホームのすべてのセクションが非表示です。ここから、またはサイドメニューのホームを長押ししてカスタマイズできます。',
    'homeBookmarksEmptyMessage': 'ブックマークはまだありません',
  },
  'ko': {
    'homeArrangeTitle': '홈 맞춤설정',
    'homeArrangeHint': '홈 화면에 표시할 섹션을 선택하고 드래그하여 순서를 변경하세요.',
    'homeArrangeSettingsSubtitle': '홈 화면 섹션 표시, 숨기기 및 순서 변경',
    'homeArrangeRestore': '기본값 복원',
    'homeAllSectionsHiddenTitle': '홈에 표시할 항목이 없습니다',
    'homeAllSectionsHiddenMessage': '모든 홈 섹션이 숨겨져 있습니다. 여기에서 또는 사이드 메뉴의 홈을 길게 눌러 홈을 맞춤설정할 수 있습니다.',
    'homeBookmarksEmptyMessage': '아직 북마크가 없습니다',
  },
  'pt': {
    'homeArrangeTitle': 'Personalizar início',
    'homeArrangeHint': 'Escolha quais seções mostrar na página inicial e arraste para reordenar.',
    'homeArrangeSettingsSubtitle': 'Mostrar, ocultar e reordenar as seções da página inicial',
    'homeArrangeRestore': 'Restaurar padrões',
    'homeAllSectionsHiddenTitle': 'Nada exibido no início',
    'homeAllSectionsHiddenMessage': 'Todas as seções da página inicial estão ocultas. Personalize o início aqui ou pressionando e segurando Início no menu lateral.',
    'homeBookmarksEmptyMessage': 'Nenhum favorito ainda',
  },
  'uk': {
    'homeArrangeTitle': 'Налаштувати головну',
    'homeArrangeHint': 'Виберіть розділи для показу на головній сторінці та перетягуйте їх для зміни порядку.',
    'homeArrangeSettingsSubtitle': 'Показувати, приховувати та змінювати порядок розділів головної сторінки',
    'homeArrangeRestore': 'Відновити типові налаштування',
    'homeAllSectionsHiddenTitle': 'На головній сторінці нічого не відображається',
    'homeAllSectionsHiddenMessage': 'Усі розділи головної сторінки приховані. Налаштуйте головну тут або довгим натисканням на Головна в бічному меню.',
    'homeBookmarksEmptyMessage': 'Закладок ще немає',
  },
  'zh': {
    'homeArrangeTitle': '自定义主页',
    'homeArrangeHint': '选择要在主页显示的部分，并拖动以重新排序。',
    'homeArrangeSettingsSubtitle': '显示、隐藏并重新排序主页部分',
    'homeArrangeRestore': '恢复默认设置',
    'homeAllSectionsHiddenTitle': '主页未显示任何内容',
    'homeAllSectionsHiddenMessage': '所有主页部分均已隐藏。可在此处自定义主页，或在侧边栏长按“主页”进行设置。',
    'homeBookmarksEmptyMessage': '暂无书签',
  },
  'tr': {
    'drawerArrangeTitle': 'Yan menüyü düzenle',
    'drawerArrangeHint': 'Yan menüdeki bölümleri istediğiniz sıraya koymak için tutamaçları sürükleyin. Bunu açmak için menüdeki bir bölüm başlığına uzun da basabilirsiniz.',
    'drawerArrangeRestore': 'Varsayılan sırayı geri yükle',
    'drawerArrangeSettingsSubtitle': 'Kasaların, yer imlerinin, depolamanın ve kategorilerin sırasını seçin',
    'homeArrangeTitle': 'Ana Sayfayı Özelleştir',
    'homeArrangeHint': 'Ana Sayfada hangi bölümlerin gösterileceğini seçin ve sıralamak için sürükleyin.',
    'homeArrangeSettingsSubtitle': 'Ana Sayfa bölümlerini gösterin, gizleyin ve yeniden sıralayın',
    'homeArrangeRestore': 'Varsayılanları geri yükle',
    'homeAllSectionsHiddenTitle': 'Ana Sayfada gösterilecek bir şey yok',
    'homeAllSectionsHiddenMessage': 'Tüm Ana Sayfa bölümleri gizli. Ana Sayfayı buradan veya yan menüde Ana Sayfa öğesine uzun basarak özelleştirin.',
    'homeBookmarksEmptyMessage': 'Henüz yer imi yok',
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