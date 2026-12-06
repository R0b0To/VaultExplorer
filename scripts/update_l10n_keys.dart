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
  'privacyPointNoNetworkBodyDesktop': "VaultExplorer has no analytics or telemetry. Media playback reaches the built-in player over a local-only connection on this computer that is protected by a random token.",
  '@privacyPointNoNetworkBodyDesktop': {
    'description': "Privacy sheet point body on desktop: no network use of its own",
  },
  'privacyPointNoDiskLeaksBodyDesktop': "Decryption and re-encryption happen in memory. A few actions put readable data on this computer: exporting, opening a file in another app, and previewing a file from inside an archive. Archive previews use a private folder that only your account can open; it is emptied when you lock the vault or close the app. Large edits to CryFS vaults are held in memory or in an encrypted scratch file.",
  '@privacyPointNoDiskLeaksBodyDesktop': {
    'description': "Privacy sheet point body on desktop: where readable data can end up",
  },
  'privacyPointSavedVaultsTitleDesktop': "Saved vault list",
  '@privacyPointSavedVaultsTitleDesktop': {
    'description': "Privacy sheet point title on desktop: where the list of saved vaults is kept",
  },
  'privacyPointSavedVaultsBodyDesktop': "The names, paths and unlock methods of vaults you choose to remember are kept in an encrypted file in your account's local application data folder, not in Documents or any synced folder. Turn on \"Don't save vault list\" in Settings to keep them in memory only. Older versions stored this list unencrypted in Documents; if that folder is synced to the cloud, delete the old containers_v2.json file there.",
  '@privacyPointSavedVaultsBodyDesktop': {
    'description': "Privacy sheet point body on desktop: encrypted private saved vault list",
  },
  'privacyPointOsLimitsTitleDesktop': "What the system can still keep",
  '@privacyPointOsLimitsTitleDesktop': {
    'description': "Privacy sheet point title on desktop: limits of the app's protection",
  },
  'privacyPointOsLimitsBodyDesktop': "Anything you export, open in another app, mount or copy out leaves VaultExplorer's protection: the receiving app can keep a copy, and your operating system may keep recent-file lists, crash or memory dumps and installation traces. Use those actions only for what you need.",
  '@privacyPointOsLimitsBodyDesktop': {
    'description': "Privacy sheet point body on desktop: what the OS and other apps may retain",
  },
  'privacyPointKeystoreTitleDesktop': "Secrets stay in the system credential store",
  '@privacyPointKeystoreTitleDesktop': {
    'description': "Privacy sheet point title on desktop: secrets are kept in the OS credential store",
  },
  'privacyPointKeystoreBodyDesktop': "Remembered passwords and keys are stored with your operating system's credential protection (Windows DPAPI, or the Linux keyring), not in VaultExplorer's own files.",
  '@privacyPointKeystoreBodyDesktop': {
    'description': "Privacy sheet point body on desktop: secrets are kept in the OS credential store",
  },
  'sessionOnlyVaultsTitle': "Don't save vault list",
  '@sessionOnlyVaultsTitle': {
    'description': "Desktop security setting: keep the vault list and storage locations in memory only",
  },
  'sessionOnlyVaultsSubtitle': "Keep vaults you add or open only until you close the app; nothing that identifies them is written to disk",
  '@sessionOnlyVaultsSubtitle': {
    'description': "Subtitle of the session-only vault list switch",
  },
  'lockAppOnSessionLockTitle': "Lock App When the Computer Locks",
  '@lockAppOnSessionLockTitle': {
    'description': "Desktop settings toggle title: lock the app as soon as the user locks the computer or it goes to sleep",
  },
  'lockAppOnSessionLockSubtitle': "Show the lock screen as soon as you lock your computer or it goes to sleep",
  '@lockAppOnSessionLockSubtitle': {
    'description': "Desktop settings toggle subtitle: the lock screen appears as soon as the computer is locked or goes to sleep",
  },
  'screenLockOnlyAutoLockOptionSubtitleDesktop': "Locks only when you lock your computer or it goes to sleep — not when the app is backgrounded",
  '@screenLockOnlyAutoLockOptionSubtitleDesktop': {
    'description': "Desktop subtitle of the 'Screen Lock Only' auto-lock option: locks only when the computer is locked or goes to sleep",
  },
  'autoSyncScheduledTitleDesktop': "Run daily while the vault is unlocked",
  '@autoSyncScheduledTitleDesktop': {
    'description': "Desktop title of the switch that runs a sync rule every day at a set time while its vault is unlocked",
  },
  'autoSyncScheduledSubtitleDesktop': "Runs at the time below while this vault is unlocked and the app is open. If it is locked or the app is closed at that time, the run is skipped.",
  '@autoSyncScheduledSubtitleDesktop': {
    'description': "Desktop subtitle of the daily scheduled sync switch: it only runs while the vault is unlocked and the app is open",
  },
  'autoSyncScheduledTimeSubtitleDesktop': "Your computer's local time. The run starts within a minute of it.",
  '@autoSyncScheduledTimeSubtitleDesktop': {
    'description': "Desktop subtitle of the daily scheduled sync time row",
  },
  'autoSyncIncludeLabel': "Only sync items matching",
  '@autoSyncIncludeLabel': {
    'description': "Label of the auto-sync rule's include-filter text field",
  },
  'autoSyncIncludeHelper': "Leave empty to sync everything. One pattern per line: *.pdf picks those files anywhere; Photos picks everything inside folders with that name; Projects/2024 picks that path from the sync root. The skip list below still wins.",
  '@autoSyncIncludeHelper': {
    'description': "Helper text under the include-filter field of an auto-sync rule; same pattern syntax as the skip list",
  },
  'autoSyncDeleteSourceAfterExportTitle': "Delete vault files after export",
  '@autoSyncDeleteSourceAfterExportTitle': {
    'description': "Switch title on a vault-to-folder auto-sync rule: move files out of the vault",
  },
  'autoSyncDeleteSourceAfterExportSubtitle': "Vault-to-folder only. A vault file is deleted after the folder copy is committed and its SHA-256 matches. The folder copy is not encrypted.",
  '@autoSyncDeleteSourceAfterExportSubtitle': {
    'description': "Switch subtitle for deleting vault files after they are exported to the folder",
  },
  'autoSyncDeleteAfterExportWarningTitle': "Remove files from the vault?",
  '@autoSyncDeleteAfterExportWarningTitle': {
    'description': "Confirmation dialog title shown when enabling delete-after-export",
  },
  'autoSyncDeleteAfterExportWarningMessage': "With this on, every file this rule copies out of the vault is deleted from the vault once the copy in the folder is verified by SHA-256. The folder copy is then the only one left, and VaultExplorer does not encrypt it. Continue only if you want the vault copies removed.",
  '@autoSyncDeleteAfterExportWarningMessage': {
    'description': "Confirmation dialog message shown when enabling delete-after-export",
  },
  'autoSyncDeleteUnavailableWhileMoving': "Not used while source files are deleted after copying.",
  '@autoSyncDeleteUnavailableWhileMoving': {
    'description': "Subtitle of the disabled Copy deletions switch while a delete-source-after-copy option is on",
  },
  'dropImportCannotDropHere': "Files can’t be dropped here.",
  '@dropImportCannotDropHere': {
    'description': "Desktop: shown when files from the operating system are dropped on a place that cannot receive them (an archive being browsed)",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'privacyPointNoNetworkBodyDesktop': "لا يحتوي VaultExplorer على تحليلات أو قياس عن بُعد. يصل تشغيل الوسائط إلى المشغّل المدمج عبر اتصال محلي فقط على هذا الحاسوب محمي برمز عشوائي.",
    'privacyPointNoDiskLeaksBodyDesktop': "يحدث فك التشفير وإعادة التشفير في الذاكرة. تضع إجراءات قليلة بيانات مقروءة على هذا الحاسوب: التصدير، وفتح ملف في تطبيق آخر، ومعاينة ملف من داخل أرشيف. تستخدم معاينات الأرشيف مجلدًا خاصًا لا يمكن فتحه إلا لحسابك؛ ويُفرَّغ عند قفل الخزنة أو إغلاق التطبيق. تُحفظ التعديلات الكبيرة على خزنات CryFS في الذاكرة أو في ملف مؤقت مشفّر.",
    'privacyPointSavedVaultsTitleDesktop': "قائمة الخزنات المحفوظة",
    'privacyPointSavedVaultsBodyDesktop': "تُحفظ أسماء ومسارات وطرق فتح الخزنات التي تختار تذكّرها في ملف مشفّر داخل مجلد بيانات التطبيق المحلية الخاص بحسابك، وليس في المستندات أو أي مجلد متزامن. فعّل «عدم حفظ قائمة الخزنات» في الإعدادات لإبقائها في الذاكرة فقط. خزّنت الإصدارات الأقدم هذه القائمة دون تشفير في المستندات؛ وإذا كان ذلك المجلد متزامنًا مع السحابة، فاحذف ملف containers_v2.json القديم من هناك.",
    'privacyPointOsLimitsTitleDesktop': "ما الذي قد يظل النظام يحتفظ به",
    'privacyPointOsLimitsBodyDesktop': "أي شيء تصدّره أو تفتحه في تطبيق آخر أو توصّله أو تنسخه إلى الخارج يخرج من حماية VaultExplorer: قد يحتفظ التطبيق المستقبِل بنسخة، وقد يحتفظ نظام التشغيل بقوائم الملفات الأخيرة وتفريغات الأعطال أو الذاكرة وآثار التثبيت. استخدم هذه الإجراءات لما تحتاج إليه فقط.",
    'privacyPointKeystoreTitleDesktop': "تبقى الأسرار في مخزن بيانات اعتماد النظام",
    'privacyPointKeystoreBodyDesktop': "تُخزَّن كلمات المرور والمفاتيح المتذكَّرة باستخدام حماية بيانات الاعتماد في نظام التشغيل (Windows DPAPI أو حلقة مفاتيح Linux)، وليس في ملفات VaultExplorer الخاصة.",
    'sessionOnlyVaultsTitle': "عدم حفظ قائمة الخزنات",
    'sessionOnlyVaultsSubtitle': "الاحتفاظ بالخزنات التي تضيفها أو تفتحها حتى إغلاق التطبيق فقط؛ لا يُكتب أي شيء يعرّف بها على القرص",
    'autoSyncIncludeLabel': "مزامنة العناصر المطابقة فقط",
    'autoSyncIncludeHelper': "اتركه فارغًا لمزامنة كل شيء. نمط واحد في كل سطر: ‎*.pdf يختار هذه الملفات في أي مكان؛ Photos يختار كل ما بداخل المجلدات بهذا الاسم؛ Projects/2024 يختار هذا المسار بدءًا من جذر المزامنة. تظل قائمة التخطي أدناه ذات الأولوية.",
    'autoSyncDeleteSourceAfterExportTitle': "حذف ملفات الخزنة بعد التصدير",
    'autoSyncDeleteSourceAfterExportSubtitle': "من الخزنة إلى المجلد فقط. يُحذف ملف الخزنة بعد تثبيت نسخة المجلد وتطابق SHA-256 الخاص بها. نسخة المجلد غير مشفرة.",
    'autoSyncDeleteAfterExportWarningTitle': "إزالة الملفات من الخزنة؟",
    'autoSyncDeleteAfterExportWarningMessage': "عند التفعيل، يُحذف من الخزنة كل ملف تنسخه هذه القاعدة خارجها بعد التحقق من نسخة المجلد عبر SHA-256. تصبح نسخة المجلد عندها النسخة الوحيدة المتبقية، ولا يقوم VaultExplorer بتشفيرها. تابع فقط إذا كنت تريد إزالة نسخ الخزنة.",
    'autoSyncDeleteUnavailableWhileMoving': "لا يُستخدم أثناء حذف الملفات المصدرية بعد النسخ.",
    'dropImportCannotDropHere': "لا يمكن إفلات الملفات هنا.",
  },
  'de': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer enthält weder Analysen noch Telemetrie. Die Medienwiedergabe erreicht den integrierten Player über eine rein lokale Verbindung auf diesem Computer, die durch ein zufälliges Token geschützt ist.",
    'privacyPointNoDiskLeaksBodyDesktop': "Entschlüsselung und Neuverschlüsselung finden im Arbeitsspeicher statt. Einige wenige Aktionen legen lesbare Daten auf diesem Computer ab: das Exportieren, das Öffnen einer Datei in einer anderen App und die Vorschau einer Datei aus einem Archiv. Archivvorschauen nutzen einen privaten Ordner, den nur Ihr Konto öffnen kann; er wird geleert, wenn Sie den Tresor sperren oder die App schließen. Große Änderungen an CryFS-Tresoren werden im Arbeitsspeicher oder in einer verschlüsselten Auslagerungsdatei gehalten.",
    'privacyPointSavedVaultsTitleDesktop': "Gespeicherte Tresorliste",
    'privacyPointSavedVaultsBodyDesktop': "Namen, Pfade und Entsperrmethoden der Tresore, die Sie sich merken möchten, werden in einer verschlüsselten Datei im lokalen Anwendungsdaten-Ordner Ihres Kontos gespeichert, nicht in „Dokumente“ oder einem synchronisierten Ordner. Aktivieren Sie in den Einstellungen „Tresorliste nicht speichern“, um sie nur im Arbeitsspeicher zu halten. Ältere Versionen haben diese Liste unverschlüsselt in „Dokumente“ gespeichert; falls dieser Ordner mit der Cloud synchronisiert wird, löschen Sie dort die alte Datei containers_v2.json.",
    'privacyPointOsLimitsTitleDesktop': "Was das System dennoch behalten kann",
    'privacyPointOsLimitsBodyDesktop': "Alles, was Sie exportieren, in einer anderen App öffnen, einhängen oder herauskopieren, verlässt den Schutz von VaultExplorer: Die empfangende App kann eine Kopie behalten, und Ihr Betriebssystem speichert möglicherweise Listen zuletzt verwendeter Dateien, Absturz- oder Speicherabbilder sowie Installationsspuren. Nutzen Sie diese Aktionen nur für das, was Sie wirklich brauchen.",
    'privacyPointKeystoreTitleDesktop': "Geheimnisse bleiben im Anmeldeinformationsspeicher des Systems",
    'privacyPointKeystoreBodyDesktop': "Gemerkte Passwörter und Schlüssel werden mit dem Anmeldeinformationsschutz Ihres Betriebssystems (Windows DPAPI oder der Linux-Schlüsselbund) gespeichert, nicht in eigenen Dateien von VaultExplorer.",
    'sessionOnlyVaultsTitle': "Tresorliste nicht speichern",
    'sessionOnlyVaultsSubtitle': "Hinzugefügte oder geöffnete Tresore nur bis zum Schließen der App behalten; nichts, was sie identifiziert, wird auf die Festplatte geschrieben",
    'autoSyncIncludeLabel': "Nur passende Elemente synchronisieren",
    'autoSyncIncludeHelper': "Leer lassen, um alles zu synchronisieren. Ein Muster pro Zeile: *.pdf wählt solche Dateien überall aus; Photos wählt alles in Ordnern mit diesem Namen; Projects/2024 wählt diesen Pfad ab dem Synchronisierungsstamm. Die Überspringen-Liste unten hat weiterhin Vorrang.",
    'autoSyncDeleteSourceAfterExportTitle': "Tresordateien nach dem Export löschen",
    'autoSyncDeleteSourceAfterExportSubtitle': "Nur Tresor → Ordner. Eine Tresordatei wird gelöscht, sobald die Kopie im Ordner festgeschrieben ist und ihr SHA-256 übereinstimmt. Die Kopie im Ordner ist nicht verschlüsselt.",
    'autoSyncDeleteAfterExportWarningTitle': "Dateien aus dem Tresor entfernen?",
    'autoSyncDeleteAfterExportWarningMessage': "Bei aktivierter Option wird jede Datei, die diese Regel aus dem Tresor kopiert, aus dem Tresor gelöscht, sobald die Kopie im Ordner per SHA-256 geprüft wurde. Die Kopie im Ordner ist dann die einzige verbliebene, und VaultExplorer verschlüsselt sie nicht. Nur fortfahren, wenn die Tresorkopien entfernt werden sollen.",
    'autoSyncDeleteUnavailableWhileMoving': "Wird nicht verwendet, solange Quelldateien nach dem Kopieren gelöscht werden.",
    'dropImportCannotDropHere': "Dateien können hier nicht abgelegt werden.",
  },
  'es': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer no tiene análisis ni telemetría. La reproducción multimedia llega al reproductor integrado mediante una conexión únicamente local en este equipo, protegida por un token aleatorio.",
    'privacyPointNoDiskLeaksBodyDesktop': "El descifrado y el nuevo cifrado se realizan en memoria. Algunas acciones dejan datos legibles en este equipo: exportar, abrir un archivo en otra app y previsualizar un archivo desde dentro de un archivo comprimido. Las vistas previas de archivos comprimidos usan una carpeta privada que solo su cuenta puede abrir; se vacía al bloquear la bóveda o cerrar la app. Las ediciones grandes en bóvedas CryFS se mantienen en memoria o en un archivo temporal cifrado.",
    'privacyPointSavedVaultsTitleDesktop': "Lista de bóvedas guardadas",
    'privacyPointSavedVaultsBodyDesktop': "Los nombres, las rutas y los métodos de desbloqueo de las bóvedas que decida recordar se guardan en un archivo cifrado dentro de la carpeta local de datos de aplicación de su cuenta, no en Documentos ni en ninguna carpeta sincronizada. Active «No guardar la lista de bóvedas» en Ajustes para mantenerlos solo en memoria. Versiones anteriores guardaban esta lista sin cifrar en Documentos; si esa carpeta se sincroniza con la nube, elimine allí el antiguo archivo containers_v2.json.",
    'privacyPointOsLimitsTitleDesktop': "Lo que el sistema aún puede conservar",
    'privacyPointOsLimitsBodyDesktop': "Todo lo que exporte, abra en otra app, monte o copie fuera sale de la protección de VaultExplorer: la app receptora puede conservar una copia y su sistema operativo puede guardar listas de archivos recientes, volcados de fallos o de memoria y rastros de instalación. Use esas acciones solo para lo que necesite.",
    'privacyPointKeystoreTitleDesktop': "Los secretos permanecen en el almacén de credenciales del sistema",
    'privacyPointKeystoreBodyDesktop': "Las contraseñas y claves recordadas se guardan con la protección de credenciales de su sistema operativo (Windows DPAPI o el depósito de claves de Linux), no en los archivos propios de VaultExplorer.",
    'sessionOnlyVaultsTitle': "No guardar la lista de bóvedas",
    'sessionOnlyVaultsSubtitle': "Mantiene las bóvedas que añada o abra solo hasta que cierre la app; no se escribe en disco nada que las identifique",
    'autoSyncIncludeLabel': "Sincronizar solo los elementos que coincidan",
    'autoSyncIncludeHelper': "Déjalo vacío para sincronizar todo. Un patrón por línea: *.pdf elige esos archivos en cualquier lugar; Photos elige todo lo que haya dentro de carpetas con ese nombre; Projects/2024 elige esa ruta desde la raíz de sincronización. La lista de omisión de abajo sigue teniendo prioridad.",
    'autoSyncDeleteSourceAfterExportTitle': "Eliminar archivos de la bóveda después de exportar",
    'autoSyncDeleteSourceAfterExportSubtitle': "Solo de bóveda a carpeta. Un archivo de la bóveda se elimina cuando la copia en la carpeta está confirmada y su SHA-256 coincide. La copia en la carpeta no está cifrada.",
    'autoSyncDeleteAfterExportWarningTitle': "¿Eliminar archivos de la bóveda?",
    'autoSyncDeleteAfterExportWarningMessage': "Con esto activado, cada archivo que esta regla copie fuera de la bóveda se elimina de la bóveda cuando la copia en la carpeta se verifica con SHA-256. La copia en la carpeta será la única que quede y VaultExplorer no la cifra. Continúa solo si quieres eliminar las copias de la bóveda.",
    'autoSyncDeleteUnavailableWhileMoving': "No se usa mientras los archivos de origen se eliminan después de copiarlos.",
    'dropImportCannotDropHere': "No se pueden soltar archivos aquí.",
  },
  'fr': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer ne contient ni analyse ni télémétrie. La lecture multimédia parvient au lecteur intégré via une connexion strictement locale sur cet ordinateur, protégée par un jeton aléatoire.",
    'privacyPointNoDiskLeaksBodyDesktop': "Le déchiffrement et le rechiffrement s'effectuent en mémoire. Quelques actions placent des données lisibles sur cet ordinateur : l'exportation, l'ouverture d'un fichier dans une autre application et l'aperçu d'un fichier contenu dans une archive. Les aperçus d'archive utilisent un dossier privé que seul votre compte peut ouvrir ; il est vidé lorsque vous verrouillez le coffre ou fermez l'application. Les modifications volumineuses des coffres CryFS sont conservées en mémoire ou dans un fichier temporaire chiffré.",
    'privacyPointSavedVaultsTitleDesktop': "Liste des coffres enregistrés",
    'privacyPointSavedVaultsBodyDesktop': "Les noms, chemins et méthodes de déverrouillage des coffres que vous choisissez de mémoriser sont conservés dans un fichier chiffré situé dans le dossier local des données d'application de votre compte, et non dans Documents ni dans un dossier synchronisé. Activez « Ne pas enregistrer la liste des coffres » dans les réglages pour les conserver uniquement en mémoire. D'anciennes versions enregistraient cette liste sans chiffrement dans Documents ; si ce dossier est synchronisé dans le cloud, supprimez-y l'ancien fichier containers_v2.json.",
    'privacyPointOsLimitsTitleDesktop': "Ce que le système peut encore conserver",
    'privacyPointOsLimitsBodyDesktop': "Tout ce que vous exportez, ouvrez dans une autre application, montez ou copiez à l'extérieur quitte la protection de VaultExplorer : l'application destinataire peut en garder une copie, et votre système d'exploitation peut conserver des listes de fichiers récents, des vidages mémoire ou de plantage ainsi que des traces d'installation. N'utilisez ces actions que pour ce dont vous avez besoin.",
    'privacyPointKeystoreTitleDesktop': "Les secrets restent dans le gestionnaire d'identifiants du système",
    'privacyPointKeystoreBodyDesktop': "Les mots de passe et clés mémorisés sont enregistrés avec la protection des identifiants de votre système d'exploitation (Windows DPAPI ou le trousseau Linux), et non dans les fichiers propres de VaultExplorer.",
    'sessionOnlyVaultsTitle': "Ne pas enregistrer la liste des coffres",
    'sessionOnlyVaultsSubtitle': "Conserve les coffres ajoutés ou ouverts uniquement jusqu'à la fermeture de l'application ; rien qui permette de les identifier n'est écrit sur le disque",
    'autoSyncIncludeLabel': "Synchroniser uniquement les éléments correspondants",
    'autoSyncIncludeHelper': "Laissez vide pour tout synchroniser. Un motif par ligne : *.pdf sélectionne ces fichiers où qu'ils soient ; Photos sélectionne tout le contenu des dossiers portant ce nom ; Projects/2024 sélectionne ce chemin depuis la racine de synchronisation. La liste d'exclusion ci-dessous reste prioritaire.",
    'autoSyncDeleteSourceAfterExportTitle': "Supprimer les fichiers du coffre après l’exportation",
    'autoSyncDeleteSourceAfterExportSubtitle': "Coffre vers dossier uniquement. Un fichier du coffre est supprimé une fois la copie validée dans le dossier et son SHA-256 identique. La copie dans le dossier n’est pas chiffrée.",
    'autoSyncDeleteAfterExportWarningTitle': "Supprimer des fichiers du coffre ?",
    'autoSyncDeleteAfterExportWarningMessage': "Lorsque cette option est activée, chaque fichier que cette règle copie hors du coffre est supprimé du coffre dès que la copie dans le dossier est vérifiée par SHA-256. La copie dans le dossier est alors la seule restante, et VaultExplorer ne la chiffre pas. Continuez uniquement si vous voulez supprimer les copies du coffre.",
    'autoSyncDeleteUnavailableWhileMoving': "Non utilisé tant que les fichiers source sont supprimés après la copie.",
    'dropImportCannotDropHere': "Impossible de déposer des fichiers ici.",
  },
  'it': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer non ha analisi né telemetria. La riproduzione multimediale raggiunge il lettore integrato tramite una connessione esclusivamente locale su questo computer, protetta da un token casuale.",
    'privacyPointNoDiskLeaksBodyDesktop': "Decifratura e ricifratura avvengono in memoria. Alcune azioni scrivono dati leggibili su questo computer: l'esportazione, l'apertura di un file in un'altra app e l'anteprima di un file dall'interno di un archivio. Le anteprime degli archivi usano una cartella privata che solo il tuo account può aprire; viene svuotata quando blocchi il vault o chiudi l'app. Le modifiche di grandi dimensioni ai vault CryFS vengono tenute in memoria o in un file temporaneo cifrato.",
    'privacyPointSavedVaultsTitleDesktop': "Elenco dei vault salvati",
    'privacyPointSavedVaultsBodyDesktop': "I nomi, i percorsi e i metodi di sblocco dei vault che scegli di ricordare sono conservati in un file cifrato nella cartella locale dei dati delle applicazioni del tuo account, non in Documenti né in alcuna cartella sincronizzata. Attiva «Non salvare l'elenco dei vault» nelle Impostazioni per mantenerli solo in memoria. Le versioni precedenti salvavano questo elenco in chiaro in Documenti; se quella cartella è sincronizzata nel cloud, elimina lì il vecchio file containers_v2.json.",
    'privacyPointOsLimitsTitleDesktop': "Cosa può comunque conservare il sistema",
    'privacyPointOsLimitsBodyDesktop': "Tutto ciò che esporti, apri in un'altra app, monti o copi all'esterno esce dalla protezione di VaultExplorer: l'app destinataria può conservarne una copia e il sistema operativo può mantenere elenchi di file recenti, dump di arresto o di memoria e tracce di installazione. Usa queste azioni solo per ciò che ti serve.",
    'privacyPointKeystoreTitleDesktop': "I segreti restano nell'archivio credenziali del sistema",
    'privacyPointKeystoreBodyDesktop': "Le password e le chiavi memorizzate vengono salvate con la protezione delle credenziali del sistema operativo (Windows DPAPI o il portachiavi Linux), non nei file di VaultExplorer.",
    'sessionOnlyVaultsTitle': "Non salvare l'elenco dei vault",
    'sessionOnlyVaultsSubtitle': "Mantiene i vault aggiunti o aperti solo finché non chiudi l'app; nulla che li identifichi viene scritto su disco",
    'autoSyncIncludeLabel': "Sincronizza solo gli elementi corrispondenti",
    'autoSyncIncludeHelper': "Lascia vuoto per sincronizzare tutto. Un modello per riga: *.pdf seleziona quei file ovunque; Photos seleziona tutto ciò che si trova nelle cartelle con quel nome; Projects/2024 seleziona quel percorso dalla radice di sincronizzazione. L'elenco di esclusione qui sotto ha comunque la precedenza.",
    'autoSyncDeleteSourceAfterExportTitle': "Elimina i file del vault dopo l’esportazione",
    'autoSyncDeleteSourceAfterExportSubtitle': "Solo da vault a cartella. Un file del vault viene eliminato dopo che la copia nella cartella è confermata e il suo SHA-256 coincide. La copia nella cartella non è cifrata.",
    'autoSyncDeleteAfterExportWarningTitle': "Rimuovere i file dal vault?",
    'autoSyncDeleteAfterExportWarningMessage': "Con questa opzione attiva, ogni file che questa regola copia fuori dal vault viene eliminato dal vault dopo che la copia nella cartella è verificata con SHA-256. La copia nella cartella resta l’unica e VaultExplorer non la cifra. Continua solo se vuoi rimuovere le copie dal vault.",
    'autoSyncDeleteUnavailableWhileMoving': "Non usato mentre i file sorgente vengono eliminati dopo la copia.",
    'dropImportCannotDropHere': "Qui non è possibile rilasciare file.",
  },
  'ja': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer には分析機能もテレメトリもありません。メディア再生は、ランダムなトークンで保護されたこのコンピュータ上のローカル専用接続を通じて内蔵プレーヤーに届きます。",
    'privacyPointNoDiskLeaksBodyDesktop': "復号と再暗号化はメモリ上で行われます。エクスポート、別のアプリでファイルを開く操作、アーカイブ内のファイルのプレビューといった一部の操作では、読み取り可能なデータがこのコンピュータ上に置かれます。アーカイブのプレビューには、お使いのアカウントのみが開けるプライベートフォルダが使用され、保管庫をロックするかアプリを閉じると空になります。CryFS 保管庫への大きな編集は、メモリ上または暗号化された一時ファイルに保持されます。",
    'privacyPointSavedVaultsTitleDesktop': "保存済み保管庫リスト",
    'privacyPointSavedVaultsBodyDesktop': "記憶することを選んだ保管庫の名前、パス、ロック解除方法は、ドキュメントや同期フォルダではなく、お使いのアカウントのローカルアプリケーションデータフォルダ内の暗号化ファイルに保存されます。メモリ上のみに保持するには、設定で「保管庫リストを保存しない」をオンにしてください。以前のバージョンではこのリストがドキュメント内に暗号化されずに保存されていました。そのフォルダがクラウドに同期されている場合は、そこにある古い containers_v2.json ファイルを削除してください。",
    'privacyPointOsLimitsTitleDesktop': "システムが引き続き保持し得る情報",
    'privacyPointOsLimitsBodyDesktop': "エクスポート、別のアプリで開く、マウント、または外部へコピーしたものはすべて VaultExplorer の保護下から離れます。受け取り側のアプリがコピーを保持することがあり、OS が最近使ったファイルの一覧、クラッシュダンプやメモリダンプ、インストールの痕跡を残す場合があります。これらの操作は必要なものにのみ使用してください。",
    'privacyPointKeystoreTitleDesktop': "秘密情報はシステムの資格情報ストアに保管されます",
    'privacyPointKeystoreBodyDesktop': "記憶したパスワードやキーは、VaultExplorer 独自のファイルではなく、OS の資格情報保護機能（Windows DPAPI または Linux キーリング）を使って保存されます。",
    'sessionOnlyVaultsTitle': "保管庫リストを保存しない",
    'sessionOnlyVaultsSubtitle': "追加または開いた保管庫をアプリを閉じるまでのみ保持し、それらを特定する情報は一切ディスクに書き込みません",
    'autoSyncIncludeLabel': "一致する項目のみ同期",
    'autoSyncIncludeHelper': "空欄にするとすべてを同期します。1行に1パターン：*.pdf はどこにあってもそれらのファイルを対象にし、Photos はその名前のフォルダ内のすべてを対象にし、Projects/2024 は同期ルートからそのパスを対象にします。下のスキップリストが引き続き優先されます。",
    'autoSyncDeleteSourceAfterExportTitle': "エクスポート後に保管庫のファイルを削除",
    'autoSyncDeleteSourceAfterExportSubtitle': "保管庫からフォルダへの同期のみ。フォルダへのコピーが確定し、SHA-256が一致した後に保管庫のファイルを削除します。フォルダ内のコピーは暗号化されません。",
    'autoSyncDeleteAfterExportWarningTitle': "保管庫からファイルを削除しますか？",
    'autoSyncDeleteAfterExportWarningMessage': "オンにすると、このルールが保管庫の外へコピーしたすべてのファイルは、フォルダ内のコピーがSHA-256で検証された後、保管庫から削除されます。その後はフォルダ内のコピーだけが残り、VaultExplorerはそれを暗号化しません。保管庫のコピーを削除してよい場合のみ続行してください。",
    'autoSyncDeleteUnavailableWhileMoving': "コピー後に元のファイルを削除する設定の間は使用されません。",
    'dropImportCannotDropHere': "ここにはファイルをドロップできません。",
  },
  'ko': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer에는 분석이나 텔레메트리가 없습니다. 미디어 재생은 무작위 토큰으로 보호되는 이 컴퓨터 내부의 로컬 전용 연결을 통해 내장 플레이어로 전달됩니다.",
    'privacyPointNoDiskLeaksBodyDesktop': "복호화와 재암호화는 메모리에서 이루어집니다. 내보내기, 다른 앱에서 파일 열기, 압축 파일 내부의 파일 미리 보기 같은 일부 작업은 이 컴퓨터에 읽을 수 있는 데이터를 남깁니다. 압축 파일 미리 보기는 본인 계정만 열 수 있는 비공개 폴더를 사용하며, 볼트를 잠그거나 앱을 닫으면 비워집니다. CryFS 볼트의 큰 편집 내용은 메모리나 암호화된 임시 파일에 보관됩니다.",
    'privacyPointSavedVaultsTitleDesktop': "저장된 볼트 목록",
    'privacyPointSavedVaultsBodyDesktop': "기억하도록 선택한 볼트의 이름, 경로, 잠금 해제 방법은 문서 폴더나 동기화되는 폴더가 아니라 계정의 로컬 애플리케이션 데이터 폴더 내 암호화된 파일에 보관됩니다. 메모리에만 유지하려면 설정에서 '볼트 목록 저장 안 함'을 켜세요. 이전 버전에서는 이 목록을 문서 폴더에 암호화하지 않고 저장했으므로, 해당 폴더가 클라우드에 동기화된다면 그곳의 오래된 containers_v2.json 파일을 삭제하세요.",
    'privacyPointOsLimitsTitleDesktop': "시스템이 여전히 보관할 수 있는 정보",
    'privacyPointOsLimitsBodyDesktop': "내보내거나, 다른 앱에서 열거나, 마운트하거나, 바깥으로 복사한 모든 항목은 VaultExplorer의 보호 범위를 벗어납니다. 받는 앱이 사본을 보관할 수 있으며, 운영체제가 최근 파일 목록, 충돌 또는 메모리 덤프, 설치 흔적을 남길 수 있습니다. 이러한 작업은 꼭 필요한 경우에만 사용하세요.",
    'privacyPointKeystoreTitleDesktop': "비밀 정보는 시스템 자격 증명 저장소에 보관됩니다",
    'privacyPointKeystoreBodyDesktop': "기억한 비밀번호와 키는 VaultExplorer 자체 파일이 아니라 운영체제의 자격 증명 보호 기능(Windows DPAPI 또는 Linux 키링)으로 저장됩니다.",
    'sessionOnlyVaultsTitle': "볼트 목록 저장 안 함",
    'sessionOnlyVaultsSubtitle': "추가하거나 연 볼트를 앱을 닫을 때까지만 유지하며, 이를 식별할 수 있는 어떤 정보도 디스크에 쓰지 않습니다",
    'autoSyncIncludeLabel': "일치하는 항목만 동기화",
    'autoSyncIncludeHelper': "비워 두면 모두 동기화합니다. 한 줄에 패턴 하나: *.pdf는 위치와 관계없이 해당 파일을 선택하고, Photos는 이름이 같은 폴더 안의 모든 항목을 선택하며, Projects/2024는 동기화 루트에서 해당 경로를 선택합니다. 아래의 건너뛰기 목록이 계속 우선합니다.",
    'autoSyncDeleteSourceAfterExportTitle': "내보낸 후 볼트 파일 삭제",
    'autoSyncDeleteSourceAfterExportSubtitle': "볼트 → 폴더 동기화에서만 적용됩니다. 폴더 복사본이 확정되고 SHA-256이 일치하면 볼트 파일을 삭제합니다. 폴더의 복사본은 암호화되지 않습니다.",
    'autoSyncDeleteAfterExportWarningTitle': "볼트에서 파일을 삭제할까요?",
    'autoSyncDeleteAfterExportWarningMessage': "이 옵션을 켜면 이 규칙이 볼트 밖으로 복사한 모든 파일은 폴더의 복사본이 SHA-256으로 검증된 뒤 볼트에서 삭제됩니다. 이후에는 폴더의 복사본만 남으며 VaultExplorer는 이를 암호화하지 않습니다. 볼트 복사본을 삭제해도 되는 경우에만 계속하세요.",
    'autoSyncDeleteUnavailableWhileMoving': "복사 후 원본 파일을 삭제하는 동안에는 사용되지 않습니다.",
    'dropImportCannotDropHere': "여기에는 파일을 놓을 수 없습니다.",
  },
  'pt': {
    'privacyPointNoNetworkBodyDesktop': "O VaultExplorer não possui análise nem telemetria. A reprodução de mídia chega ao reprodutor integrado por uma conexão exclusivamente local neste computador, protegida por um token aleatório.",
    'privacyPointNoDiskLeaksBodyDesktop': "A descriptografia e a recriptografia acontecem na memória. Algumas ações colocam dados legíveis neste computador: exportar, abrir um arquivo em outro app e pré-visualizar um arquivo de dentro de um pacote compactado. As pré-visualizações de arquivos compactados usam uma pasta privada que só a sua conta pode abrir; ela é esvaziada quando você bloqueia o cofre ou fecha o app. Edições grandes em cofres CryFS ficam na memória ou em um arquivo temporário criptografado.",
    'privacyPointSavedVaultsTitleDesktop': "Lista de cofres salvos",
    'privacyPointSavedVaultsBodyDesktop': "Os nomes, caminhos e métodos de desbloqueio dos cofres que você escolhe lembrar ficam em um arquivo criptografado na pasta local de dados de aplicativos da sua conta, e não em Documentos nem em qualquer pasta sincronizada. Ative \"Não salvar a lista de cofres\" nas Configurações para mantê-los apenas na memória. Versões anteriores salvavam essa lista sem criptografia em Documentos; se essa pasta estiver sincronizada na nuvem, exclua o antigo arquivo containers_v2.json de lá.",
    'privacyPointOsLimitsTitleDesktop': "O que o sistema ainda pode manter",
    'privacyPointOsLimitsBodyDesktop': "Tudo o que você exportar, abrir em outro app, montar ou copiar para fora sai da proteção do VaultExplorer: o app de destino pode manter uma cópia, e o sistema operacional pode guardar listas de arquivos recentes, despejos de falha ou de memória e rastros de instalação. Use essas ações apenas para o que precisar.",
    'privacyPointKeystoreTitleDesktop': "Os segredos ficam no armazenamento de credenciais do sistema",
    'privacyPointKeystoreBodyDesktop': "Senhas e chaves memorizadas são armazenadas com a proteção de credenciais do seu sistema operacional (Windows DPAPI ou o chaveiro do Linux), e não nos próprios arquivos do VaultExplorer.",
    'sessionOnlyVaultsTitle': "Não salvar a lista de cofres",
    'sessionOnlyVaultsSubtitle': "Mantém os cofres adicionados ou abertos apenas até você fechar o app; nada que os identifique é gravado em disco",
    'autoSyncIncludeLabel': "Sincronizar apenas os itens correspondentes",
    'autoSyncIncludeHelper': "Deixe vazio para sincronizar tudo. Um padrão por linha: *.pdf escolhe esses arquivos em qualquer lugar; Photos escolhe tudo o que estiver em pastas com esse nome; Projects/2024 escolhe esse caminho a partir da raiz da sincronização. A lista de exclusão abaixo continua tendo prioridade.",
    'autoSyncDeleteSourceAfterExportTitle': "Excluir arquivos do cofre após exportar",
    'autoSyncDeleteSourceAfterExportSubtitle': "Somente de cofre para pasta. Um arquivo do cofre é excluído depois que a cópia na pasta é confirmada e o SHA-256 confere. A cópia na pasta não é criptografada.",
    'autoSyncDeleteAfterExportWarningTitle': "Remover arquivos do cofre?",
    'autoSyncDeleteAfterExportWarningMessage': "Com esta opção ativada, cada arquivo que esta regra copiar para fora do cofre é excluído do cofre depois que a cópia na pasta for verificada por SHA-256. A cópia na pasta passa a ser a única, e o VaultExplorer não a criptografa. Continue somente se quiser remover as cópias do cofre.",
    'autoSyncDeleteUnavailableWhileMoving': "Não usado enquanto os arquivos de origem são excluídos após a cópia.",
    'dropImportCannotDropHere': "Não é possível soltar arquivos aqui.",
  },
  'tr': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer'da analiz veya telemetri yoktur. Medya oynatma, yerleşik oynatıcıya bu bilgisayarda yalnızca yerel çalışan ve rastgele bir belirteçle korunan bir bağlantı üzerinden ulaşır.",
    'privacyPointNoDiskLeaksBodyDesktop': "Şifre çözme ve yeniden şifreleme bellekte gerçekleşir. Birkaç işlem bu bilgisayara okunabilir veri bırakır: dışa aktarma, bir dosyayı başka bir uygulamada açma ve bir arşiv içindeki dosyayı önizleme. Arşiv önizlemeleri yalnızca hesabınızın açabileceği özel bir klasör kullanır; kasayı kilitlediğinizde veya uygulamayı kapattığınızda boşaltılır. CryFS kasalarındaki büyük düzenlemeler bellekte veya şifreli bir geçici dosyada tutulur.",
    'privacyPointSavedVaultsTitleDesktop': "Kayıtlı kasa listesi",
    'privacyPointSavedVaultsBodyDesktop': "Hatırlamayı seçtiğiniz kasaların adları, yolları ve kilit açma yöntemleri Belgeler veya eşitlenen herhangi bir klasörde değil, hesabınızın yerel uygulama verileri klasöründeki şifreli bir dosyada saklanır. Bunları yalnızca bellekte tutmak için Ayarlar'da \"Kasa listesini kaydetme\" seçeneğini açın. Eski sürümler bu listeyi Belgeler içinde şifresiz saklıyordu; o klasör bulutla eşitleniyorsa oradaki eski containers_v2.json dosyasını silin.",
    'privacyPointOsLimitsTitleDesktop': "Sistemin yine de saklayabilecekleri",
    'privacyPointOsLimitsBodyDesktop': "Dışa aktardığınız, başka bir uygulamada açtığınız, bağladığınız veya dışarı kopyaladığınız her şey VaultExplorer korumasının dışına çıkar: alıcı uygulama bir kopyasını saklayabilir ve işletim sisteminiz son kullanılan dosyalar listelerini, çökme veya bellek dökümlerini ve kurulum izlerini tutabilir. Bu işlemleri yalnızca ihtiyacınız olanlar için kullanın.",
    'privacyPointKeystoreTitleDesktop': "Gizli veriler sistem kimlik bilgisi deposunda kalır",
    'privacyPointKeystoreBodyDesktop': "Hatırlanan parolalar ve anahtarlar, VaultExplorer'ın kendi dosyalarında değil, işletim sisteminizin kimlik bilgisi korumasıyla (Windows DPAPI veya Linux anahtarlığı) saklanır.",
    'sessionOnlyVaultsTitle': "Kasa listesini kaydetme",
    'sessionOnlyVaultsSubtitle': "Eklediğiniz veya açtığınız kasaları yalnızca uygulamayı kapatana kadar tutar; onları tanımlayan hiçbir şey diske yazılmaz",
    'autoSyncIncludeLabel': "Yalnızca eşleşen öğeleri eşitle",
    'autoSyncIncludeHelper': "Her şeyi eşitlemek için boş bırakın. Her satıra bir desen: *.pdf bu dosyaları her yerde seçer; Photos bu adı taşıyan klasörlerin içindeki her şeyi seçer; Projects/2024 eşitleme kökünden başlayarak bu yolu seçer. Aşağıdaki atlama listesi yine de önceliklidir.",
    'autoSyncDeleteSourceAfterExportTitle': "Dışa aktarmadan sonra kasa dosyalarını sil",
    'autoSyncDeleteSourceAfterExportSubtitle': "Yalnızca kasadan klasöre. Kasadaki dosya, klasördeki kopya tamamlandıktan ve SHA-256 değeri eşleştikten sonra silinir. Klasördeki kopya şifrelenmez.",
    'autoSyncDeleteAfterExportWarningTitle': "Dosyalar kasadan kaldırılsın mı?",
    'autoSyncDeleteAfterExportWarningMessage': "Bu seçenek açıkken, bu kuralın kasadan dışarı kopyaladığı her dosya, klasördeki kopya SHA-256 ile doğrulandıktan sonra kasadan silinir. Bundan sonra yalnızca klasördeki kopya kalır ve VaultExplorer onu şifrelemez. Yalnızca kasadaki kopyaların kaldırılmasını istiyorsanız devam edin.",
    'autoSyncDeleteUnavailableWhileMoving': "Kaynak dosyalar kopyalandıktan sonra silinirken kullanılmaz.",
    'dropImportCannotDropHere': "Dosyalar buraya bırakılamaz.",
  },
  'uk': {
    'privacyPointNoNetworkBodyDesktop': "У VaultExplorer немає аналітики чи телеметрії. Відтворення медіа надходить до вбудованого програвача через суто локальне з'єднання на цьому комп'ютері, захищене випадковим токеном.",
    'privacyPointNoDiskLeaksBodyDesktop': "Розшифрування та повторне шифрування відбуваються в пам'яті. Лише кілька дій залишають читабельні дані на цьому комп'ютері: експорт, відкриття файлу в іншому застосунку та попередній перегляд файлу з архіву. Для попереднього перегляду архівів використовується приватна папка, яку може відкрити лише ваш обліковий запис; вона очищається, коли ви блокуєте сховище або закриваєте застосунок. Великі зміни у сховищах CryFS утримуються в пам'яті або в зашифрованому тимчасовому файлі.",
    'privacyPointSavedVaultsTitleDesktop': "Список збережених сховищ",
    'privacyPointSavedVaultsBodyDesktop': "Назви, шляхи та способи розблокування сховищ, які ви вирішили запам'ятати, зберігаються в зашифрованому файлі в локальній папці даних застосунків вашого облікового запису, а не в Документах чи будь-якій синхронізованій папці. Увімкніть «Не зберігати список сховищ» у Налаштуваннях, щоб тримати їх лише в пам'яті. Старіші версії зберігали цей список незашифрованим у Документах; якщо ця папка синхронізується з хмарою, видаліть звідти старий файл containers_v2.json.",
    'privacyPointOsLimitsTitleDesktop': "Що система все ж може зберігати",
    'privacyPointOsLimitsBodyDesktop': "Усе, що ви експортуєте, відкриваєте в іншому застосунку, монтуєте або копіюєте назовні, виходить з-під захисту VaultExplorer: застосунок-отримувач може зберегти копію, а ваша операційна система може зберігати списки недавніх файлів, дампи збоїв або пам'яті та сліди встановлення. Користуйтеся цими діями лише тоді, коли це справді потрібно.",
    'privacyPointKeystoreTitleDesktop': "Секрети залишаються в системному сховищі облікових даних",
    'privacyPointKeystoreBodyDesktop': "Запам'ятані паролі й ключі зберігаються за допомогою засобів захисту облікових даних вашої операційної системи (Windows DPAPI або зв'язки ключів Linux), а не у власних файлах VaultExplorer.",
    'sessionOnlyVaultsTitle': "Не зберігати список сховищ",
    'sessionOnlyVaultsSubtitle': "Зберігати додані або відкриті сховища лише до закриття застосунку; на диск не записується нічого, що могло б їх ідентифікувати",
    'autoSyncIncludeLabel': "Синхронізувати лише відповідні елементи",
    'autoSyncIncludeHelper': "Залиште порожнім, щоб синхронізувати все. Один шаблон на рядок: *.pdf вибирає такі файли будь-де; Photos вибирає все всередині папок із такою назвою; Projects/2024 вибирає цей шлях від кореня синхронізації. Список пропуску нижче все одно має пріоритет.",
    'autoSyncDeleteSourceAfterExportTitle': "Видаляти файли зі сховища після експорту",
    'autoSyncDeleteSourceAfterExportSubtitle': "Лише для сховище → папка. Файл у сховищі видаляється після фіксації копії в папці та збігу SHA-256. Копія в папці не зашифрована.",
    'autoSyncDeleteAfterExportWarningTitle': "Видалити файли зі сховища?",
    'autoSyncDeleteAfterExportWarningMessage': "Якщо ввімкнено, кожен файл, який це правило копіює зі сховища, видаляється зі сховища після перевірки копії в папці за SHA-256. Тоді копія в папці залишається єдиною, і VaultExplorer її не шифрує. Продовжуйте, лише якщо хочете видалити копії зі сховища.",
    'autoSyncDeleteUnavailableWhileMoving': "Не використовується, поки вихідні файли видаляються після копіювання.",
    'dropImportCannotDropHere': "Сюди не можна перетягувати файли.",
  },
  'zh': {
    'privacyPointNoNetworkBodyDesktop': "VaultExplorer 没有分析或遥测功能。媒体播放通过此计算机上的仅本地连接传输到内置播放器，并由随机令牌保护。",
    'privacyPointNoDiskLeaksBodyDesktop': "解密和重新加密都在内存中进行。只有少数操作会在此计算机上留下可读数据：导出、在其他应用中打开文件，以及从压缩包内预览文件。压缩包预览使用只有您的账户才能打开的私有文件夹；当您锁定保险库或关闭应用时，该文件夹会被清空。对 CryFS 保险库的大规模编辑会保存在内存中或加密的临时文件中。",
    'privacyPointSavedVaultsTitleDesktop': "已保存的保险库列表",
    'privacyPointSavedVaultsBodyDesktop': "您选择记住的保险库名称、路径和解锁方式保存在您账户本地应用数据文件夹中的加密文件里，而不是在“文档”或任何同步文件夹中。在设置中开启“不保存保险库列表”即可仅在内存中保留它们。旧版本曾将该列表未加密地存储在“文档”中；如果该文件夹会同步到云端，请删除其中的旧 containers_v2.json 文件。",
    'privacyPointOsLimitsTitleDesktop': "系统仍可能保留的内容",
    'privacyPointOsLimitsBodyDesktop': "您导出、在其他应用中打开、挂载或复制到外部的任何内容都会脱离 VaultExplorer 的保护：接收应用可能会保留副本，您的操作系统也可能会保留最近文件列表、崩溃或内存转储以及安装痕迹。仅在确实需要时使用这些操作。",
    'privacyPointKeystoreTitleDesktop': "密钥和凭据保留在系统凭据存储中",
    'privacyPointKeystoreBodyDesktop': "记住的密码和密钥通过操作系统的凭据保护机制（Windows DPAPI 或 Linux 密钥环）存储，而不是保存在 VaultExplorer 自己的文件中。",
    'sessionOnlyVaultsTitle': "不保存保险库列表",
    'sessionOnlyVaultsSubtitle': "仅在关闭应用前保留您添加或打开的保险库；不会将任何可识别它们的信息写入磁盘",
    'autoSyncIncludeLabel': "仅同步匹配的项目",
    'autoSyncIncludeHelper': "留空则同步所有内容。每行一个规则：*.pdf 选取任意位置的这类文件；Photos 选取任何同名文件夹内的所有内容；Projects/2024 选取同步根目录下的该路径。下方的跳过列表仍然优先。",
    'autoSyncDeleteSourceAfterExportTitle': "导出后删除保险库文件",
    'autoSyncDeleteSourceAfterExportSubtitle': "仅适用于保险库到文件夹。文件夹副本提交且SHA-256匹配后，才会删除保险库文件。文件夹中的副本不会加密。",
    'autoSyncDeleteAfterExportWarningTitle': "要从保险库中删除文件吗？",
    'autoSyncDeleteAfterExportWarningMessage': "启用后，此规则复制到保险库之外的每个文件，在文件夹中的副本通过SHA-256验证后，都会从保险库中删除。此后只剩文件夹中的副本，且VaultExplorer不会对其加密。仅在确定要删除保险库副本时再继续。",
    'autoSyncDeleteUnavailableWhileMoving': "在复制后删除源文件期间不使用。",
    'dropImportCannotDropHere': "无法将文件拖放到此处。",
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