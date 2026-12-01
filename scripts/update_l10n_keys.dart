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
  'quickCaptureSaveTargetTitle': "Where should this be saved?",
  '@quickCaptureSaveTargetTitle': {
    'description': "Heading of the sheet shown after a Quick Capture, offering where to save it",
  },
  'quickCaptureSaveTargetVaultTitle': "Vault",
  '@quickCaptureSaveTargetVaultTitle': {
    'description': "Save-target option: save into a vault (the existing flow, needs unlocking)",
  },
  'quickCaptureSaveTargetVaultSubtitle': "Unlock a vault and save into it.",
  '@quickCaptureSaveTargetVaultSubtitle': {
    'description': "Subtitle of the vault save-target option",
  },
  'quickCaptureSaveTargetAppStorageTitle': "App storage",
  '@quickCaptureSaveTargetAppStorageTitle': {
    'description': "Save-target option: keep the capture encrypted in the app's private storage",
  },
  'quickCaptureSaveTargetAppStorageSubtitle': "No unlock needed. Stays encrypted inside the app until you move it to a vault.",
  '@quickCaptureSaveTargetAppStorageSubtitle': {
    'description': "Subtitle of the app-storage save-target option; explains it needs no unlock and stays encrypted",
  },
  'quickCaptureSaveTargetDeviceTitle': "Device folder",
  '@quickCaptureSaveTargetDeviceTitle': {
    'description': "Save-target option and settings row: a folder on the device (plain files)",
  },
  'quickCaptureSaveTargetDeviceSubtitle': "Saved as a normal, unencrypted file in {folder}. Other apps and anyone holding the phone can see it.",
  '@quickCaptureSaveTargetDeviceSubtitle': {
    'description': "Subtitle of the device-folder save-target option; warns the file is not encrypted. {folder} is the folder's display name",
    'placeholders': {'folder': {'type': 'String'}},
  },
  'quickCaptureSaveTargetDeviceUnusable': "The chosen folder can't be used any more. Choose it again in Quick Capture settings.",
  '@quickCaptureSaveTargetDeviceUnusable': {
    'description': "Shown when the chosen device folder was deleted or its access was revoked",
  },
  'quickCaptureSavedToAppStorageToast': "Saved to app storage. Move it to a vault when you have time.",
  '@quickCaptureSavedToAppStorageToast': {
    'description': "Toast after a Quick Capture was saved to the encrypted app-storage inbox",
  },
  'quickCaptureSavedToDeviceToast': "Saved to {folder}",
  '@quickCaptureSavedToDeviceToast': {
    'description': "Toast after a Quick Capture was saved to the device folder. {folder} is the folder's display name",
    'placeholders': {'folder': {'type': 'String'}},
  },
  'quickCaptureSaveWithoutUnlockSection': "Save without unlocking",
  '@quickCaptureSaveWithoutUnlockSection': {
    'description': "Section header in Quick Capture settings for the save targets that need no vault unlock",
  },
  'quickCaptureInboxToggleTitle': "Offer app storage",
  '@quickCaptureInboxToggleTitle': {
    'description': "Switch title: offer the encrypted app-storage option when saving a Quick Capture",
  },
  'quickCaptureInboxToggleSubtitle': "Keep captures encrypted inside the app until you have time to move them to a vault. Nothing is asked of you when you save.",
  '@quickCaptureInboxToggleSubtitle': {
    'description': "Switch subtitle for the app-storage option",
  },
  'quickCaptureDeviceToggleTitle': "Offer a device folder",
  '@quickCaptureDeviceToggleTitle': {
    'description': "Switch title: offer the plain device-folder option when saving a Quick Capture",
  },
  'quickCaptureDeviceToggleSubtitle': "Saves unencrypted files that other apps can see. Only for captures you are fine leaving unprotected.",
  '@quickCaptureDeviceToggleSubtitle': {
    'description': "Switch subtitle for the device-folder option; warns the files are not encrypted",
  },
  'quickCaptureDeviceFolderNotChosen': "No folder chosen",
  '@quickCaptureDeviceFolderNotChosen': {
    'description': "Settings row subtitle when no device folder has been picked yet",
  },
  'quickCaptureDeviceFolderUnusable': "Unavailable. Choose the folder again.",
  '@quickCaptureDeviceFolderUnusable': {
    'description': "Settings row subtitle when the picked device folder can no longer be written to",
  },
  'quickCaptureInboxEntryTitle': "Waiting captures",
  '@quickCaptureInboxEntryTitle': {
    'description': "Settings row title and screen title for Quick Captures saved to app storage that wait to be moved into a vault",
  },
  'quickCaptureInboxEntryEmpty': "Nothing is waiting",
  '@quickCaptureInboxEntryEmpty': {
    'description': "Settings row subtitle when no capture is waiting in the inbox",
  },
  'quickCaptureInboxEntryCount': "Waiting to move to a vault: {count}",
  '@quickCaptureInboxEntryCount': {
    'description': "Settings row subtitle with the number of captures waiting in the inbox. {count} is a number",
    'placeholders': {'count': {'type': 'int'}},
  },
  'captureInboxIntro': "These were saved without unlocking a vault. They stay encrypted inside the app until you move them to a vault.",
  '@captureInboxIntro': {
    'description': "Explanation at the top of the waiting-captures screen",
  },
  'captureInboxEmpty': "No captures are waiting.",
  '@captureInboxEmpty': {
    'description': "Empty state of the waiting-captures screen",
  },
  'captureInboxMoveAll': "Move all to a vault",
  '@captureInboxMoveAll': {
    'description': "Button on the waiting-captures screen: move every waiting capture into a vault",
  },
  'captureInboxMoveOne': "Move to a vault",
  '@captureInboxMoveOne': {
    'description': "Menu action on one waiting capture: move it into a vault",
  },
  'captureInboxPhoto': "Photo",
  '@captureInboxPhoto': {
    'description': "Title of a waiting capture that is a photo",
  },
  'captureInboxVideo': "Video",
  '@captureInboxVideo': {
    'description': "Title of a waiting capture that is a video",
  },
  'captureInboxUnreadableTitle': "Can't be opened",
  '@captureInboxUnreadableTitle': {
    'description': "Title of a waiting capture whose key is gone",
  },
  'captureInboxUnreadableHint': "Its key is gone, so it can only be deleted.",
  '@captureInboxUnreadableHint': {
    'description': "Explains that a waiting capture whose key is gone can only be deleted",
  },
  'captureInboxDeleteTitle': "Delete this capture?",
  '@captureInboxDeleteTitle': {
    'description': "Confirmation dialog title for deleting one waiting capture",
  },
  'captureInboxDeleteBody': "It will be wiped permanently. This can't be undone.",
  '@captureInboxDeleteBody': {
    'description': "Confirmation dialog text for deleting one waiting capture",
  },
  'captureInboxMovedToast': "Moved to {vault}",
  '@captureInboxMovedToast': {
    'description': "Toast after waiting captures were moved into a vault. {vault} is the vault's display name",
    'placeholders': {'vault': {'type': 'String'}},
  },
  'captureInboxMoveFailed': "Could not move every capture. The ones left are still here.",
  '@captureInboxMoveFailed': {
    'description': "Error shown when some waiting captures could not be moved; those that failed are kept",
  },
  'quickCaptureDefaultTargetTitle': "When saving",
  '@quickCaptureDefaultTargetTitle': {
    'description': "Settings row title and dialog title: what the Save button of a Quick Capture does without asking",
  },
  'quickCaptureDefaultTargetAskTitle': "Ask each time",
  '@quickCaptureDefaultTargetAskTitle': {
    'description': "Option: show the save-target sheet every time",
  },
  'quickCaptureDefaultTargetLastTitle': "Same as last time",
  '@quickCaptureDefaultTargetLastTitle': {
    'description': "Option: reuse the save target picked the last time",
  },
  'quickCaptureDefaultTargetHint': "Press and hold the ✓ button to choose a different place for just one capture.",
  '@quickCaptureDefaultTargetHint': {
    'description': "Hint under the default save-target setting; the button is the check-mark confirm button in the review screen",
  },
  'quickCaptureStashToggleTitle': "Save to app storage right after each shot",
  '@quickCaptureStashToggleTitle': {
    'description': "Switch title: seal every photo and finished video into app storage right after capture, skipping the review",
  },
  'quickCaptureStashToggleSubtitle': "No review and no questions: each photo or finished video is sealed into app storage at once, so you can keep shooting. Undo right after a shot, or delete it later under Waiting captures. Needs app storage turned on.",
  '@quickCaptureStashToggleSubtitle': {
    'description': "Switch subtitle explaining capture-and-stash, undo, and that it needs app storage enabled",
  },
  'quickCaptureStashSavedToast': "Saved to app storage",
  '@quickCaptureStashSavedToast': {
    'description': "Short confirmation after a capture was stashed in app storage right after the shot; shown with an Undo action",
  },
};

/// Add translations for each supported language here.
/// If a translation for a key is omitted, it falls back to the English value.
const Map<String, Map<String, String>> localizedValues = {
  'ar': {
    'quickCaptureSaveTargetTitle': "أين تريد حفظ هذا؟",
    'quickCaptureSaveTargetVaultTitle': "الخزنة",
    'quickCaptureSaveTargetVaultSubtitle': "افتح قفل خزنة واحفظ فيها.",
    'quickCaptureSaveTargetAppStorageTitle': "مساحة التطبيق",
    'quickCaptureSaveTargetAppStorageSubtitle': "لا حاجة لفتح القفل. يبقى مشفّرًا داخل التطبيق إلى أن تنقله إلى خزنة.",
    'quickCaptureSaveTargetDeviceTitle': "مجلد على الجهاز",
    'quickCaptureSaveTargetDeviceSubtitle': "يُحفظ كملف عادي غير مشفّر في {folder}. يمكن للتطبيقات الأخرى ولأي شخص يحمل الهاتف رؤيته.",
    'quickCaptureSaveTargetDeviceUnusable': "لم يعد بالإمكان استخدام المجلد المختار. اخترْه مجددًا من إعدادات التقاط سريع.",
    'quickCaptureSavedToAppStorageToast': "تم الحفظ في مساحة التطبيق. انقله إلى خزنة عندما يتسع وقتك.",
    'quickCaptureSavedToDeviceToast': "تم الحفظ في {folder}",
    'quickCaptureSaveWithoutUnlockSection': "الحفظ دون فتح القفل",
    'quickCaptureInboxToggleTitle': "عرض مساحة التطبيق",
    'quickCaptureInboxToggleSubtitle': "أبقِ اللقطات مشفّرة داخل التطبيق إلى أن يتسع وقتك لنقلها إلى خزنة. لا يُطلب منك شيء عند الحفظ.",
    'quickCaptureDeviceToggleTitle': "عرض مجلد على الجهاز",
    'quickCaptureDeviceToggleSubtitle': "يحفظ ملفات غير مشفّرة يمكن للتطبيقات الأخرى رؤيتها. للقطات التي لا يضيرك تركها دون حماية فقط.",
    'quickCaptureDeviceFolderNotChosen': "لم يتم اختيار مجلد",
    'quickCaptureDeviceFolderUnusable': "غير متاح. اختر المجلد مجددًا.",
    'quickCaptureInboxEntryTitle': "اللقطات المنتظرة",
    'quickCaptureInboxEntryEmpty': "لا شيء في الانتظار",
    'quickCaptureInboxEntryCount': "بانتظار النقل إلى خزنة: {count}",
    'captureInboxIntro': "حُفظت هذه دون فتح قفل خزنة. تبقى مشفّرة داخل التطبيق إلى أن تنقلها إلى خزنة.",
    'captureInboxEmpty': "لا توجد لقطات منتظرة.",
    'captureInboxMoveAll': "نقل الكل إلى خزنة",
    'captureInboxMoveOne': "نقل إلى خزنة",
    'captureInboxPhoto': "صورة",
    'captureInboxVideo': "فيديو",
    'captureInboxUnreadableTitle': "تعذّر فتحها",
    'captureInboxUnreadableHint': "مفتاحها لم يعد موجودًا، لذا لا يمكن سوى حذفها.",
    'captureInboxDeleteTitle': "حذف هذه اللقطة؟",
    'captureInboxDeleteBody': "ستُمحى نهائيًا. لا يمكن التراجع عن ذلك.",
    'captureInboxMovedToast': "تم النقل إلى {vault}",
    'captureInboxMoveFailed': "تعذّر نقل كل اللقطات. ما تبقّى لا يزال هنا.",
    'quickCaptureDefaultTargetTitle': "عند الحفظ",
    'quickCaptureDefaultTargetAskTitle': "اسأل في كل مرة",
    'quickCaptureDefaultTargetLastTitle': "مثل المرة السابقة",
    'quickCaptureDefaultTargetHint': "اضغط مطولًا على زر ✓ لاختيار مكان مختلف للقطة واحدة فقط.",
    'quickCaptureStashToggleTitle': "الحفظ في مساحة التطبيق فور كل لقطة",
    'quickCaptureStashToggleSubtitle': "بلا مراجعة وبلا أسئلة: تُحفظ كل صورة أو فيديو منتهٍ في مساحة التطبيق مشفّرةً فورًا، فيمكنك مواصلة التصوير. تراجع بعد اللقطة مباشرة، أو احذفها لاحقًا من اللقطات المنتظرة. يتطلب تفعيل مساحة التطبيق.",
    'quickCaptureStashSavedToast': "تم الحفظ في مساحة التطبيق",
  },
  'de': {
    'quickCaptureSaveTargetTitle': "Wo soll das gespeichert werden?",
    'quickCaptureSaveTargetVaultTitle': "Tresor",
    'quickCaptureSaveTargetVaultSubtitle': "Einen Tresor entsperren und darin speichern.",
    'quickCaptureSaveTargetAppStorageTitle': "App-Speicher",
    'quickCaptureSaveTargetAppStorageSubtitle': "Kein Entsperren nötig. Bleibt in der App verschlüsselt, bis Sie es in einen Tresor verschieben.",
    'quickCaptureSaveTargetDeviceTitle': "Gerätenordner",
    'quickCaptureSaveTargetDeviceSubtitle': "Wird als normale, unverschlüsselte Datei in {folder} gespeichert. Andere Apps und jeder, der das Telefon in der Hand hat, können sie sehen.",
    'quickCaptureSaveTargetDeviceUnusable': "Der gewählte Ordner kann nicht mehr verwendet werden. Wählen Sie ihn in den Einstellungen für Schnellaufnahme erneut aus.",
    'quickCaptureSavedToAppStorageToast': "Im App-Speicher gespeichert. Verschieben Sie es in einen Tresor, wenn Sie Zeit haben.",
    'quickCaptureSavedToDeviceToast': "Gespeichert in {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Speichern ohne Entsperren",
    'quickCaptureInboxToggleTitle': "App-Speicher anbieten",
    'quickCaptureInboxToggleSubtitle': "Aufnahmen in der App verschlüsselt aufbewahren, bis Sie Zeit haben, sie in einen Tresor zu verschieben. Beim Speichern wird nichts von Ihnen verlangt.",
    'quickCaptureDeviceToggleTitle': "Gerätenordner anbieten",
    'quickCaptureDeviceToggleSubtitle': "Speichert unverschlüsselte Dateien, die andere Apps sehen können. Nur für Aufnahmen, die Sie ungeschützt lassen können.",
    'quickCaptureDeviceFolderNotChosen': "Kein Ordner gewählt",
    'quickCaptureDeviceFolderUnusable': "Nicht verfügbar. Wählen Sie den Ordner erneut aus.",
    'quickCaptureInboxEntryTitle': "Wartende Aufnahmen",
    'quickCaptureInboxEntryEmpty': "Nichts wartet",
    'quickCaptureInboxEntryCount': "Warten auf Verschieben in einen Tresor: {count}",
    'captureInboxIntro': "Diese wurden gespeichert, ohne einen Tresor zu entsperren. Sie bleiben in der App verschlüsselt, bis Sie sie in einen Tresor verschieben.",
    'captureInboxEmpty': "Es warten keine Aufnahmen.",
    'captureInboxMoveAll': "Alle in einen Tresor verschieben",
    'captureInboxMoveOne': "In einen Tresor verschieben",
    'captureInboxPhoto': "Foto",
    'captureInboxVideo': "Video",
    'captureInboxUnreadableTitle': "Kann nicht geöffnet werden",
    'captureInboxUnreadableHint': "Der Schlüssel ist nicht mehr vorhanden, daher kann sie nur gelöscht werden.",
    'captureInboxDeleteTitle': "Diese Aufnahme löschen?",
    'captureInboxDeleteBody': "Sie wird endgültig gelöscht. Das lässt sich nicht rückgängig machen.",
    'captureInboxMovedToast': "Verschoben nach {vault}",
    'captureInboxMoveFailed': "Nicht alle Aufnahmen konnten verschoben werden. Die übrigen sind noch hier.",
    'quickCaptureDefaultTargetTitle': "Beim Speichern",
    'quickCaptureDefaultTargetAskTitle': "Jedes Mal fragen",
    'quickCaptureDefaultTargetLastTitle': "Wie beim letzten Mal",
    'quickCaptureDefaultTargetHint': "Halten Sie die ✓-Taste gedrückt, um nur für eine Aufnahme einen anderen Ort zu wählen.",
    'quickCaptureStashToggleTitle': "Nach jeder Aufnahme sofort im App-Speicher sichern",
    'quickCaptureStashToggleSubtitle': "Ohne Vorschau und ohne Rückfragen: Jedes Foto und jedes fertige Video wird sofort verschlüsselt im App-Speicher abgelegt, sodass Sie weiter aufnehmen können. Direkt danach rückgängig machen oder später unter Wartende Aufnahmen löschen. Erfordert den App-Speicher.",
    'quickCaptureStashSavedToast': "Im App-Speicher gespeichert",
  },
  'es': {
    'quickCaptureSaveTargetTitle': "¿Dónde desea guardarlo?",
    'quickCaptureSaveTargetVaultTitle': "Bóveda",
    'quickCaptureSaveTargetVaultSubtitle': "Desbloquee una bóveda y guarde en ella.",
    'quickCaptureSaveTargetAppStorageTitle': "Almacenamiento de la app",
    'quickCaptureSaveTargetAppStorageSubtitle': "No requiere desbloqueo. Permanece cifrado dentro de la app hasta que lo mueva a una bóveda.",
    'quickCaptureSaveTargetDeviceTitle': "Carpeta del dispositivo",
    'quickCaptureSaveTargetDeviceSubtitle': "Se guarda como un archivo normal sin cifrar en {folder}. Otras apps y cualquiera que tenga el teléfono pueden verlo.",
    'quickCaptureSaveTargetDeviceUnusable': "La carpeta elegida ya no se puede usar. Vuelva a elegirla en los ajustes de Captura rápida.",
    'quickCaptureSavedToAppStorageToast': "Guardado en el almacenamiento de la app. Muévalo a una bóveda cuando tenga tiempo.",
    'quickCaptureSavedToDeviceToast': "Guardado en {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Guardar sin desbloquear",
    'quickCaptureInboxToggleTitle': "Ofrecer almacenamiento de la app",
    'quickCaptureInboxToggleSubtitle': "Mantiene las capturas cifradas dentro de la app hasta que tenga tiempo de moverlas a una bóveda. Al guardar no se le pide nada.",
    'quickCaptureDeviceToggleTitle': "Ofrecer una carpeta del dispositivo",
    'quickCaptureDeviceToggleSubtitle': "Guarda archivos sin cifrar que otras apps pueden ver. Solo para capturas que no le importe dejar sin protección.",
    'quickCaptureDeviceFolderNotChosen': "Ninguna carpeta elegida",
    'quickCaptureDeviceFolderUnusable': "No disponible. Vuelva a elegir la carpeta.",
    'quickCaptureInboxEntryTitle': "Capturas en espera",
    'quickCaptureInboxEntryEmpty': "No hay nada en espera",
    'quickCaptureInboxEntryCount': "Pendientes de mover a una bóveda: {count}",
    'captureInboxIntro': "Se guardaron sin desbloquear una bóveda. Permanecen cifradas dentro de la app hasta que las mueva a una bóveda.",
    'captureInboxEmpty': "No hay capturas en espera.",
    'captureInboxMoveAll': "Mover todo a una bóveda",
    'captureInboxMoveOne': "Mover a una bóveda",
    'captureInboxPhoto': "Foto",
    'captureInboxVideo': "Vídeo",
    'captureInboxUnreadableTitle': "No se puede abrir",
    'captureInboxUnreadableHint': "Su clave ya no existe, así que solo se puede eliminar.",
    'captureInboxDeleteTitle': "¿Eliminar esta captura?",
    'captureInboxDeleteBody': "Se borrará de forma permanente. No se puede deshacer.",
    'captureInboxMovedToast': "Movido a {vault}",
    'captureInboxMoveFailed': "No se pudieron mover todas las capturas. Las restantes siguen aquí.",
    'quickCaptureDefaultTargetTitle': "Al guardar",
    'quickCaptureDefaultTargetAskTitle': "Preguntar cada vez",
    'quickCaptureDefaultTargetLastTitle': "Igual que la última vez",
    'quickCaptureDefaultTargetHint': "Mantenga pulsado el botón ✓ para elegir otro lugar solo para una captura.",
    'quickCaptureStashToggleTitle': "Guardar en el almacenamiento de la app justo después de cada toma",
    'quickCaptureStashToggleSubtitle': "Sin revisión y sin preguntas: cada foto o vídeo terminado se guarda cifrado en el almacenamiento de la app al instante, para que pueda seguir disparando. Deshaga justo después de la toma o elimínela más tarde en Capturas en espera. Requiere el almacenamiento de la app.",
    'quickCaptureStashSavedToast': "Guardado en el almacenamiento de la app",
  },
  'fr': {
    'quickCaptureSaveTargetTitle': "Où enregistrer ceci ?",
    'quickCaptureSaveTargetVaultTitle': "Coffre",
    'quickCaptureSaveTargetVaultSubtitle': "Déverrouillez un coffre et enregistrez-y.",
    'quickCaptureSaveTargetAppStorageTitle': "Stockage de l'application",
    'quickCaptureSaveTargetAppStorageSubtitle': "Aucun déverrouillage requis. Reste chiffré dans l'application jusqu'à ce que vous le déplaciez vers un coffre.",
    'quickCaptureSaveTargetDeviceTitle': "Dossier de l'appareil",
    'quickCaptureSaveTargetDeviceSubtitle': "Enregistré comme un fichier normal, non chiffré, dans {folder}. Les autres applications et toute personne qui tient le téléphone peuvent le voir.",
    'quickCaptureSaveTargetDeviceUnusable': "Le dossier choisi n'est plus utilisable. Choisissez-le à nouveau dans les réglages de Capture rapide.",
    'quickCaptureSavedToAppStorageToast': "Enregistré dans le stockage de l'application. Déplacez-le vers un coffre quand vous aurez le temps.",
    'quickCaptureSavedToDeviceToast': "Enregistré dans {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Enregistrer sans déverrouiller",
    'quickCaptureInboxToggleTitle': "Proposer le stockage de l'application",
    'quickCaptureInboxToggleSubtitle': "Garde les captures chiffrées dans l'application jusqu'à ce que vous ayez le temps de les déplacer vers un coffre. Rien ne vous est demandé à l'enregistrement.",
    'quickCaptureDeviceToggleTitle': "Proposer un dossier de l'appareil",
    'quickCaptureDeviceToggleSubtitle': "Enregistre des fichiers non chiffrés que d'autres applications peuvent voir. Uniquement pour des captures que vous pouvez laisser sans protection.",
    'quickCaptureDeviceFolderNotChosen': "Aucun dossier choisi",
    'quickCaptureDeviceFolderUnusable': "Indisponible. Choisissez à nouveau le dossier.",
    'quickCaptureInboxEntryTitle': "Captures en attente",
    'quickCaptureInboxEntryEmpty': "Rien en attente",
    'quickCaptureInboxEntryCount': "En attente de déplacement vers un coffre : {count}",
    'captureInboxIntro': "Elles ont été enregistrées sans déverrouiller de coffre. Elles restent chiffrées dans l'application jusqu'à ce que vous les déplaciez vers un coffre.",
    'captureInboxEmpty': "Aucune capture en attente.",
    'captureInboxMoveAll': "Tout déplacer vers un coffre",
    'captureInboxMoveOne': "Déplacer vers un coffre",
    'captureInboxPhoto': "Photo",
    'captureInboxVideo': "Vidéo",
    'captureInboxUnreadableTitle': "Impossible à ouvrir",
    'captureInboxUnreadableHint': "Sa clé a disparu, elle ne peut donc qu'être supprimée.",
    'captureInboxDeleteTitle': "Supprimer cette capture ?",
    'captureInboxDeleteBody': "Elle sera effacée définitivement. Cette action est irréversible.",
    'captureInboxMovedToast': "Déplacé vers {vault}",
    'captureInboxMoveFailed': "Impossible de déplacer toutes les captures. Celles restantes sont toujours ici.",
    'quickCaptureDefaultTargetTitle': "À l'enregistrement",
    'quickCaptureDefaultTargetAskTitle': "Demander à chaque fois",
    'quickCaptureDefaultTargetLastTitle': "Comme la dernière fois",
    'quickCaptureDefaultTargetHint': "Maintenez le bouton ✓ pour choisir un autre emplacement pour une seule capture.",
    'quickCaptureStashToggleTitle': "Enregistrer dans le stockage de l'application juste après chaque prise",
    'quickCaptureStashToggleSubtitle': "Sans aperçu ni question : chaque photo ou vidéo terminée est chiffrée et placée aussitôt dans le stockage de l'application, ce qui vous permet de continuer à filmer. Annulez juste après la prise, ou supprimez-la plus tard dans Captures en attente. Nécessite le stockage de l'application.",
    'quickCaptureStashSavedToast': "Enregistré dans le stockage de l'application",
  },
  'it': {
    'quickCaptureSaveTargetTitle': "Dove vuoi salvarlo?",
    'quickCaptureSaveTargetVaultTitle': "Vault",
    'quickCaptureSaveTargetVaultSubtitle': "Sblocca un vault e salva al suo interno.",
    'quickCaptureSaveTargetAppStorageTitle': "Archivio dell'app",
    'quickCaptureSaveTargetAppStorageSubtitle': "Nessuno sblocco necessario. Resta cifrato nell'app finché non lo sposti in un vault.",
    'quickCaptureSaveTargetDeviceTitle': "Cartella del dispositivo",
    'quickCaptureSaveTargetDeviceSubtitle': "Salvato come normale file non cifrato in {folder}. Le altre app e chiunque abbia il telefono in mano possono vederlo.",
    'quickCaptureSaveTargetDeviceUnusable': "La cartella scelta non è più utilizzabile. Sceglila di nuovo nelle impostazioni di Cattura rapida.",
    'quickCaptureSavedToAppStorageToast': "Salvato nell'archivio dell'app. Spostalo in un vault quando hai tempo.",
    'quickCaptureSavedToDeviceToast': "Salvato in {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Salva senza sbloccare",
    'quickCaptureInboxToggleTitle': "Offri l'archivio dell'app",
    'quickCaptureInboxToggleSubtitle': "Mantiene le catture cifrate nell'app finché non hai tempo di spostarle in un vault. Al salvataggio non ti viene chiesto nulla.",
    'quickCaptureDeviceToggleTitle': "Offri una cartella del dispositivo",
    'quickCaptureDeviceToggleSubtitle': "Salva file non cifrati che altre app possono vedere. Solo per catture che puoi lasciare senza protezione.",
    'quickCaptureDeviceFolderNotChosen': "Nessuna cartella scelta",
    'quickCaptureDeviceFolderUnusable': "Non disponibile. Scegli di nuovo la cartella.",
    'quickCaptureInboxEntryTitle': "Catture in attesa",
    'quickCaptureInboxEntryEmpty': "Niente in attesa",
    'quickCaptureInboxEntryCount': "In attesa di essere spostate in un vault: {count}",
    'captureInboxIntro': "Sono state salvate senza sbloccare un vault. Restano cifrate nell'app finché non le sposti in un vault.",
    'captureInboxEmpty': "Nessuna cattura in attesa.",
    'captureInboxMoveAll': "Sposta tutto in un vault",
    'captureInboxMoveOne': "Sposta in un vault",
    'captureInboxPhoto': "Foto",
    'captureInboxVideo': "Video",
    'captureInboxUnreadableTitle': "Impossibile aprirla",
    'captureInboxUnreadableHint': "La sua chiave non esiste più, quindi può solo essere eliminata.",
    'captureInboxDeleteTitle': "Eliminare questa cattura?",
    'captureInboxDeleteBody': "Verrà cancellata definitivamente. L'operazione non può essere annullata.",
    'captureInboxMovedToast': "Spostato in {vault}",
    'captureInboxMoveFailed': "Impossibile spostare tutte le catture. Quelle rimaste sono ancora qui.",
    'quickCaptureDefaultTargetTitle': "Al salvataggio",
    'quickCaptureDefaultTargetAskTitle': "Chiedi ogni volta",
    'quickCaptureDefaultTargetLastTitle': "Come l'ultima volta",
    'quickCaptureDefaultTargetHint': "Tieni premuto il pulsante ✓ per scegliere un altro posto solo per una cattura.",
    'quickCaptureStashToggleTitle': "Salva nell'archivio dell'app subito dopo ogni scatto",
    'quickCaptureStashToggleSubtitle': "Senza anteprima e senza domande: ogni foto o video concluso viene subito cifrato e salvato nell'archivio dell'app, così puoi continuare a scattare. Annulla subito dopo lo scatto, oppure eliminalo più tardi da Catture in attesa. Richiede l'archivio dell'app.",
    'quickCaptureStashSavedToast': "Salvato nell'archivio dell'app",
  },
  'ja': {
    'quickCaptureSaveTargetTitle': "どこに保存しますか？",
    'quickCaptureSaveTargetVaultTitle': "保管庫",
    'quickCaptureSaveTargetVaultSubtitle': "保管庫のロックを解除して、その中に保存します。",
    'quickCaptureSaveTargetAppStorageTitle': "アプリ内ストレージ",
    'quickCaptureSaveTargetAppStorageSubtitle': "ロック解除は不要です。保管庫に移動するまで、アプリ内で暗号化されたまま保持されます。",
    'quickCaptureSaveTargetDeviceTitle': "端末のフォルダ",
    'quickCaptureSaveTargetDeviceSubtitle': "{folder} に、暗号化されていない通常のファイルとして保存されます。他のアプリや、端末を手にした人なら誰でも見られます。",
    'quickCaptureSaveTargetDeviceUnusable': "選択したフォルダは使用できなくなりました。クイックキャプチャの設定でもう一度選択してください。",
    'quickCaptureSavedToAppStorageToast': "アプリ内ストレージに保存しました。時間のあるときに保管庫へ移動してください。",
    'quickCaptureSavedToDeviceToast': "{folder} に保存しました",
    'quickCaptureSaveWithoutUnlockSection': "ロック解除せずに保存",
    'quickCaptureInboxToggleTitle': "アプリ内ストレージを選択肢に表示",
    'quickCaptureInboxToggleSubtitle': "保管庫に移動する時間ができるまで、キャプチャをアプリ内で暗号化したまま保持します。保存時に操作を求められることはありません。",
    'quickCaptureDeviceToggleTitle': "端末のフォルダを選択肢に表示",
    'quickCaptureDeviceToggleSubtitle': "他のアプリから見える、暗号化されていないファイルとして保存します。保護なしで残してもかまわないキャプチャにのみ使用してください。",
    'quickCaptureDeviceFolderNotChosen': "フォルダが選択されていません",
    'quickCaptureDeviceFolderUnusable': "利用できません。フォルダを選択し直してください。",
    'quickCaptureInboxEntryTitle': "待機中のキャプチャ",
    'quickCaptureInboxEntryEmpty': "待機中のものはありません",
    'quickCaptureInboxEntryCount': "保管庫への移動待ち：{count}",
    'captureInboxIntro': "これらは保管庫のロックを解除せずに保存されました。保管庫に移動するまで、アプリ内で暗号化されたままです。",
    'captureInboxEmpty': "待機中のキャプチャはありません。",
    'captureInboxMoveAll': "すべて保管庫に移動",
    'captureInboxMoveOne': "保管庫に移動",
    'captureInboxPhoto': "写真",
    'captureInboxVideo': "動画",
    'captureInboxUnreadableTitle': "開けません",
    'captureInboxUnreadableHint': "キーが失われているため、削除のみ可能です。",
    'captureInboxDeleteTitle': "このキャプチャを削除しますか？",
    'captureInboxDeleteBody': "完全に消去されます。この操作は元に戻せません。",
    'captureInboxMovedToast': "{vault} に移動しました",
    'captureInboxMoveFailed': "一部のキャプチャを移動できませんでした。残りはここに残っています。",
    'quickCaptureDefaultTargetTitle': "保存するとき",
    'quickCaptureDefaultTargetAskTitle': "毎回確認する",
    'quickCaptureDefaultTargetLastTitle': "前回と同じ",
    'quickCaptureDefaultTargetHint': "✓ ボタンを長押しすると、その1回だけ別の保存先を選べます。",
    'quickCaptureStashToggleTitle': "撮影のたびにすぐアプリ内ストレージへ保存",
    'quickCaptureStashToggleSubtitle': "プレビューも確認もなし：写真や撮り終えた動画は、その場で暗号化してアプリ内ストレージに保存されるので、続けて撮影できます。撮影直後なら元に戻せ、あとから「待機中のキャプチャ」で削除もできます。アプリ内ストレージが有効である必要があります。",
    'quickCaptureStashSavedToast': "アプリ内ストレージに保存しました",
  },
  'ko': {
    'quickCaptureSaveTargetTitle': "어디에 저장할까요?",
    'quickCaptureSaveTargetVaultTitle': "볼트",
    'quickCaptureSaveTargetVaultSubtitle': "볼트의 잠금을 해제하고 그 안에 저장합니다.",
    'quickCaptureSaveTargetAppStorageTitle': "앱 저장소",
    'quickCaptureSaveTargetAppStorageSubtitle': "잠금 해제가 필요 없습니다. 볼트로 옮길 때까지 앱 안에서 암호화된 상태로 유지됩니다.",
    'quickCaptureSaveTargetDeviceTitle': "기기 폴더",
    'quickCaptureSaveTargetDeviceSubtitle': "{folder}에 암호화되지 않은 일반 파일로 저장됩니다. 다른 앱과 휴대폰을 손에 넣은 누구나 볼 수 있습니다.",
    'quickCaptureSaveTargetDeviceUnusable': "선택한 폴더를 더 이상 사용할 수 없습니다. 빠른 캡처 설정에서 다시 선택하세요.",
    'quickCaptureSavedToAppStorageToast': "앱 저장소에 저장했습니다. 시간이 날 때 볼트로 옮기세요.",
    'quickCaptureSavedToDeviceToast': "{folder}에 저장했습니다",
    'quickCaptureSaveWithoutUnlockSection': "잠금 해제 없이 저장",
    'quickCaptureInboxToggleTitle': "앱 저장소 옵션 제공",
    'quickCaptureInboxToggleSubtitle': "볼트로 옮길 시간이 생길 때까지 캡처를 앱 안에서 암호화된 상태로 보관합니다. 저장할 때 아무것도 요구하지 않습니다.",
    'quickCaptureDeviceToggleTitle': "기기 폴더 옵션 제공",
    'quickCaptureDeviceToggleSubtitle': "다른 앱에서 볼 수 있는 암호화되지 않은 파일로 저장합니다. 보호 없이 두어도 괜찮은 캡처에만 사용하세요.",
    'quickCaptureDeviceFolderNotChosen': "선택된 폴더 없음",
    'quickCaptureDeviceFolderUnusable': "사용할 수 없습니다. 폴더를 다시 선택하세요.",
    'quickCaptureInboxEntryTitle': "대기 중인 캡처",
    'quickCaptureInboxEntryEmpty': "대기 중인 항목 없음",
    'quickCaptureInboxEntryCount': "볼트로 이동 대기 중: {count}",
    'captureInboxIntro': "볼트의 잠금을 해제하지 않고 저장된 항목입니다. 볼트로 옮길 때까지 앱 안에서 암호화된 상태로 유지됩니다.",
    'captureInboxEmpty': "대기 중인 캡처가 없습니다.",
    'captureInboxMoveAll': "모두 볼트로 이동",
    'captureInboxMoveOne': "볼트로 이동",
    'captureInboxPhoto': "사진",
    'captureInboxVideo': "동영상",
    'captureInboxUnreadableTitle': "열 수 없음",
    'captureInboxUnreadableHint': "키가 사라져서 삭제만 할 수 있습니다.",
    'captureInboxDeleteTitle': "이 캡처를 삭제할까요?",
    'captureInboxDeleteBody': "영구적으로 삭제됩니다. 되돌릴 수 없습니다.",
    'captureInboxMovedToast': "{vault}(으)로 이동했습니다",
    'captureInboxMoveFailed': "일부 캡처를 이동하지 못했습니다. 남은 항목은 아직 여기에 있습니다.",
    'quickCaptureDefaultTargetTitle': "저장할 때",
    'quickCaptureDefaultTargetAskTitle': "매번 묻기",
    'quickCaptureDefaultTargetLastTitle': "지난번과 동일",
    'quickCaptureDefaultTargetHint': "✓ 버튼을 길게 누르면 해당 캡처 하나만 다른 위치를 선택할 수 있습니다.",
    'quickCaptureStashToggleTitle': "촬영 직후 앱 저장소에 바로 저장",
    'quickCaptureStashToggleSubtitle': "미리보기도 질문도 없이: 사진이나 촬영을 마친 동영상이 즉시 암호화되어 앱 저장소에 저장되므로 계속 촬영할 수 있습니다. 촬영 직후 실행 취소하거나 나중에 대기 중인 캡처에서 삭제할 수 있습니다. 앱 저장소가 켜져 있어야 합니다.",
    'quickCaptureStashSavedToast': "앱 저장소에 저장했습니다",
  },
  'pt': {
    'quickCaptureSaveTargetTitle': "Onde salvar isto?",
    'quickCaptureSaveTargetVaultTitle': "Cofre",
    'quickCaptureSaveTargetVaultSubtitle': "Desbloqueie um cofre e salve nele.",
    'quickCaptureSaveTargetAppStorageTitle': "Armazenamento do app",
    'quickCaptureSaveTargetAppStorageSubtitle': "Não precisa desbloquear. Permanece criptografado dentro do app até você movê-lo para um cofre.",
    'quickCaptureSaveTargetDeviceTitle': "Pasta do dispositivo",
    'quickCaptureSaveTargetDeviceSubtitle': "Salvo como um arquivo comum, sem criptografia, em {folder}. Outros apps e qualquer pessoa com o telefone na mão podem vê-lo.",
    'quickCaptureSaveTargetDeviceUnusable': "A pasta escolhida não pode mais ser usada. Escolha-a novamente nas configurações de Captura Rápida.",
    'quickCaptureSavedToAppStorageToast': "Salvo no armazenamento do app. Mova para um cofre quando tiver tempo.",
    'quickCaptureSavedToDeviceToast': "Salvo em {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Salvar sem desbloquear",
    'quickCaptureInboxToggleTitle': "Oferecer armazenamento do app",
    'quickCaptureInboxToggleSubtitle': "Mantém as capturas criptografadas dentro do app até você ter tempo de movê-las para um cofre. Nada é pedido a você ao salvar.",
    'quickCaptureDeviceToggleTitle': "Oferecer uma pasta do dispositivo",
    'quickCaptureDeviceToggleSubtitle': "Salva arquivos sem criptografia que outros apps podem ver. Apenas para capturas que você aceita deixar sem proteção.",
    'quickCaptureDeviceFolderNotChosen': "Nenhuma pasta escolhida",
    'quickCaptureDeviceFolderUnusable': "Indisponível. Escolha a pasta novamente.",
    'quickCaptureInboxEntryTitle': "Capturas em espera",
    'quickCaptureInboxEntryEmpty': "Nada em espera",
    'quickCaptureInboxEntryCount': "Aguardando mover para um cofre: {count}",
    'captureInboxIntro': "Estas foram salvas sem desbloquear um cofre. Permanecem criptografadas dentro do app até você movê-las para um cofre.",
    'captureInboxEmpty': "Nenhuma captura em espera.",
    'captureInboxMoveAll': "Mover tudo para um cofre",
    'captureInboxMoveOne': "Mover para um cofre",
    'captureInboxPhoto': "Foto",
    'captureInboxVideo': "Vídeo",
    'captureInboxUnreadableTitle': "Não é possível abrir",
    'captureInboxUnreadableHint': "A chave dela não existe mais, então ela só pode ser excluída.",
    'captureInboxDeleteTitle': "Excluir esta captura?",
    'captureInboxDeleteBody': "Ela será apagada permanentemente. Isso não pode ser desfeito.",
    'captureInboxMovedToast': "Movido para {vault}",
    'captureInboxMoveFailed': "Não foi possível mover todas as capturas. As restantes continuam aqui.",
    'quickCaptureDefaultTargetTitle': "Ao salvar",
    'quickCaptureDefaultTargetAskTitle': "Perguntar sempre",
    'quickCaptureDefaultTargetLastTitle': "Igual à última vez",
    'quickCaptureDefaultTargetHint': "Mantenha o botão ✓ pressionado para escolher outro lugar só para uma captura.",
    'quickCaptureStashToggleTitle': "Salvar no armazenamento do app logo após cada foto",
    'quickCaptureStashToggleSubtitle': "Sem revisão e sem perguntas: cada foto ou vídeo concluído é criptografado e guardado no armazenamento do app na hora, para você continuar fotografando. Desfaça logo depois ou exclua depois em Capturas em espera. Requer o armazenamento do app.",
    'quickCaptureStashSavedToast': "Salvo no armazenamento do app",
  },
  'tr': {
    'quickCaptureSaveTargetTitle': "Bu nereye kaydedilsin?",
    'quickCaptureSaveTargetVaultTitle': "Kasa",
    'quickCaptureSaveTargetVaultSubtitle': "Bir kasanın kilidini açın ve içine kaydedin.",
    'quickCaptureSaveTargetAppStorageTitle': "Uygulama depolaması",
    'quickCaptureSaveTargetAppStorageSubtitle': "Kilit açmaya gerek yok. Bir kasaya taşıyana kadar uygulama içinde şifreli kalır.",
    'quickCaptureSaveTargetDeviceTitle': "Cihaz klasörü",
    'quickCaptureSaveTargetDeviceSubtitle': "{folder} içine şifrelenmemiş normal bir dosya olarak kaydedilir. Diğer uygulamalar ve telefonu elinde tutan herkes görebilir.",
    'quickCaptureSaveTargetDeviceUnusable': "Seçilen klasör artık kullanılamıyor. Hızlı yakalama ayarlarında yeniden seçin.",
    'quickCaptureSavedToAppStorageToast': "Uygulama depolamasına kaydedildi. Vaktiniz olduğunda bir kasaya taşıyın.",
    'quickCaptureSavedToDeviceToast': "{folder} içine kaydedildi",
    'quickCaptureSaveWithoutUnlockSection': "Kilidi açmadan kaydet",
    'quickCaptureInboxToggleTitle': "Uygulama depolamasını sun",
    'quickCaptureInboxToggleSubtitle': "Yakalamaları bir kasaya taşıyacak vaktiniz olana kadar uygulama içinde şifreli tutar. Kaydederken sizden hiçbir şey istenmez.",
    'quickCaptureDeviceToggleTitle': "Cihaz klasörünü sun",
    'quickCaptureDeviceToggleSubtitle': "Diğer uygulamaların görebildiği şifrelenmemiş dosyalar kaydeder. Yalnızca korumasız bırakmakta sakınca görmediğiniz yakalamalar için.",
    'quickCaptureDeviceFolderNotChosen': "Klasör seçilmedi",
    'quickCaptureDeviceFolderUnusable': "Kullanılamıyor. Klasörü yeniden seçin.",
    'quickCaptureInboxEntryTitle': "Bekleyen yakalamalar",
    'quickCaptureInboxEntryEmpty': "Bekleyen bir şey yok",
    'quickCaptureInboxEntryCount': "Bir kasaya taşınmayı bekleyen: {count}",
    'captureInboxIntro': "Bunlar bir kasanın kilidi açılmadan kaydedildi. Bir kasaya taşıyana kadar uygulama içinde şifreli kalır.",
    'captureInboxEmpty': "Bekleyen yakalama yok.",
    'captureInboxMoveAll': "Tümünü bir kasaya taşı",
    'captureInboxMoveOne': "Bir kasaya taşı",
    'captureInboxPhoto': "Fotoğraf",
    'captureInboxVideo': "Video",
    'captureInboxUnreadableTitle': "Açılamıyor",
    'captureInboxUnreadableHint': "Anahtarı kayboldu, bu yüzden yalnızca silinebilir.",
    'captureInboxDeleteTitle': "Bu yakalama silinsin mi?",
    'captureInboxDeleteBody': "Kalıcı olarak silinecek. Bu işlem geri alınamaz.",
    'captureInboxMovedToast': "{vault} içine taşındı",
    'captureInboxMoveFailed': "Tüm yakalamalar taşınamadı. Kalanlar hâlâ burada.",
    'quickCaptureDefaultTargetTitle': "Kaydederken",
    'quickCaptureDefaultTargetAskTitle': "Her seferinde sor",
    'quickCaptureDefaultTargetLastTitle': "Geçen seferki gibi",
    'quickCaptureDefaultTargetHint': "Yalnızca bir yakalama için farklı bir yer seçmek üzere ✓ düğmesine basılı tutun.",
    'quickCaptureStashToggleTitle': "Her çekimden hemen sonra uygulama depolamasına kaydet",
    'quickCaptureStashToggleSubtitle': "Önizleme ve soru yok: her fotoğraf ya da bitmiş video anında şifrelenip uygulama depolamasına kaydedilir, böylece çekmeye devam edebilirsiniz. Çekimden hemen sonra geri alabilir veya sonra Bekleyen yakalamalar içinden silebilirsiniz. Uygulama depolamasının açık olması gerekir.",
    'quickCaptureStashSavedToast': "Uygulama depolamasına kaydedildi",
  },
  'uk': {
    'quickCaptureSaveTargetTitle': "Куди зберегти це?",
    'quickCaptureSaveTargetVaultTitle': "Сховище",
    'quickCaptureSaveTargetVaultSubtitle': "Розблокуйте сховище й збережіть у ньому.",
    'quickCaptureSaveTargetAppStorageTitle': "Пам'ять застосунку",
    'quickCaptureSaveTargetAppStorageSubtitle': "Розблокування не потрібне. Залишається зашифрованим у застосунку, доки ви не перенесете його до сховища.",
    'quickCaptureSaveTargetDeviceTitle': "Папка на пристрої",
    'quickCaptureSaveTargetDeviceSubtitle': "Зберігається як звичайний незашифрований файл у {folder}. Його можуть побачити інші застосунки та будь-хто, хто тримає телефон.",
    'quickCaptureSaveTargetDeviceUnusable': "Вибрану папку більше не можна використовувати. Виберіть її знову в налаштуваннях швидкого захоплення.",
    'quickCaptureSavedToAppStorageToast': "Збережено в пам'яті застосунку. Перенесіть до сховища, коли матимете час.",
    'quickCaptureSavedToDeviceToast': "Збережено в {folder}",
    'quickCaptureSaveWithoutUnlockSection': "Зберігати без розблокування",
    'quickCaptureInboxToggleTitle': "Пропонувати пам'ять застосунку",
    'quickCaptureInboxToggleSubtitle': "Зберігає захоплення зашифрованими в застосунку, доки ви не матимете часу перенести їх до сховища. Під час збереження від вас нічого не вимагається.",
    'quickCaptureDeviceToggleTitle': "Пропонувати папку на пристрої",
    'quickCaptureDeviceToggleSubtitle': "Зберігає незашифровані файли, які можуть бачити інші застосунки. Лише для захоплень, які можна залишити без захисту.",
    'quickCaptureDeviceFolderNotChosen': "Папку не вибрано",
    'quickCaptureDeviceFolderUnusable': "Недоступно. Виберіть папку знову.",
    'quickCaptureInboxEntryTitle': "Захоплення в очікуванні",
    'quickCaptureInboxEntryEmpty': "Нічого не очікує",
    'quickCaptureInboxEntryCount': "Очікують перенесення до сховища: {count}",
    'captureInboxIntro': "Їх збережено без розблокування сховища. Вони залишаються зашифрованими в застосунку, доки ви не перенесете їх до сховища.",
    'captureInboxEmpty': "Немає захоплень в очікуванні.",
    'captureInboxMoveAll': "Перенести все до сховища",
    'captureInboxMoveOne': "Перенести до сховища",
    'captureInboxPhoto': "Фото",
    'captureInboxVideo': "Відео",
    'captureInboxUnreadableTitle': "Не вдається відкрити",
    'captureInboxUnreadableHint': "Його ключ втрачено, тому його можна лише видалити.",
    'captureInboxDeleteTitle': "Видалити це захоплення?",
    'captureInboxDeleteBody': "Воно буде стерте назавжди. Це неможливо скасувати.",
    'captureInboxMovedToast': "Перенесено до {vault}",
    'captureInboxMoveFailed': "Не вдалося перенести всі захоплення. Решта досі тут.",
    'quickCaptureDefaultTargetTitle': "Під час збереження",
    'quickCaptureDefaultTargetAskTitle': "Запитувати щоразу",
    'quickCaptureDefaultTargetLastTitle': "Як минулого разу",
    'quickCaptureDefaultTargetHint': "Утримуйте кнопку ✓, щоб вибрати інше місце лише для одного захоплення.",
    'quickCaptureStashToggleTitle': "Зберігати в пам'яті застосунку одразу після кожного знімка",
    'quickCaptureStashToggleSubtitle': "Без перегляду й запитань: кожне фото чи завершене відео одразу шифрується й зберігається в пам'яті застосунку, тож можна знімати далі. Скасуйте одразу після знімка або видаліть пізніше в розділі Захоплення в очікуванні. Потрібна увімкнена пам'ять застосунку.",
    'quickCaptureStashSavedToast': "Збережено в пам'яті застосунку",
  },
  'zh': {
    'quickCaptureSaveTargetTitle': "要保存到哪里？",
    'quickCaptureSaveTargetVaultTitle': "保险库",
    'quickCaptureSaveTargetVaultSubtitle': "解锁一个保险库并保存到其中。",
    'quickCaptureSaveTargetAppStorageTitle': "应用存储空间",
    'quickCaptureSaveTargetAppStorageSubtitle': "无需解锁。在您将其移入保险库之前，它会在应用内保持加密。",
    'quickCaptureSaveTargetDeviceTitle': "设备文件夹",
    'quickCaptureSaveTargetDeviceSubtitle': "将作为普通的未加密文件保存到 {folder}。其他应用和拿到手机的任何人都能看到。",
    'quickCaptureSaveTargetDeviceUnusable': "所选文件夹已无法使用。请在快速捕获设置中重新选择。",
    'quickCaptureSavedToAppStorageToast': "已保存到应用存储空间。有空时请将其移入保险库。",
    'quickCaptureSavedToDeviceToast': "已保存到 {folder}",
    'quickCaptureSaveWithoutUnlockSection': "无需解锁即可保存",
    'quickCaptureInboxToggleTitle': "提供应用存储空间选项",
    'quickCaptureInboxToggleSubtitle': "在您有空将捕获内容移入保险库之前，使其在应用内保持加密。保存时不会要求您做任何操作。",
    'quickCaptureDeviceToggleTitle': "提供设备文件夹选项",
    'quickCaptureDeviceToggleSubtitle': "保存其他应用可见的未加密文件。仅适用于您不介意不受保护的捕获内容。",
    'quickCaptureDeviceFolderNotChosen': "未选择文件夹",
    'quickCaptureDeviceFolderUnusable': "不可用。请重新选择文件夹。",
    'quickCaptureInboxEntryTitle': "待处理的捕获",
    'quickCaptureInboxEntryEmpty': "没有待处理项",
    'quickCaptureInboxEntryCount': "等待移入保险库：{count}",
    'captureInboxIntro': "这些内容是在未解锁保险库的情况下保存的。在您将其移入保险库之前，它们会在应用内保持加密。",
    'captureInboxEmpty': "没有待处理的捕获。",
    'captureInboxMoveAll': "全部移入保险库",
    'captureInboxMoveOne': "移入保险库",
    'captureInboxPhoto': "照片",
    'captureInboxVideo': "视频",
    'captureInboxUnreadableTitle': "无法打开",
    'captureInboxUnreadableHint': "其密钥已丢失，因此只能删除。",
    'captureInboxDeleteTitle': "删除此捕获？",
    'captureInboxDeleteBody': "将被永久清除，无法撤销。",
    'captureInboxMovedToast': "已移至 {vault}",
    'captureInboxMoveFailed': "无法移动所有捕获。剩余的仍在此处。",
    'quickCaptureDefaultTargetTitle': "保存时",
    'quickCaptureDefaultTargetAskTitle': "每次询问",
    'quickCaptureDefaultTargetLastTitle': "与上次相同",
    'quickCaptureDefaultTargetHint': "长按 ✓ 按钮，可为单次捕获选择其他位置。",
    'quickCaptureStashToggleTitle': "每次拍摄后立即保存到应用存储空间",
    'quickCaptureStashToggleSubtitle': "无需预览，也不再询问：每张照片或拍完的视频都会立即加密保存到应用存储空间，您可以继续拍摄。拍摄后可立即撤销，也可稍后在待处理的捕获中删除。需要开启应用存储空间。",
    'quickCaptureStashSavedToast': "已保存到应用存储空间",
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