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
  'sectionMusicPlayer': "Music player",
  '@sectionMusicPlayer': {
    'description': "Settings section header on the Appearance & Interface page for the music player options",
  },
  'useWaveformTimelineTitle': "Waveform timeline",
  '@useWaveformTimelineTitle': {
    'description': "Settings switch title: draw the track's waveform as the seek bar in the music players",
  },
  'useWaveformTimelineSubtitle': "Show the track's waveform as the seek bar in the music players. Turn off for a regular slider.",
  '@useWaveformTimelineSubtitle': {
    'description': "Settings switch subtitle for the waveform timeline",
  },
  'useAmbientBackgroundTitle': "Ambient background",
  '@useAmbientBackgroundTitle': {
    'description': "Settings switch title: tint the music players' background with colors picked from the cover art",
  },
  'useAmbientBackgroundSubtitle': "Tint the music players' background with colors from the cover art.",
  '@useAmbientBackgroundSubtitle': {
    'description': "Settings switch subtitle for the ambient background",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'sectionMusicPlayer': "مشغّل الموسيقى",
    'useWaveformTimelineTitle': "الشريط الزمني الموجي",
    'useWaveformTimelineSubtitle': "عرض الشكل الموجي للمقطوعة كشريط للتقديم في مشغّلات الموسيقى. أوقفه لاستخدام شريط تمرير عادي.",
    'useAmbientBackgroundTitle': "الخلفية المحيطة",
    'useAmbientBackgroundSubtitle': "تلوين خلفية مشغّلات الموسيقى بألوان مستخرجة من غلاف الألبوم.",
  },
  'de': {
    'sectionMusicPlayer': "Musikplayer",
    'useWaveformTimelineTitle': "Wellenform-Zeitleiste",
    'useWaveformTimelineSubtitle': "Zeigt die Wellenform des Titels als Suchleiste in den Musikplayern. Ausschalten für einen normalen Schieberegler.",
    'useAmbientBackgroundTitle': "Ambient-Hintergrund",
    'useAmbientBackgroundSubtitle': "Färbt den Hintergrund der Musikplayer mit Farben aus dem Cover.",
  },
  'es': {
    'sectionMusicPlayer': "Reproductor de música",
    'useWaveformTimelineTitle': "Línea de tiempo con forma de onda",
    'useWaveformTimelineSubtitle': "Muestra la forma de onda de la pista como barra de búsqueda en los reproductores de música. Desactívalo para usar un control deslizante normal.",
    'useAmbientBackgroundTitle': "Fondo ambiental",
    'useAmbientBackgroundSubtitle': "Tiñe el fondo de los reproductores de música con colores de la carátula.",
  },
  'fr': {
    'sectionMusicPlayer': "Lecteur de musique",
    'useWaveformTimelineTitle': "Barre de progression en forme d'onde",
    'useWaveformTimelineSubtitle': "Affiche la forme d'onde du morceau comme barre de progression dans les lecteurs de musique. Désactivez pour un curseur classique.",
    'useAmbientBackgroundTitle': "Arrière-plan d'ambiance",
    'useAmbientBackgroundSubtitle': "Teinte l'arrière-plan des lecteurs de musique avec les couleurs de la pochette.",
  },
  'it': {
    'sectionMusicPlayer': "Lettore musicale",
    'useWaveformTimelineTitle': "Timeline a forma d'onda",
    'useWaveformTimelineSubtitle': "Mostra la forma d'onda del brano come barra di avanzamento nei lettori musicali. Disattiva per usare un normale cursore.",
    'useAmbientBackgroundTitle': "Sfondo ambientale",
    'useAmbientBackgroundSubtitle': "Colora lo sfondo dei lettori musicali con i colori della copertina.",
  },
  'ja': {
    'sectionMusicPlayer': "音楽プレーヤー",
    'useWaveformTimelineTitle': "波形タイムライン",
    'useWaveformTimelineSubtitle': "音楽プレーヤーのシークバーに曲の波形を表示します。オフにすると通常のスライダーになります。",
    'useAmbientBackgroundTitle': "アンビエント背景",
    'useAmbientBackgroundSubtitle': "ジャケット画像から抽出した色で音楽プレーヤーの背景を彩ります。",
  },
  'ko': {
    'sectionMusicPlayer': "음악 플레이어",
    'useWaveformTimelineTitle': "파형 타임라인",
    'useWaveformTimelineSubtitle': "음악 플레이어의 탐색 막대로 트랙의 파형을 표시합니다. 끄면 일반 슬라이더를 사용합니다.",
    'useAmbientBackgroundTitle': "앰비언트 배경",
    'useAmbientBackgroundSubtitle': "앨범 커버의 색상으로 음악 플레이어 배경에 색을 입힙니다.",
  },
  'pt': {
    'sectionMusicPlayer': "Reprodutor de música",
    'useWaveformTimelineTitle': "Linha do tempo em forma de onda",
    'useWaveformTimelineSubtitle': "Mostra a forma de onda da faixa como barra de busca nos reprodutores de música. Desative para usar um controle deslizante comum.",
    'useAmbientBackgroundTitle': "Fundo ambiente",
    'useAmbientBackgroundSubtitle': "Tinge o fundo dos reprodutores de música com as cores da capa.",
  },
  'tr': {
    'sectionMusicPlayer': "Müzik çalar",
    'useWaveformTimelineTitle': "Dalga biçimi zaman çizelgesi",
    'useWaveformTimelineSubtitle': "Müzik çalarlarda parçanın dalga biçimini arama çubuğu olarak gösterir. Kapatırsanız normal bir kaydırıcı kullanılır.",
    'useAmbientBackgroundTitle': "Ortam arka planı",
    'useAmbientBackgroundSubtitle': "Müzik çalarların arka planını kapak görselindeki renklerle renklendirir.",
  },
  'uk': {
    'sectionMusicPlayer': "Музичний плеєр",
    'useWaveformTimelineTitle': "Часова шкала у вигляді хвилі",
    'useWaveformTimelineSubtitle': "Показує хвилю доріжки як смугу перемотування в музичних плеєрах. Вимкніть, щоб використовувати звичайний повзунок.",
    'useAmbientBackgroundTitle': "Атмосферний фон",
    'useAmbientBackgroundSubtitle': "Підфарбовує фон музичних плеєрів кольорами з обкладинки.",
  },
  'zh': {
    'sectionMusicPlayer': "音乐播放器",
    'useWaveformTimelineTitle': "波形时间轴",
    'useWaveformTimelineSubtitle': "在音乐播放器中以曲目的波形作为进度条。关闭后使用普通滑块。",
    'useAmbientBackgroundTitle': "氛围背景",
    'useAmbientBackgroundSubtitle': "用封面图片中的颜色为音乐播放器背景着色。",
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