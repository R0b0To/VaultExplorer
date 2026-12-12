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
  'exposureLockConflictTitle': "Locks before other apps can use it",
  '@exposureLockConflictTitle': {
    'description': "Dialog title: a vault set to Immediately is being exposed to other apps (or a vault that is exposed is being set to Immediately), but it locks before they can use it",
  },
  'exposureLockConflictMessage': "A vault set to “Immediately” locks the moment you leave this app, and other apps can only reach an exposed vault while this app is in the background. “Screen Lock Only” keeps it available until the screen turns off.",
  '@exposureLockConflictMessage': {
    'description': "Dialog body explaining why Immediately auto-lock and exposing a vault to other apps (document provider) do not work together, and what Screen Lock Only does instead",
  },
  'exposureLockConflictUseScreenLockOnly': "Use Screen Lock Only",
  '@exposureLockConflictUseScreenLockOnly': {
    'description': "Dialog button: switch the vault's auto-lock to Screen Lock Only so the exposed vault stays available until the screen turns off",
  },
  'exposureLockConflictKeepImmediately': "Keep Immediately",
  '@exposureLockConflictKeepImmediately': {
    'description': "Dialog button: keep the Immediately auto-lock even though other apps will not be able to use the exposed vault",
  },
  'exposureLockConflictHint': "Set to “Immediately”, this vault locks as soon as you leave the app, so other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.",
  '@exposureLockConflictHint': {
    'description': "Hint shown under the document provider switch in the vault settings when the vault is exposed to other apps and its auto-lock is Immediately",
  },
  'immediateAutoLockOptionSubtitleDesktop': "Locks when you lock your computer or it goes to sleep, and when you return to the app after leaving it",
  '@immediateAutoLockOptionSubtitleDesktop': {
    'description': "Subtitle explaining the Immediately option in the per-container auto-lock picker on desktop",
  },
  'exposureLockConflictHintInherited': "This vault follows the app-wide “Immediately” lock, so it locks as soon as you leave the app and other apps can’t use it. “Screen Lock Only” keeps it available until the screen turns off.",
  '@exposureLockConflictHintInherited': {
    'description': "Hint shown under the document provider switch in the vault settings when the vault is exposed to other apps and follows the app default, which is Immediately: it locks the moment the app is left",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'exposureLockConflictTitle': "يُقفل قبل أن تتمكن التطبيقات الأخرى من استخدامه",
    'exposureLockConflictMessage': "الخزنة المضبوطة على «فورًا» تُقفل لحظة مغادرتك هذا التطبيق، ولا تستطيع التطبيقات الأخرى الوصول إلى خزنة مكشوفة إلا أثناء بقاء هذا التطبيق في الخلفية. يُبقي «قفل الشاشة فقط» الخزنة متاحة حتى تنطفئ الشاشة.",
    'exposureLockConflictUseScreenLockOnly': "استخدام «قفل الشاشة فقط»",
    'exposureLockConflictKeepImmediately': "الإبقاء على «فورًا»",
    'exposureLockConflictHint': "عند ضبطها على «فورًا»، تُقفل هذه الخزنة بمجرد مغادرتك التطبيق، لذا لا تستطيع التطبيقات الأخرى استخدامها. يُبقيها «قفل الشاشة فقط» متاحة حتى تنطفئ الشاشة.",
    'immediateAutoLockOptionSubtitleDesktop': "يُقفل عند قفل الكمبيوتر أو دخوله وضع السكون، وعند العودة إلى التطبيق بعد مغادرته",
    'exposureLockConflictHintInherited': "تتبع هذه الخزنة قفل «فورًا» العام للتطبيق، لذا تُقفل بمجرد مغادرتك التطبيق ولا تستطيع التطبيقات الأخرى استخدامها. يُبقيها «قفل الشاشة فقط» متاحة حتى تنطفئ الشاشة.",
  },
  'de': {
    'exposureLockConflictTitle': "Sperrt, bevor andere Apps zugreifen können",
    'exposureLockConflictMessage': "Ein Tresor mit „Sofort“ wird gesperrt, sobald du diese App verlässt, und andere Apps erreichen einen freigegebenen Tresor nur, solange diese App im Hintergrund läuft. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.",
    'exposureLockConflictUseScreenLockOnly': "„Nur Bildschirmsperre“ verwenden",
    'exposureLockConflictKeepImmediately': "„Sofort“ beibehalten",
    'exposureLockConflictHint': "Mit „Sofort“ wird dieser Tresor gesperrt, sobald du die App verlässt – andere Apps können ihn dann nicht nutzen. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.",
    'immediateAutoLockOptionSubtitleDesktop': "Sperrt, wenn du den Computer sperrst oder er in den Ruhezustand geht, und wenn du nach dem Verlassen zur App zurückkehrst",
    'exposureLockConflictHintInherited': "Dieser Tresor folgt der app-weiten Einstellung „Sofort“ und wird daher gesperrt, sobald du die App verlässt – andere Apps können ihn dann nicht nutzen. „Nur Bildschirmsperre“ hält ihn verfügbar, bis sich der Bildschirm ausschaltet.",
  },
  'es': {
    'exposureLockConflictTitle': "Se bloquea antes de que otras apps puedan usarla",
    'exposureLockConflictMessage': "Una bóveda configurada en «Inmediatamente» se bloquea en cuanto sales de esta app, y las demás apps solo pueden acceder a una bóveda expuesta mientras esta app está en segundo plano. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.",
    'exposureLockConflictUseScreenLockOnly': "Usar «Solo bloqueo de pantalla»",
    'exposureLockConflictKeepImmediately': "Mantener «Inmediatamente»",
    'exposureLockConflictHint': "Configurada en «Inmediatamente», esta bóveda se bloquea en cuanto sales de la app, así que otras apps no pueden usarla. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.",
    'immediateAutoLockOptionSubtitleDesktop': "Se bloquea cuando bloqueas el ordenador o entra en suspensión, y cuando vuelves a la app tras salir de ella",
    'exposureLockConflictHintInherited': "Esta bóveda sigue el bloqueo «Inmediatamente» de toda la app, así que se bloquea en cuanto sales de la app y otras apps no pueden usarla. «Solo bloqueo de pantalla» la mantiene disponible hasta que se apague la pantalla.",
  },
  'fr': {
    'exposureLockConflictTitle': "Se verrouille avant que d'autres applis puissent l'utiliser",
    'exposureLockConflictMessage': "Un coffre réglé sur « Immédiatement » se verrouille dès que vous quittez cette appli, et les autres applis ne peuvent accéder à un coffre exposé que tant que cette appli est en arrière-plan. « Verrouillage de l'écran uniquement » le garde disponible jusqu'à l'extinction de l'écran.",
    'exposureLockConflictUseScreenLockOnly': "Utiliser « Verrouillage de l'écran uniquement »",
    'exposureLockConflictKeepImmediately': "Garder « Immédiatement »",
    'exposureLockConflictHint': "Réglé sur « Immédiatement », ce coffre se verrouille dès que vous quittez l'appli, donc les autres applis ne peuvent pas l'utiliser. « Verrouillage de l'écran uniquement » le garde disponible jusqu'à l'extinction de l'écran.",
    'immediateAutoLockOptionSubtitleDesktop': "Se verrouille quand vous verrouillez l'ordinateur ou qu'il passe en veille, et quand vous revenez dans l'appli après l'avoir quittée",
    'exposureLockConflictHintInherited': "Ce coffre suit le verrouillage « Immédiatement » de toute l'appli : il se verrouille dès que vous quittez l'appli et les autres applis ne peuvent pas l'utiliser. « Verrouillage de l'écran uniquement » le garde disponible jusqu'à l'extinction de l'écran.",
  },
  'it': {
    'exposureLockConflictTitle': "Si blocca prima che altre app possano usarlo",
    'exposureLockConflictMessage': "Un vault impostato su «Immediatamente» si blocca nel momento in cui esci da questa app, e le altre app possono raggiungere un vault esposto solo mentre questa app è in background. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.",
    'exposureLockConflictUseScreenLockOnly': "Usa «Solo blocco schermo»",
    'exposureLockConflictKeepImmediately': "Mantieni «Immediatamente»",
    'exposureLockConflictHint': "Impostato su «Immediatamente», questo vault si blocca appena esci dall'app, quindi le altre app non possono usarlo. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.",
    'immediateAutoLockOptionSubtitleDesktop': "Si blocca quando blocchi il computer o va in sospensione, e quando torni all'app dopo averla lasciata",
    'exposureLockConflictHintInherited': "Questo vault segue il blocco «Immediatamente» dell'intera app, quindi si blocca appena esci dall'app e le altre app non possono usarlo. «Solo blocco schermo» lo mantiene disponibile finché lo schermo non si spegne.",
  },
  'ja': {
    'exposureLockConflictTitle': "他のアプリが使う前にロックされます",
    'exposureLockConflictMessage': "「すぐに」に設定したボルトは、このアプリを離れた瞬間にロックされます。公開したボルトに他のアプリがアクセスできるのは、このアプリがバックグラウンドにある間だけです。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。",
    'exposureLockConflictUseScreenLockOnly': "「画面ロック時のみ」を使う",
    'exposureLockConflictKeepImmediately': "「すぐに」のままにする",
    'exposureLockConflictHint': "「すぐに」に設定すると、このボルトはアプリを離れた時点でロックされるため、他のアプリは使用できません。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。",
    'immediateAutoLockOptionSubtitleDesktop': "コンピューターをロックしたとき、スリープに入ったとき、およびアプリを離れてから戻ったときにロックされます",
    'exposureLockConflictHintInherited': "このボルトはアプリ全体の「すぐに」ロック設定に従うため、アプリを離れた時点でロックされ、他のアプリは使用できません。「画面ロック時のみ」にすると、画面が消えるまで利用可能なままになります。",
  },
  'ko': {
    'exposureLockConflictTitle': "다른 앱이 사용하기 전에 잠깁니다",
    'exposureLockConflictMessage': "'즉시'로 설정된 볼트는 이 앱을 떠나는 순간 잠기며, 다른 앱은 이 앱이 백그라운드에 있는 동안에만 공개된 볼트에 접근할 수 있습니다. '화면 잠금만'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.",
    'exposureLockConflictUseScreenLockOnly': "'화면 잠금만' 사용",
    'exposureLockConflictKeepImmediately': "'즉시' 유지",
    'exposureLockConflictHint': "'즉시'로 설정하면 이 볼트는 앱을 떠나자마자 잠기므로 다른 앱에서 사용할 수 없습니다. '화면 잠금만'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.",
    'immediateAutoLockOptionSubtitleDesktop': "컴퓨터를 잠그거나 절전 모드로 전환될 때, 그리고 앱을 떠났다가 돌아올 때 잠깁니다",
    'exposureLockConflictHintInherited': "이 볼트는 앱 전체의 '즉시' 잠금 설정을 따르므로 앱을 떠나자마자 잠기고 다른 앱에서 사용할 수 없습니다. '화면 잠금만'을 사용하면 화면이 꺼질 때까지 계속 사용할 수 있습니다.",
  },
  'pt': {
    'exposureLockConflictTitle': "Bloqueia antes que outros apps possam usá-lo",
    'exposureLockConflictMessage': "Um cofre definido como «Imediatamente» é bloqueado assim que você sai deste app, e outros apps só alcançam um cofre exposto enquanto este app está em segundo plano. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.",
    'exposureLockConflictUseScreenLockOnly': "Usar «Apenas bloqueio de tela»",
    'exposureLockConflictKeepImmediately': "Manter «Imediatamente»",
    'exposureLockConflictHint': "Definido como «Imediatamente», este cofre é bloqueado assim que você sai do app, então outros apps não podem usá-lo. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.",
    'immediateAutoLockOptionSubtitleDesktop': "Bloqueia quando você bloqueia o computador ou ele entra em suspensão, e quando você volta ao app depois de sair dele",
    'exposureLockConflictHintInherited': "Este cofre segue o bloqueio «Imediatamente» de todo o app, então é bloqueado assim que você sai do app e outros apps não podem usá-lo. «Apenas bloqueio de tela» o mantém disponível até a tela desligar.",
  },
  'tr': {
    'exposureLockConflictTitle': "Diğer uygulamalar kullanamadan kilitlenir",
    'exposureLockConflictMessage': "“Hemen” olarak ayarlanan bir kasa, bu uygulamadan çıktığınız anda kilitlenir ve diğer uygulamalar açığa çıkarılmış bir kasaya yalnızca bu uygulama arka plandayken erişebilir. “Yalnızca ekran kilidi”, ekran kapanana kadar kasayı kullanılabilir tutar.",
    'exposureLockConflictUseScreenLockOnly': "“Yalnızca ekran kilidi”ni kullan",
    'exposureLockConflictKeepImmediately': "“Hemen”i koru",
    'exposureLockConflictHint': "“Hemen” olarak ayarlandığında bu kasa uygulamadan çıkar çıkmaz kilitlenir, bu yüzden diğer uygulamalar onu kullanamaz. “Yalnızca ekran kilidi”, ekran kapanana kadar kasayı kullanılabilir tutar.",
    'immediateAutoLockOptionSubtitleDesktop': "Bilgisayarı kilitlediğinizde veya uykuya geçtiğinde ve uygulamadan çıkıp geri döndüğünüzde kilitlenir",
    'exposureLockConflictHintInherited': "Bu kasa uygulama genelindeki “Hemen” kilidini izlediği için uygulamadan çıkar çıkmaz kilitlenir ve diğer uygulamalar onu kullanamaz. “Yalnızca ekran kilidi”, ekran kapanana kadar kasayı kullanılabilir tutar.",
  },
  'uk': {
    'exposureLockConflictTitle': "Блокується, перш ніж інші застосунки зможуть його використати",
    'exposureLockConflictMessage': "Сховище з налаштуванням «Одразу» блокується в ту мить, коли ви виходите із застосунку, а інші застосунки можуть дістатися відкритого сховища, лише поки цей застосунок у фоновому режимі. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.",
    'exposureLockConflictUseScreenLockOnly': "Використати «Лише блокування екрана»",
    'exposureLockConflictKeepImmediately': "Залишити «Одразу»",
    'exposureLockConflictHint': "З налаштуванням «Одразу» це сховище блокується, щойно ви виходите із застосунку, тож інші застосунки не можуть його використовувати. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.",
    'immediateAutoLockOptionSubtitleDesktop': "Блокується, коли ви блокуєте комп'ютер або він переходить у режим сну, а також коли ви повертаєтеся до застосунку після виходу з нього",
    'exposureLockConflictHintInherited': "Це сховище дотримується загального блокування застосунку «Одразу», тож блокується, щойно ви виходите із застосунку, і інші застосунки не можуть його використовувати. «Лише блокування екрана» залишає його доступним, доки екран не вимкнеться.",
  },
  'zh': {
    'exposureLockConflictTitle': "会在其他应用使用之前锁定",
    'exposureLockConflictMessage': "设为“立即”的保险库会在你离开此应用的瞬间锁定，而其他应用只有在此应用处于后台时才能访问已公开的保险库。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。",
    'exposureLockConflictUseScreenLockOnly': "使用“仅屏幕锁定”",
    'exposureLockConflictKeepImmediately': "保持“立即”",
    'exposureLockConflictHint': "设为“立即”后，此保险库会在你离开应用时立即锁定，因此其他应用无法使用它。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。",
    'immediateAutoLockOptionSubtitleDesktop': "在你锁定电脑或电脑进入睡眠时锁定，并在你离开应用后返回时锁定",
    'exposureLockConflictHintInherited': "此保险库遵循应用全局的“立即”锁定设置，因此会在你离开应用时立即锁定，其他应用无法使用它。“仅屏幕锁定”会让它保持可用，直到屏幕熄灭。",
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